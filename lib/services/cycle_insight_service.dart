import '../models/period_model.dart';
import '../models/symptom_model.dart';
import '../utils/date_utils.dart';

/// Explainable cycle insight from the signed-in user's own logs.
/// This is an estimate, not a medical diagnosis.
class CycleInsight {
  final bool hasEnoughHistory;
  final List<int> previousCycleLengths;
  final double? averageCycleLength;
  final double? recentAverageCycleLength;
  final double? cycleLengthVariation;
  final int? currentCycleDay;
  final DateTime? expectedPeriodDate;
  final int? possibleDelayLowDays;
  final int? possibleDelayHighDays;
  final Map<String, int> symptomFrequency;
  final Map<String, int> severityHistory;
  final List<String> explanations;
  final String possibleDelayText;
  final String patternSummary;
  final String confidenceMessage;
  final String disclaimer;

  const CycleInsight({
    required this.hasEnoughHistory,
    required this.previousCycleLengths,
    required this.possibleDelayText,
    required this.patternSummary,
    required this.confidenceMessage,
    required this.disclaimer,
    this.averageCycleLength,
    this.recentAverageCycleLength,
    this.cycleLengthVariation,
    this.currentCycleDay,
    this.expectedPeriodDate,
    this.possibleDelayLowDays,
    this.possibleDelayHighDays,
    this.symptomFrequency = const {},
    this.severityHistory = const {},
    this.explanations = const [],
  });

  static const String insufficientMessage =
      'Not enough cycle history to estimate a possible delay.';

  static const String limitedHistoryMessage =
      'This is a preliminary estimate based on limited cycle history.';

  static const String medicalDisclaimer =
      'This is an estimate based on your recorded history. '
      'It is not a medical diagnosis. Symptom notes are context only '
      'and do not mean that a symptom medically caused a delay.';
}

class CycleInsightService {
  static const int minimumCompletedCycles = 2;
  static const int establishedHistoryCycles = 3;
  static const int recentCycleWindow = 3;

  CycleInsight estimate({
    required List<PeriodModel> periods,
    List<SymptomModel> symptoms = const [],
    DateTime? now,
  }) {
    final today = AppDateUtils.dateOnly(now ?? DateTime.now());
    final symptomFrequency = _symptomFrequency(symptoms);
    final severityHistory = _severityHistory(symptoms);

    final sorted = [...periods]
      ..sort(
        (a, b) => AppDateUtils.dateOnly(a.startDate).compareTo(
          AppDateUtils.dateOnly(b.startDate),
        ),
      );

    final starts = <DateTime>[];
    for (final period in sorted) {
      final start = AppDateUtils.dateOnly(period.startDate);
      if (starts.isEmpty || starts.last != start) {
        starts.add(start);
      }
    }

    final cycleLengths = <int>[];
    for (var i = 1; i < starts.length; i++) {
      final length = starts[i].difference(starts[i - 1]).inDays;
      if (length > 0) {
        cycleLengths.add(length);
      }
    }

    if (cycleLengths.length < minimumCompletedCycles) {
      return CycleInsight(
        hasEnoughHistory: false,
        previousCycleLengths: cycleLengths,
        symptomFrequency: symptomFrequency,
        severityHistory: severityHistory,
        possibleDelayText: CycleInsight.insufficientMessage,
        patternSummary: CycleInsight.insufficientMessage,
        confidenceMessage: CycleInsight.insufficientMessage,
        disclaimer: CycleInsight.medicalDisclaimer,
        explanations: const [CycleInsight.insufficientMessage],
      );
    }

    final average = _mean(cycleLengths);
    final recentCount = cycleLengths.length < recentCycleWindow
        ? cycleLengths.length
        : recentCycleWindow;
    final recent = _mean(cycleLengths.sublist(cycleLengths.length - recentCount));
    final variation = _meanAbsoluteDeviation(cycleLengths, average);
    final expectedLength = ((0.4 * average) + (0.6 * recent)).round();
    final lastStart = starts.last;
    final expectedDate = lastStart.add(Duration(days: expectedLength));
    final daysSinceStart = today.difference(lastStart).inDays;
    final currentCycleDay = daysSinceStart + 1;
    final overdueDays = today.difference(expectedDate).inDays;

    final longerThanAverage = cycleLengths
        .where((length) => length > average.round())
        .toList();
    final variationDays = variation.round().clamp(1, 14);

    int? delayLow;
    int? delayHigh;
    late final String possibleDelayText;
    if (overdueDays <= 0) {
      possibleDelayText =
          'No possible delay estimated yet. Your recorded cycle lengths have '
          'varied by about +/-$variationDays days around your typical pattern.';
    } else {
      delayLow = overdueDays;
      delayHigh = overdueDays + variationDays;
      possibleDelayText =
          'Estimated possible delay: $delayLow-$delayHigh days, based on how '
          'much your recorded cycle lengths have varied.';
    }

    final explanations = <String>[
      'Expected period date uses 40% of your overall average cycle '
          '(${_formatDays(average)}) and 60% of your $recentCycleWindow most '
          'recent cycles (${_formatDays(recent)}).',
      'Previous cycle lengths were ${cycleLengths.join(', ')} days.',
      'Cycle-length variation (average distance from your mean) is about '
          '${_formatDays(variation)}.',
    ];

    if (cycleLengths.length < establishedHistoryCycles) {
      explanations.insert(0, CycleInsight.limitedHistoryMessage);
    }

    if (longerThanAverage.isNotEmpty) {
      explanations.add(
        'Some previous cycles were longer than your average '
        '(${longerThanAverage.join(', ')} days). That historical spread '
        'informs the possible delay range. This is not a diagnosis.',
      );
    }

    if (symptoms.isEmpty) {
      explanations.add('No symptom history is available to add cycle context.');
    } else if (_hasSimilarSymptoms(starts, symptoms, today)) {
      explanations.add('Similar symptoms were recorded in previous cycles.');
    } else {
      explanations.add(
        'Symptom logs are shown as historical context only and are not used '
        'as a medical cause of delay.',
      );
    }

    final confidenceMessage = _confidenceMessage(
      cycleCount: cycleLengths.length,
      variation: variation,
    );

    return CycleInsight(
      hasEnoughHistory: true,
      previousCycleLengths: cycleLengths,
      averageCycleLength: average,
      recentAverageCycleLength: recent,
      cycleLengthVariation: variation,
      currentCycleDay: currentCycleDay < 1 ? 1 : currentCycleDay,
      expectedPeriodDate: expectedDate,
      possibleDelayLowDays: delayLow,
      possibleDelayHighDays: delayHigh,
      symptomFrequency: symptomFrequency,
      severityHistory: severityHistory,
      explanations: explanations,
      possibleDelayText: possibleDelayText,
      patternSummary: explanations.join(' '),
      confidenceMessage: confidenceMessage,
      disclaimer: CycleInsight.medicalDisclaimer,
    );
  }

