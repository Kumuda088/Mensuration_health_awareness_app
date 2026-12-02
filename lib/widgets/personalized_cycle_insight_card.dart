import 'package:flutter/material.dart';

import '../services/cycle_insight_service.dart';
import '../utils/date_utils.dart';
import 'app_loading_card.dart';
import 'app_metric_tile.dart';
import 'insight_card.dart';

class PersonalizedCycleInsightCard extends StatelessWidget {
  const PersonalizedCycleInsightCard({
    super.key,
    required this.insight,
    this.compact = false,
  });

  final CycleInsight insight;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          compact ? 'Cycle insight' : 'Personalized estimate',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      AppQualityChip(label: insight.confidenceMessage),
                    ],
                  ),
                ),
                AppMetricTile(
                  icon: Icons.event_outlined,
                  label: 'Expected period',
                  value: insight.expectedPeriodDate == null
                      ? 'Not estimated'
                      : AppDateUtils.formatDate(insight.expectedPeriodDate!),
                ),
                const Divider(),
                AppMetricTile(
                  icon: Icons.schedule_outlined,
                  label: 'Possible delay',
                  value: insight.possibleDelayText,
                ),
                if (!compact) ...[
                  const Divider(),
                  AppMetricTile(
                    icon: Icons.insights_outlined,
                    label: 'Pattern summary',
                    value: insight.patternSummary,
                  ),
                  const Divider(),
                  AppMetricTile(
                    icon: Icons.verified_outlined,
                    label: 'Data quality',
                    value: insight.confidenceMessage,
                  ),
                ],
              ],
            ),
          ),
        ),
        if (!compact) ...[
          const SizedBox(height: 12),
          InsightCard(
            icon: Icons.health_and_safety_outlined,
            title: 'Medical disclaimer',
            message: insight.disclaimer,
          ),
        ],
      ],
    );
  }
}
