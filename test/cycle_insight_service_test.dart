import 'package:flutter_test/flutter_test.dart';
import 'package:menstrual_health_app/models/period_model.dart';
import 'package:menstrual_health_app/models/symptom_model.dart';
import 'package:menstrual_health_app/services/cycle_insight_service.dart';

PeriodModel _period(String id, DateTime start) {
  return PeriodModel(
    id: id,
    userId: 'user-1',
    startDate: start,
    endDate: start.add(const Duration(days: 4)),
    duration: 5,
  );
}

void main() {
  final service = CycleInsightService();

  test('1 completed cycle shows the insufficient message', () {
    final insight = service.estimate(
      periods: [
        _period('1', DateTime(2026, 7, 1)),
        _period('2', DateTime(2026, 7, 29)),
      ],
    );

    expect(insight.previousCycleLengths, [28]);
    expect(insight.hasEnoughHistory, isFalse);
    expect(insight.possibleDelayText, CycleInsight.insufficientMessage);
    expect(insight.confidenceMessage, CycleInsight.insufficientMessage);
    expect(insight.disclaimer, CycleInsight.medicalDisclaimer);
  });

  test('2 completed cycles allow a preliminary Low estimate', () {
    final insight = service.estimate(
      now: DateTime(2026, 8, 26),
      periods: [
        _period('1', DateTime(2026, 6, 1)),
        _period('2', DateTime(2026, 6, 29)),
        _period('3', DateTime(2026, 7, 27)),
      ],
    );

    expect(insight.previousCycleLengths, [28, 28]);
    expect(insight.hasEnoughHistory, isTrue);
    expect(insight.expectedPeriodDate, DateTime(2026, 8, 24));
    expect(insight.confidenceMessage, startsWith('Low:'));
    expect(insight.confidenceMessage, contains('limited cycle history'));
    expect(insight.patternSummary, contains('limited cycle history'));
    expect(insight.disclaimer, contains('not a medical diagnosis'));
  });

  test('3 completed cycles use the existing estimate logic', () {
    final insight = service.estimate(
      now: DateTime(2026, 8, 26),
      periods: [
        _period('1', DateTime(2026, 5, 4)),
        _period('2', DateTime(2026, 6, 1)),
        _period('3', DateTime(2026, 6, 29)),
        _period('4', DateTime(2026, 7, 27)),
      ],
      symptoms: const [],
    );

    expect(insight.hasEnoughHistory, isTrue);
    expect(insight.previousCycleLengths, [28, 28, 28]);
    expect(insight.expectedPeriodDate, DateTime(2026, 8, 24));
    expect(insight.possibleDelayLowDays, 2);
    expect(insight.possibleDelayHighDays, greaterThanOrEqualTo(2));
    expect(insight.possibleDelayText, contains('Estimated possible delay'));
    expect(insight.confidenceMessage, contains('Low confidence'));
    expect(insight.explanations.join(' '), isNot(contains('limited cycle history')));
    expect(insight.explanations.join(' '), contains('No symptom history'));
  });

  test('longer-cycle pattern uses historical variation', () {
    final insight = service.estimate(
      now: DateTime(2026, 8, 12),
      periods: [
        _period('1', DateTime(2026, 4, 1)),
        _period('2', DateTime(2026, 5, 3)),
        _period('3', DateTime(2026, 6, 5)),
        _period('4', DateTime(2026, 7, 7)),
      ],
    );

    expect(insight.hasEnoughHistory, isTrue);
    expect(insight.previousCycleLengths, [32, 33, 32]);
    expect(insight.averageCycleLength, closeTo(32.3, 0.1));
    expect(insight.expectedPeriodDate, isNotNull);
    expect(
      insight.expectedPeriodDate!.isAfter(DateTime(2026, 7, 7)),
      isTrue,
    );
    expect(insight.patternSummary, contains('32'));
  });

  test('no symptom history is described as context only', () {
    final insight = service.estimate(
      now: DateTime(2026, 8, 20),
      periods: [
        _period('1', DateTime(2026, 5, 4)),
        _period('2', DateTime(2026, 6, 1)),
        _period('3', DateTime(2026, 6, 29)),
        _period('4', DateTime(2026, 7, 27)),
      ],
      symptoms: const [],
    );

    expect(insight.symptomFrequency, isEmpty);
    expect(insight.severityHistory, isEmpty);
    expect(insight.patternSummary, contains('No symptom history'));
    expect(insight.disclaimer, contains('not a medical diagnosis'));
  });

  test('similar symptoms are mentioned without claiming they cause delay', () {
    final insight = service.estimate(
      now: DateTime(2026, 8, 20),
      periods: [
        _period('1', DateTime(2026, 5, 4)),
        _period('2', DateTime(2026, 6, 1)),
        _period('3', DateTime(2026, 6, 29)),
        _period('4', DateTime(2026, 7, 27)),
      ],
      symptoms: [
        SymptomModel(
          id: 's1',
          userId: 'user-1',
          date: DateTime(2026, 6, 10),
          symptoms: const ['Fatigue', 'Cramps'],
          severity: 'Mild',
        ),
        SymptomModel(
          id: 's2',
          userId: 'user-1',
          date: DateTime(2026, 8, 10),
          symptoms: const ['Fatigue'],
          severity: 'Moderate',
        ),
      ],
    );

    expect(insight.symptomFrequency['Fatigue'], 2);
    expect(insight.severityHistory['Mild'], 1);
    expect(
      insight.explanations.join(' '),
      contains('Similar symptoms were recorded in previous cycles.'),
    );
    expect(insight.explanations.join(' ').toLowerCase(), isNot(contains('causes')));
  });
}
