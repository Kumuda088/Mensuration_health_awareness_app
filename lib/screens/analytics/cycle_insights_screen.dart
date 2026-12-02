import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/cycle_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../utils/date_utils.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/insight_card.dart';
import '../../widgets/responsive_body.dart';

class CycleInsightsScreen extends StatefulWidget {
  const CycleInsightsScreen({super.key});

  @override
  State<CycleInsightsScreen> createState() => _CycleInsightsScreenState();
}

class _CycleInsightsScreenState extends State<CycleInsightsScreen> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();
  final _cycleService = CycleService();

  bool _isLoading = true;
  String? _error;
  CycleAnalytics _analytics = const CycleAnalytics(
    periodCount: 0,
    cycleLengths: [],
  );

  @override
  void initState() {
    super.initState();
    _loadInsights();
  }

  Future<void> _loadInsights() async {
    if (_authService.currentUser == null) {
      setState(() {
        _isLoading = false;
        _error = 'Please log in to see personalized insights.';
      });
      return;
    }

    try {
      final periods = await _firestoreService.getPeriods();
      if (!mounted) {
        return;
      }
      setState(() {
        _analytics = _cycleService.analyze(periods);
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
      appBar: AppBar(title: const Text('Personalized Insights')),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          children: [
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              AppEmptyState(
                icon: Icons.error_outline,
                title: 'Could not load insights',
                message: _error!,
              )
            else if (!_analytics.hasEnoughData)
              const AppEmptyState(
                icon: Icons.auto_awesome_outlined,
                title: 'Insights need more data',
                message:
                    'Add at least 2 period records to see cycle analytics.',
              )
            else
              InsightCard(
                icon: Icons.auto_awesome_outlined,
                title: 'Your cycle pattern',
                message:
                    'Your average cycle length is ${_cycleService.formatDays(_analytics.averageCycleLength!)}. '
                    'Your last period started on ${AppDateUtils.formatDate(_analytics.lastPeriodStart!)}. '
                    'The next period is estimated around ${AppDateUtils.formatDate(_analytics.estimatedNextPeriod!)}. '
                    'This is based on your saved dates only, not a medical diagnosis.',
              ),
          ],
        ),
      ),
    );
  }
}
