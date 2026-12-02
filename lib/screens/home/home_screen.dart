import 'package:flutter/material.dart';

import '../../models/period_model.dart';
import '../../models/reminder_model.dart';
import '../../models/symptom_model.dart';
import '../../services/auth_service.dart';
import '../../services/cycle_insight_service.dart';
import '../../services/cycle_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../utils/date_utils.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/app_loading_card.dart';
import '../../widgets/app_metric_tile.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/personalized_cycle_insight_card.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';
import '../analytics/cycle_analytics_screen.dart';
import '../education/health_education_screen.dart';
import '../health_tips/health_tips_screen.dart';
import '../period/period_tracking_screen.dart';
import '../profile/notification_settings_screen.dart';
import '../symptoms/symptom_tracking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.greetingName, this.isActive = true});

  final String? greetingName;
  final bool isActive;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final _cycleService = CycleService();
  final _insightService = CycleInsightService();

  bool _isLoading = true;
  CycleAnalytics _analytics = const CycleAnalytics(
    periodCount: 0,
    cycleLengths: [],
  );
  CycleInsight _insight = const CycleInsight(
    hasEnoughHistory: false,
    previousCycleLengths: [],
    possibleDelayText: CycleInsight.insufficientMessage,
    patternSummary: CycleInsight.insufficientMessage,
    confidenceMessage: CycleInsight.insufficientMessage,
    disclaimer: CycleInsight.medicalDisclaimer,
  );
  ReminderModel? _nextReminder;
  List<_RecentActivity> _recentActivity = const [];

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      reload();
    }
  }

  Future<void> reload() => _loadSummary();

  Future<void> _loadSummary() async {
    try {
      if (AuthService().currentUser == null) {
        if (mounted) {
          setState(() {
            _recentActivity = const [];
            _isLoading = false;
          });
        }
        return;
      }

      List<PeriodModel> periods = const [];
      try {
        periods = await FirestoreService().getPeriods();
      } catch (_) {
        periods = const [];
      }

      List<SymptomModel> symptoms = const [];
      try {
        symptoms = await FirestoreService().getSymptoms();
      } catch (_) {
        symptoms = const [];
      }

      ReminderModel? nextReminder;
      try {
        nextReminder = await FirestoreService().getNextUpcomingReminder();
      } catch (_) {
        nextReminder = null;
      }

      if (!mounted) {
        return;
      }
      setState(() {
        _analytics = _cycleService.analyze(periods);
        _insight = _insightService.estimate(
          periods: periods,
          symptoms: symptoms,
        );
        _nextReminder = nextReminder;
        _recentActivity = _buildRecentActivity(periods, symptoms);
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<_RecentActivity> _buildRecentActivity(
    List<PeriodModel> periods,
    List<SymptomModel> symptoms,
  ) {
    final items = <_RecentActivity>[
      ...periods.map(
        (period) => _RecentActivity.period(
          period: period,
          sortDate: period.createdAt ?? period.startDate,
        ),
      ),
      ...symptoms.map(
        (symptom) => _RecentActivity.symptom(
          symptom: symptom,
          sortDate: symptom.createdAt ?? symptom.date,
        ),
      ),
    ];
    items.sort((a, b) => b.sortDate.compareTo(a.sortDate));
    return items.take(5).toList();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    await _loadSummary();
  }

  @override
  Widget build(BuildContext context) {
    final userName = widget.greetingName ??
        AuthService().currentUser?.displayName?.trim();
    final name = userName != null && userName.isNotEmpty
        ? userName.split(' ').first
        : 'there';

    return Scaffold(
      body: SafeArea(
        child: ResponsiveBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Text(
                _greeting().toUpperCase(),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                AppConstants.appTagline,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              _buildCycleSummary(),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _open(const PeriodTrackingScreen()),
                icon: const Icon(Icons.add),
                label: const Text('Log Period'),
              ),
              const SizedBox(height: 28),
              const SectionHeader(
                title: 'Personalized Cycle Insight',
                subtitle: 'An estimate from your recorded history.',
              ),
              PersonalizedCycleInsightCard(insight: _insight, compact: true),
              const SizedBox(height: 28),
              const SectionHeader(
                title: 'Quick actions',
                subtitle: 'Open a tool when you need it',
              ),
              GridView.count(
                crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 3 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.08,
                children: [
                  DashboardCard(
                    title: 'Period Tracking',
                    subtitle: 'Log start and end dates',
                    icon: Icons.water_drop_outlined,
                    onTap: () => _open(const PeriodTrackingScreen()),
                  ),
                  DashboardCard(
                    title: 'Symptoms',
                    subtitle: 'Note how you feel',
                    icon: Icons.favorite_outline,
                    onTap: () => _open(const SymptomTrackingScreen()),
                  ),
                  DashboardCard(
                    title: 'Cycle Analytics',
                    subtitle: 'View your patterns',
                    icon: Icons.insights_outlined,
                    onTap: () => _open(const CycleAnalyticsScreen()),
                  ),
                  DashboardCard(
                    title: 'Health Education',
                    subtitle: 'Learn with care',
                    icon: Icons.menu_book_outlined,
                    onTap: () => _open(const HealthEducationScreen()),
                  ),
                  DashboardCard(
                    title: 'Health Tips',
                    subtitle: 'Gentle daily ideas',
                    icon: Icons.spa_outlined,
                    onTap: () => _open(const HealthTipsScreen()),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const SectionHeader(title: 'Upcoming reminder'),
              _buildUpcomingReminder(),
              const SizedBox(height: 28),
              const SectionHeader(title: 'Recent activity'),
              _buildRecentActivitySection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivitySection() {
    if (_isLoading) {
      return const AppLoadingCard();
    }

    if (_recentActivity.isEmpty) {
      return const AppEmptyState(
        icon: Icons.history,
        title: 'No activity yet',
        message:
            'Your recent period and symptom logs will show here once they are saved to your account.',
      );
    }

    return Column(
      children: _recentActivity
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: AppMetricTile(
                  icon: item.icon,
                  label: item.title,
                  value: item.subtitle,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildUpcomingReminder() {
    if (_nextReminder == null) {
      return AppEmptyState(
        icon: Icons.notifications_outlined,
        title: 'No reminders yet',
        message:
            'Create a reminder from Profile. Saved reminders appear here when they are enabled and still upcoming.',
        action: FilledButton(
          onPressed: () => _open(const NotificationSettingsScreen()),
          child: const Text('Add reminder'),
        ),
      );
    }

    return Card(
      child: AppMetricTile(
        icon: Icons.notifications_active_outlined,
        label: _nextReminder!.title,
        value:
            '${AppDateUtils.formatDate(_nextReminder!.date)} at ${_nextReminder!.time}',
        onTap: () => _open(const NotificationSettingsScreen()),
      ),
    );
  }

  Widget _buildCycleSummary() {
    if (_isLoading) {
      return const AppLoadingCard();
    }

    if (_analytics.periodCount == 0) {
      return const AppEmptyState(
        icon: Icons.calendar_month_outlined,
        title: 'Your cycle summary will appear here',
        message:
            'Log your first period to see a calm overview of where you are in your cycle. No estimates are shown until you add real dates.',
      );
    }

    final lastStart = _analytics.lastPeriodStart;
    final duration = _analytics.lastPeriodDuration;
    final averageCycle = _analytics.averageCycleLength;
    final nextPeriod = _analytics.estimatedNextPeriod;

    return Card(
      child: Column(
        children: [
          AppMetricTile(
            icon: Icons.event_available_outlined,
            label: 'Last period start',
            value: lastStart == null
                ? 'Not available'
                : AppDateUtils.formatDate(lastStart),
          ),
          const Divider(),
          AppMetricTile(
            icon: Icons.timelapse,
            label: 'Period duration',
            value: duration == null
                ? 'Add an end date to see duration'
                : '$duration days',
          ),
          const Divider(),
          AppMetricTile(
            icon: Icons.straighten,
            label: 'Average cycle length',
            value: averageCycle == null
                ? 'Add at least 2 period records to see cycle analytics.'
                : _cycleService.formatDays(averageCycle),
          ),
          const Divider(),
          AppMetricTile(
            icon: Icons.event_outlined,
            label: 'Estimated next period',
            value: nextPeriod == null
                ? 'Add at least 2 period records to estimate the next period.'
                : AppDateUtils.formatDate(nextPeriod),
          ),
        ],
      ),
    );
  }
}

class _RecentActivity {
  final DateTime sortDate;
  final IconData icon;
  final String title;
  final String subtitle;

  const _RecentActivity({
    required this.sortDate,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  factory _RecentActivity.period({
    required PeriodModel period,
    required DateTime sortDate,
  }) {
    final duration = period.durationInDays;
    final durationText =
        duration == null ? 'Duration not set' : '$duration days';
    return _RecentActivity(
      sortDate: sortDate,
      icon: Icons.water_drop_outlined,
      title: 'Period logged',
      subtitle: '${AppDateUtils.formatDate(period.startDate)} • $durationText',
    );
  }

  factory _RecentActivity.symptom({
    required SymptomModel symptom,
    required DateTime sortDate,
  }) {
    final selected = symptom.summary.isEmpty
        ? 'No symptoms selected'
        : symptom.summary;
    return _RecentActivity(
      sortDate: sortDate,
      icon: Icons.favorite_outline,
      title: 'Symptoms logged',
      subtitle:
          '${AppDateUtils.formatDate(symptom.date)} • $selected • ${symptom.severity}',
    );
  }
}
