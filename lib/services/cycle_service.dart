import '../models/period_model.dart';
import '../utils/date_utils.dart';

/// Results from a user's saved period logs. Not a medical diagnosis.
class CycleAnalytics {
  final int periodCount;
  final List<int> cycleLengths;
  final double? averageCycleLength;
  final double? averagePeriodDuration;
  final DateTime? lastPeriodStart;
  final int? lastPeriodDuration;
  final DateTime? estimatedNextPeriod;

  const CycleAnalytics({
    required this.periodCount,
    required this.cycleLengths,
    this.averageCycleLength,
    this.averagePeriodDuration,
    this.lastPeriodStart,
    this.lastPeriodDuration,
    this.estimatedNextPeriod,
  });

  int get recordedCycleCount => cycleLengths.length;

  bool get hasEnoughData => cycleLengths.isNotEmpty;
}

class CycleService {
  CycleAnalytics analyze(List<PeriodModel> periods) {
    if (periods.isEmpty) {
      return const CycleAnalytics(periodCount: 0, cycleLengths: []);
    }

    final sorted = [...periods]
      ..sort((a, b) {
        return AppDateUtils.dateOnly(a.startDate).compareTo(
          AppDateUtils.dateOnly(b.startDate),
        );
      });

    final lastStart = AppDateUtils.dateOnly(sorted.last.startDate);

    final durationValues = <int>[];
    for (final period in sorted) {
      final days = period.durationInDays;
      if (days != null && days > 0) {
        durationValues.add(days);
      }
    }

    double? averageDuration;
    if (durationValues.isNotEmpty) {
      final total = durationValues.reduce((a, b) => a + b);
      averageDuration = total / durationValues.length;
    }

    final cycleLengths = <int>[];
    for (var i = 1; i < sorted.length; i++) {
      final previous = AppDateUtils.dateOnly(sorted[i - 1].startDate);
      final current = AppDateUtils.dateOnly(sorted[i].startDate);
      final length = current.difference(previous).inDays;
      if (length > 0) {
        cycleLengths.add(length);
      }
    }

    double? averageCycle;
    DateTime? nextPeriod;
    if (cycleLengths.isNotEmpty) {
      final total = cycleLengths.reduce((a, b) => a + b);
      averageCycle = total / cycleLengths.length;
      nextPeriod = lastStart.add(Duration(days: averageCycle.round()));
    }

    return CycleAnalytics(
      periodCount: sorted.length,
      cycleLengths: cycleLengths,
      averageCycleLength: averageCycle,
      averagePeriodDuration: averageDuration,
      lastPeriodStart: lastStart,
      lastPeriodDuration: sorted.last.durationInDays,
      estimatedNextPeriod: nextPeriod,
    );
  }

  String formatDays(double value) {
    if (value == value.roundToDouble()) {
      return '${value.round()} days';
    }
    return '${value.toStringAsFixed(1)} days';
  }
}
