import 'package:flutter/material.dart';

import '../utils/constants.dart';

class AppIconBadge extends StatelessWidget {
  const AppIconBadge({
    super.key,
    required this.icon,
    this.size = 40,
    this.backgroundColor,
    this.foregroundColor,
  });

  final IconData icon;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.blushSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        size: size * 0.5,
        color: foregroundColor ?? AppColors.blush,
      ),
    );
  }
}
