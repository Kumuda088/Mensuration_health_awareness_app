import 'package:flutter/material.dart';

import '../models/period_model.dart';
import '../utils/constants.dart';
import '../utils/date_utils.dart';
import 'app_icon_badge.dart';

/// Card used on period history lists.
class PeriodCard extends StatelessWidget {
  final PeriodModel period;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const PeriodCard({
    super.key,
    required this.period,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final duration = period.durationInDays;
    final endText = period.endDate == null
        ? 'Ongoing'
        : AppDateUtils.formatDate(period.endDate!);

    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        leading: const AppIconBadge(icon: Icons.water_drop_outlined),
        title: Text('Started ${AppDateUtils.formatDate(period.startDate)}'),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'Ended $endText'
            '${duration == null ? '' : '  ·  $duration days'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        trailing: onDelete == null
            ? null
            : IconButton(
                tooltip: 'Delete period',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: AppColors.muted),
              ),
      ),
    );
  }
}
