import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder_model.dart';

/// Android local notifications for saved period reminders.
/// Skipped on Web/Edge so those platforms do not crash.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  bool get _isAndroid {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  Future<void> initialize() async {
    if (_initialized || !_isAndroid) {
      return;
    }

    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _plugin.initialize(
        settings: const InitializationSettings(android: androidSettings),
      );
      await requestPermissions();
      _initialized = true;
    } catch (error, stack) {
      debugPrint('Local notifications were not started: $error\n$stack');
    }
  }

  Future<void> requestPermissions() async {
    if (!_isAndroid) {
      return;
    }
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      await android?.requestExactAlarmsPermission();
    } catch (error) {
      debugPrint('Notification permission request skipped: $error');
    }
  }

  int notificationIdFor(String reminderId) {
    return reminderId.hashCode & 0x7fffffff;
  }

  Future<void> scheduleReminder(ReminderModel reminder) async {
    if (!_isAndroid) {
      return;
    }
    await initialize();
    if (!_initialized || !reminder.enabled) {
      return;
    }

    final when = reminder.scheduledAt;
    if (!when.isAfter(DateTime.now())) {
      return;
    }

    final scheduledDate = tz.TZDateTime.from(when, tz.local);
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'period_reminders',
        'Period reminders',
        channelDescription: 'Local menstrual health reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    try {
      await _plugin.zonedSchedule(
        id: notificationIdFor(reminder.id),
        title: reminder.title,
        body: 'You have a menstrual health reminder.',
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (error) {
      try {
        await _plugin.zonedSchedule(
          id: notificationIdFor(reminder.id),
          title: reminder.title,
          body: 'You have a menstrual health reminder.',
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (fallbackError) {
        debugPrint('Could not schedule reminder: $fallbackError');
      }
    }
  }

  Future<void> cancelReminder(String reminderId) async {
    if (!_isAndroid) {
      return;
    }
    try {
      await initialize();
      if (!_initialized) {
        return;
      }
      await _plugin.cancel(id: notificationIdFor(reminderId));
    } catch (error) {
      debugPrint('Could not cancel reminder: $error');
    }
  }
}
