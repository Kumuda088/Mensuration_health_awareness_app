import 'package:flutter/material.dart';

/// App-wide values used by screens and widgets.
class AppColors {
  static const Color blush = Color(0xFFB76B7F);
  static const Color blushSoft = Color(0xFFF6EBEE);
  static const Color lavender = Color(0xFF9A8FB0);
  static const Color peach = Color(0xFFD4B5A0);
  static const Color sage = Color(0xFF7D8F86);
  static const Color cream = Color(0xFFFAF7F5);
  static const Color card = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF2C2428);
  static const Color muted = Color(0xFF6F6469);
  static const Color hairline = Color(0xFFE8E0E3);
}

class AppConstants {
  static const String appName = 'Menstrual Health Awareness';
  static const String appTagline = 'Private cycle tracking and health education';

  static const Color seedColor = AppColors.blush;

  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;

  static const double defaultPadding = 20.0;
  static const double cardRadius = 16.0;
  static const double buttonRadius = 14.0;
  static const double chipRadius = 20.0;
  static const double inputRadius = 14.0;
  static const double maxContentWidth = 720.0;
  static const double compactBreakpoint = 800.0;

  static const int defaultCycleLength = 28;
  static const int defaultPeriodLength = 5;
}

class AppRoutes {
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';
  static const String privacy = '/privacy';
  static const String periodTracking = '/period-tracking';
  static const String periodHistory = '/period-history';
  static const String symptoms = '/symptoms';
  static const String analytics = '/analytics';
  static const String insights = '/insights';
  static const String education = '/education';
  static const String healthTips = '/health-tips';
}
