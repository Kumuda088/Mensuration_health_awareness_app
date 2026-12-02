import unittest

from cycle_analysis import (
    INSUFFICIENT_DELAY_MESSAGE,
    LIMITED_HISTORY_MESSAGE,
    analyze_cycles,
    estimate_possible_delay,
)

TWO_CYCLE_PERIODS = [
    {"start_date": "2026-06-01", "end_date": "2026-06-05", "duration": 5},
    {"start_date": "2026-06-29", "end_date": "2026-07-03", "duration": 5},
    {"start_date": "2026-07-27", "end_date": "2026-07-31", "duration": 5},
]

REGULAR_PERIODS = [
    {"start_date": "2026-05-04", "end_date": "2026-05-08", "duration": 5},
    {"start_date": "2026-06-01", "end_date": "2026-06-05", "duration": 5},
    {"start_date": "2026-06-29", "end_date": "2026-07-03", "duration": 5},
    {"start_date": "2026-07-27", "end_date": "2026-07-31", "duration": 5},
]

LONGER_PERIODS = [
    {"start_date": "2026-04-01", "end_date": "2026-04-06", "duration": 6},
    {"start_date": "2026-05-03", "end_date": "2026-05-08", "duration": 6},
    {"start_date": "2026-06-05", "end_date": "2026-06-11", "duration": 7},
    {"start_date": "2026-07-07", "end_date": "2026-07-13", "duration": 7},
]


class CycleDelayTests(unittest.TestCase):
    def test_sample_analysis_still_works(self):
        result = analyze_cycles("sample_periods.csv")
        self.assertEqual(result.period_count, 5)
        self.assertEqual(result.cycle_lengths, [28, 29, 28, 29])
        self.assertAlmostEqual(result.average_cycle_length, 28.5)
        self.assertEqual(result.estimated_next_period_start.date().isoformat(), "2026-05-25")

    def test_one_completed_cycle_is_insufficient(self):
        estimate = estimate_possible_delay(
            [
                {"start_date": "2026-07-01", "end_date": "2026-07-05", "duration": 5},
                {"start_date": "2026-07-29", "end_date": "2026-08-02", "duration": 5},
            ],
            today="2026-08-20",
        )
        self.assertEqual(estimate.previous_cycle_lengths, [28])
        self.assertFalse(estimate.has_enough_history)
        self.assertEqual(estimate.possible_delay_text, INSUFFICIENT_DELAY_MESSAGE)
        self.assertEqual(estimate.confidence_message, INSUFFICIENT_DELAY_MESSAGE)

    def test_two_completed_cycles_are_preliminary_low(self):
        estimate = estimate_possible_delay(TWO_CYCLE_PERIODS, today="2026-08-26")
        self.assertTrue(estimate.has_enough_history)
        self.assertEqual(estimate.previous_cycle_lengths, [28, 28])
        self.assertEqual(estimate.expected_period_date.date().isoformat(), "2026-08-24")
        self.assertTrue(estimate.confidence_message.startswith("Low:"))
        self.assertIn("limited cycle history", estimate.confidence_message)
        self.assertIn(LIMITED_HISTORY_MESSAGE, estimate.pattern_summary)
        self.assertIn("not a medical diagnosis", estimate.disclaimer.lower())

    def test_three_completed_cycles_use_standard_estimate(self):
        estimate = estimate_possible_delay(REGULAR_PERIODS, symptoms=None, today="2026-08-26")
        self.assertTrue(estimate.has_enough_history)
        self.assertEqual(estimate.previous_cycle_lengths, [28, 28, 28])
        self.assertEqual(estimate.expected_period_date.date().isoformat(), "2026-08-24")
        self.assertEqual(estimate.possible_delay_low_days, 2)
        self.assertGreaterEqual(estimate.possible_delay_high_days, 2)
        self.assertIn("Estimated possible delay", estimate.possible_delay_text)
        self.assertIn("low confidence", estimate.confidence_message.lower())
        self.assertNotIn(LIMITED_HISTORY_MESSAGE, estimate.pattern_summary)

    def test_longer_cycle_pattern(self):
        estimate = estimate_possible_delay(LONGER_PERIODS, today="2026-08-12")
        self.assertTrue(estimate.has_enough_history)
        self.assertEqual(estimate.previous_cycle_lengths, [32, 33, 32])
        self.assertGreater(estimate.average_cycle_length, 31)
        self.assertIsNotNone(estimate.expected_period_date)
        self.assertIn("32", estimate.pattern_summary)

    def test_no_symptom_history(self):
        estimate = estimate_possible_delay(REGULAR_PERIODS, symptoms=[], today="2026-08-20")
        self.assertEqual(estimate.symptom_frequency, {})
        self.assertEqual(estimate.severity_history, {})
        self.assertIn("No symptom history", estimate.pattern_summary)
        self.assertIn("not a medical diagnosis", estimate.disclaimer.lower())
        self.assertNotIn("causes", estimate.pattern_summary.lower())


if __name__ == "__main__":
    unittest.main()
