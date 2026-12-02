import 'package:flutter/material.dart';

import '../../models/reminder_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/notification_service.dart';
import '../../utils/constants.dart';
import '../../utils/date_utils.dart';
import '../../widgets/app_icon_badge.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();
  final _titleController = TextEditingController();

  DateTime? _date;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  bool _enabled = true;
  bool _isSaving = false;
  bool _isLoading = true;
  String? _error;
  List<ReminderModel> _reminders = [];

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  bool get _isLoggedIn => _authService.currentUser != null;

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _loadReminders() async {
    if (!_isLoggedIn) {
      setState(() {
        _isLoading = false;
        _reminders = [];
        _error = 'Please log in to save and view reminders.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final reminders = await _firestoreService.getReminders();
      if (!mounted) {
        return;
      }
      setState(() {
        _reminders = reminders;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _error = FirestoreService.errorMessage(error);
      });
    }
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    var initial = DateUtils.dateOnly(_date ?? today);
    if (initial.isBefore(today)) {
      initial = today;
    }

    final selected = await showDialog<DateTime>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
          content: SizedBox(
            width: 320,
            height: 360,
            child: CalendarDatePicker(
              initialDate: initial,
              firstDate: today,
              lastDate: DateTime(today.year + 5),
              currentDate: today,
              onDateChanged: (value) {
                Navigator.of(dialogContext).pop(DateUtils.dateOnly(value));
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );

    if (selected == null) {
      return;
    }
    setState(() {
      _date = DateUtils.dateOnly(selected);
      _error = null;
    });
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (selected == null) {
      return;
    }
    setState(() {
      _time = selected;
      _error = null;
    });
  }

  Future<void> _save() async {
    if (!_isLoggedIn) {
      setState(() => _error = 'Please log in to save reminders.');
      return;
    }
    if (_titleController.text.trim().isEmpty) {
      setState(() => _error = 'Please enter a reminder name.');
      return;
    }
    if (_date == null) {
      setState(() => _error = 'Please choose a reminder date.');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final reminderId = await _firestoreService.saveReminder(
        title: _titleController.text,
        date: DateUtils.dateOnly(_date!),
        time: _formatTime(_time),
        enabled: _enabled,
      );
      final reminder = ReminderModel(
        id: reminderId,
        userId: _authService.currentUser?.uid ?? '',
        title: _titleController.text.trim(),
        date: DateUtils.dateOnly(_date!),
        time: _formatTime(_time),
        enabled: _enabled,
      );
      if (_enabled) {
        await NotificationService.instance.requestPermissions();
        await NotificationService.instance.scheduleReminder(reminder);
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _titleController.clear();
        _date = null;
        _time = const TimeOfDay(hour: 9, minute: 0);
        _enabled = true;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder saved to your account.')),
      );
      await _loadReminders();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = FirestoreService.errorMessage(error);
      });
    }
  }

  Future<void> _toggleEnabled(ReminderModel reminder, bool enabled) async {
    try {
      await _firestoreService.updateReminderEnabled(
        reminderId: reminder.id,
        enabled: enabled,
      );
      if (enabled) {
        await NotificationService.instance.scheduleReminder(
          ReminderModel(
            id: reminder.id,
            userId: reminder.userId,
            title: reminder.title,
            date: reminder.date,
            time: reminder.time,
            enabled: true,
            createdAt: reminder.createdAt,
          ),
        );
      } else {
        await NotificationService.instance.cancelReminder(reminder.id);
      }
      await _loadReminders();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(FirestoreService.errorMessage(error))),
      );
    }
  }

  Future<void> _deleteReminder(ReminderModel reminder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete this reminder?'),
          content: const Text('This removes it from your account.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await NotificationService.instance.cancelReminder(reminder.id);
      await _firestoreService.deleteReminder(reminder.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder deleted.')),
      );
      await _loadReminders();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(FirestoreService.errorMessage(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          children: [
            const SectionHeader(
              title: 'Create a period reminder',
              subtitle:
                  'Saved to your account only. Phone alerts are not sent from this screen.',
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _titleController,
                      enabled: !_isSaving,
                      decoration: const InputDecoration(
                        labelText: 'Reminder name',
                        prefixIcon: Icon(Icons.label_outline),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      leading: const AppIconBadge(
                        icon: Icons.calendar_today_outlined,
                      ),
                      title: const Text('Reminder date'),
                      subtitle: Text(
                        _date == null
                            ? 'Tap to choose a date'
                            : AppDateUtils.formatDate(_date!),
                      ),
                      onTap: _isSaving ? null : _pickDate,
                    ),
                    const Divider(),
                    ListTile(
                      leading: const AppIconBadge(icon: Icons.schedule_outlined),
                      title: const Text('Reminder time'),
                      subtitle: Text(_formatTime(_time)),
                      onTap: _isSaving ? null : _pickTime,
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: const Text('Enabled'),
                      value: _enabled,
                      onChanged: _isSaving
                          ? null
                          : (value) => setState(() => _enabled = value),
                    ),
                  ],
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save reminder'),
            ),
            const SizedBox(height: 28),
            const SectionHeader(
              title: 'Your reminders',
              subtitle: 'Only reminders saved under your account are shown.',
            ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_reminders.isEmpty)
              const AppEmptyState(
                icon: Icons.notifications_outlined,
                title: 'No reminders yet',
                message:
                    'Create a reminder above. Nothing is scheduled until you save one.',
              )
            else
              ..._reminders.map(
                (reminder) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: ListTile(
                      leading: AppIconBadge(
                        icon: reminder.enabled
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_off_outlined,
                      ),
                      title: Text(reminder.title),
                      subtitle: Text(
                        '${AppDateUtils.formatDate(reminder.date)} at ${reminder.time}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: reminder.enabled,
                            onChanged: (value) =>
                                _toggleEnabled(reminder, value),
                          ),
                          IconButton(
                            tooltip: 'Delete reminder',
                            onPressed: () => _deleteReminder(reminder),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