  bool _hasSimilarSymptoms(
    List<DateTime> starts,
    List<SymptomModel> symptoms,
    DateTime today,
  ) {
    if (starts.length < 2) {
      return false;
    }
    final lastStart = starts.last;
    final currentNames = <String>{};
    final previousNames = <String>{};

    for (final log in symptoms) {
      final date = AppDateUtils.dateOnly(log.date);
      final names = log.symptoms.map((item) => item.toLowerCase().trim());
      if (date.isBefore(lastStart)) {
        previousNames.addAll(names);
      } else if (!date.isAfter(today)) {
        currentNames.addAll(names);
      }
    }

    currentNames.removeWhere((name) => name.isEmpty);
    previousNames.removeWhere((name) => name.isEmpty);
    if (currentNames.isEmpty || previousNames.isEmpty) {
      return false;
    }
    return currentNames.intersection(previousNames).isNotEmpty;
  }

  Map<String, int> _symptomFrequency(List<SymptomModel> symptoms) {
    final counts = <String, int>{};
    for (final log in symptoms) {
      for (final name in log.symptoms) {
        final key = name.trim();
        if (key.isEmpty) {
          continue;
        }
        counts[key] = (counts[key] ?? 0) + 1;
      }
    }
    return counts;
  }

  Map<String, int> _severityHistory(List<SymptomModel> symptoms) {
    final counts = <String, int>{};
    for (final log in symptoms) {
      final key = log.severity.trim();
      if (key.isEmpty) {
        continue;
      }
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  double _mean(List<int> values) {
    final total = values.reduce((a, b) => a + b);
    return total / values.length;
  }

  double _meanAbsoluteDeviation(List<int> values, double mean) {
    var total = 0.0;
    for (final value in values) {
      total += (value - mean).abs();
    }
    return total / values.length;
  }

  String _confidenceMessage({
    required int cycleCount,
    required double variation,
  }) {
    var quality = 'Low confidence';
    if (cycleCount >= 7) {
      quality = 'Higher confidence';
    } else if (cycleCount >= 4) {
      quality = 'Moderate confidence';
    }

    if (cycleCount < establishedHistoryCycles) {
      var message =
          'Low: this is a preliminary estimate based on limited cycle history '
          '($cycleCount recorded cycles).';
      if (variation >= 4) {
        message +=
            ' Cycle lengths have varied widely, so the possible delay range is wider.';
      }
      return message;
    }

    var message =
        '$quality: based on $cycleCount recorded cycles from your history.';
    if (variation >= 4) {
      message +=
          ' Cycle lengths have varied widely, so the possible delay range is wider.';
    }
    return message;
  }

  String _formatDays(double value) {
    if (value == value.roundToDouble()) {
      return '${value.round()} days';
    }
    return '${value.toStringAsFixed(1)} days';
  }
}
