import 'package:flutter/material.dart';

import '../utils/constants.dart';

class AppLoadingCard extends StatelessWidget {
  const AppLoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class AppQualityChip extends StatelessWidget {
  const AppQualityChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final lower = label.toLowerCase();
    Color background = AppColors.blushSoft;
    Color foreground = AppColors.blush;
    if (lower.startsWith('low')) {
      background = const Color(0xFFF4EEE4);
      foreground = const Color(0xFF8A7048);
    } else if (lower.startsWith('moderate') || lower.startsWith('higher')) {
      background = const Color(0xFFE8F0EC);
      foreground = AppColors.sage;
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label.split(':').first,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
