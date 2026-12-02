import 'package:flutter/material.dart';

import '../models/symptom_model.dart';
import '../utils/constants.dart';
import '../utils/date_utils.dart';
import 'app_icon_badge.dart';

class SymptomCard extends StatelessWidget {
  final SymptomModel symptom;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const SymptomCard({
    super.key,
    required this.symptom,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final notes = symptom.notes.trim();

    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        leading: const AppIconBadge(icon: Icons.favorite_outline),
        title: Text(
          symptom.summary.isEmpty ? 'Symptoms' : symptom.summary,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${AppDateUtils.formatDate(symptom.date)}  ·  ${symptom.severity}'
            '${notes.isEmpty ? '' : '\n$notes'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        isThreeLine: notes.isNotEmpty,
        trailing: onDelete == null
            ? null
            : IconButton(
                tooltip: 'Delete symptom log',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: AppColors.muted),
              ),
      ),
    );
  }
}
