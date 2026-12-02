import 'package:flutter/material.dart';

import '../../models/symptom_model.dart';
import '../../services/auth_service.dart';
import '../../services/cycle_insight_service.dart';
import '../../services/cycle_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../utils/date_utils.dart';
import '../../widgets/app_metric_tile.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/cycle_length_chart.dart';
import '../../widgets/insight_card.dart';
import '../../widgets/personalized_cycle_insight_card.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';

class CycleAnalyticsScreen extends StatefulWidget {
  const CycleAnalyticsScreen({super.key});

  @override
  State<CycleAnalyticsScreen> createState() => _CycleAnalyticsScreenState();
}

class _CycleAnalyticsScreenState extends State<CycleAnalyticsScreen> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();
  final _cycleService = CycleService();
  final _insightService = CycleInsightService();

  bool _isLoading = true;
  String? _error;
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

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    if (_authService.currentUser == null) {
      setState(() {
        _isLoading = false;
        _error = 'Please log in to see cycle analytics.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final periods = await _firestoreService.getPeriods();
      List<SymptomModel> symptoms = const [];
      try {
        symptoms = await _firestoreService.getSymptoms();
      } catch (_) {
        symptoms = const [];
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: ResponsiveBody(
        child: RefreshIndicator(
          onRefresh: _loadAnalytics,
          child: ListView(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            children: [
              const SectionHeader(
                title: 'Cycle analytics',
                subtitle: 'Based only on periods you have saved.',
              ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                AppEmptyState(
                  icon: Icons.error_outline,
                  title: 'Could not load analytics',
                  message: _error!,
                )
              else ..._buildContent(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent() {
    if (_analytics.periodCount == 0) {
      return [
        const AppEmptyState(
          icon: Icons.insights_outlined,
          title: 'No period records yet',
          message:
              'Add at least 2 period records to see cycle analytics.',
        ),
        ..._personalizedInsightSection(),
      ];
    }

    if (!_analytics.hasEnoughData) {
      return [
        _statCard(
          icon: Icons.event_available_outlined,
          title: 'Last period start',
          value: _analytics.lastPeriodStart == null
              ? 'Not available'
              : AppDateUtils.formatDate(_analytics.lastPeriodStart!),
        ),
        const SizedBox(height: 12),
        if (_analytics.averagePeriodDuration != null) ...[
          _statCard(
            icon: Icons.timelapse,
            title: 'Average period duration',
            value: _cycleService.formatDays(_analytics.averagePeriodDuration!),
          ),
          const SizedBox(height: 12),
        ],
        const AppEmptyState(
          icon: Icons.straighten,
          title: 'Need more cycle data',
          message: 'Add at least 2 period records to see cycle analytics.',
        ),
        ..._personalizedInsightSection(),
      ];
    }

    return [
      _statCard(
        icon: Icons.repeat,
        title: 'Recorded cycles',
        value: '${_analytics.recordedCycleCount}',
      ),
      const SizedBox(height: 12),
      _statCard(
        icon: Icons.straighten,
        title: 'Average cycle length',
        value: _cycleService.formatDays(_analytics.averageCycleLength!),
      ),
      const SizedBox(height: 12),
      _statCard(
        icon: Icons.timelapse,
        title: 'Average period duration',
        value: _analytics.averagePeriodDuration == null
            ? 'Add an end date to at least one period'
            : _cycleService.formatDays(_analytics.averagePeriodDuration!),
      ),
      const SizedBox(height: 12),
      _statCard(
        icon: Icons.event_available_outlined,
        title: 'Last period start date',
        value: AppDateUtils.formatDate(_analytics.lastPeriodStart!),
      ),
      const SizedBox(height: 12),
      _statCard(
        icon: Icons.event_outlined,
        title: 'Estimated next period',
        value: AppDateUtils.formatDate(_analytics.estimatedNextPeriod!),
      ),
      const SizedBox(height: 24),
      const SectionHeader(
        title: 'Cycle length over time',
        subtitle: 'Each point is the gap between two period start dates.',
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 20, 16),
          child: CycleLengthChart(cycleLengths: _analytics.cycleLengths),
        ),
      ),
      const SizedBox(height: 16),
      InsightCard(
        icon: Icons.info_outline,
        title: 'How this is calculated',
        message:
            'Cycle length is the number of days from one period start to the next. '
            'The next period estimate uses your average cycle length. '
            'This is not a medical diagnosis.',
      ),
      ..._personalizedInsightSection(),
    ];
  }

  List<Widget> _personalizedInsightSection() {
    return [
      const SizedBox(height: 28),
      const SectionHeader(
        title: 'Personalized Cycle Insight',
        subtitle: 'An estimate from your recorded history, not a diagnosis.',
      ),
      PersonalizedCycleInsightCard(insight: _insight),
    ];
  }

  Widget _statCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      child: AppMetricTile(
        icon: icon,
        label: title,
        value: value,
      ),
    );
  }
}
