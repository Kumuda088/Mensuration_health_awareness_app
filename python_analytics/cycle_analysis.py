"""Offline cycle analytics for period logs.

Cycle length is the number of days from one period start date to the next,
matching the Flutter CycleService. This is not a medical diagnosis.
"""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Any, Mapping, Sequence

import numpy as np
import pandas as pd

REQUIRED_COLUMNS = ("start_date", "end_date", "duration")
SAMPLE_DATA_PATH = Path(__file__).with_name("sample_periods.csv")


@dataclass(frozen=True)
class CycleAnalysisResult:
    """Numeric summaries. Missing values are None when data is insufficient."""

    period_count: int
    cycle_count: int
    average_cycle_length: float | None
    average_period_duration: float | None
    minimum_cycle_length: float | None
    maximum_cycle_length: float | None
    estimated_next_period_start: pd.Timestamp | None
    cycle_lengths: list[int]

    def to_dict(self) -> dict[str, Any]:
        next_start = self.estimated_next_period_start
        return {
            "period_count": self.period_count,
            "cycle_count": self.cycle_count,
            "average_cycle_length": self.average_cycle_length,
            "average_period_duration": self.average_period_duration,
            "minimum_cycle_length": self.minimum_cycle_length,
            "maximum_cycle_length": self.maximum_cycle_length,
            "estimated_next_period_start": (
                None if next_start is None else next_start.date().isoformat()
            ),
            "cycle_lengths": self.cycle_lengths,
        }


def _empty_result(period_count: int = 0) -> CycleAnalysisResult:
    return CycleAnalysisResult(
        period_count=period_count,
        cycle_count=0,
        average_cycle_length=None,
        average_period_duration=None,
        minimum_cycle_length=None,
        maximum_cycle_length=None,
        estimated_next_period_start=None,
        cycle_lengths=[],
    )


def load_period_records(source: str | Path | pd.DataFrame) -> pd.DataFrame:
    """Load period rows from a CSV path or an existing DataFrame."""
    if isinstance(source, pd.DataFrame):
        frame = source.copy()
    else:
        frame = pd.read_csv(source)

    missing = [column for column in REQUIRED_COLUMNS if column not in frame.columns]
    if missing:
        raise ValueError(f"Period records must include columns: {', '.join(REQUIRED_COLUMNS)}")

    records = pd.DataFrame(
        {
            "start_date": pd.to_datetime(frame["start_date"], errors="coerce"),
            "end_date": pd.to_datetime(frame["end_date"], errors="coerce"),
            "duration": pd.to_numeric(frame["duration"], errors="coerce"),
        }
    )
    records = records.dropna(subset=["start_date"]).copy()
    records["start_date"] = records["start_date"].dt.normalize()
    records["end_date"] = records["end_date"].dt.normalize()

    computed_duration = (records["end_date"] - records["start_date"]).dt.days + 1
    records["duration"] = records["duration"].where(
        records["duration"].notna() & (records["duration"] > 0),
        computed_duration,
    )
    records = records.sort_values("start_date").drop_duplicates(subset=["start_date"])
    records = records.reset_index(drop=True)
    return records


def analyze_cycles(
    records: str | Path | pd.DataFrame | Sequence[Mapping[str, Any]],
) -> CycleAnalysisResult:
    """Return cycle statistics. Safe for empty or single-period input."""
    if isinstance(records, Sequence) and not isinstance(records, (str, bytes, pd.DataFrame)):
        frame = pd.DataFrame(list(records))
    else:
        frame = records  # type: ignore[assignment]

    try:
        periods = load_period_records(frame)
    except (ValueError, pd.errors.EmptyDataError):
        return _empty_result()

    if periods.empty:
        return _empty_result()

    durations = periods["duration"].to_numpy(dtype=float)
    valid_durations = durations[np.isfinite(durations) & (durations > 0)]
    average_duration = (
        float(np.mean(valid_durations)) if valid_durations.size else None
    )

    starts = periods["start_date"].to_numpy()
    if starts.size < 2:
        return CycleAnalysisResult(
            period_count=int(starts.size),
            cycle_count=0,
            average_cycle_length=None,
            average_period_duration=average_duration,
            minimum_cycle_length=None,
            maximum_cycle_length=None,
            estimated_next_period_start=None,
            cycle_lengths=[],
        )

    raw_gaps = np.diff(starts).astype("timedelta64[D]").astype(int)
    cycle_lengths = raw_gaps[raw_gaps > 0]
    if cycle_lengths.size == 0:
        return CycleAnalysisResult(
            period_count=int(starts.size),
            cycle_count=0,
            average_cycle_length=None,
            average_period_duration=average_duration,
            minimum_cycle_length=None,
            maximum_cycle_length=None,
            estimated_next_period_start=None,
            cycle_lengths=[],
        )

    average_cycle = float(np.mean(cycle_lengths))
    last_start = pd.Timestamp(periods["start_date"].iloc[-1])
    next_start = last_start + pd.Timedelta(days=int(round(average_cycle)))

    return CycleAnalysisResult(
        period_count=int(starts.size),
        cycle_count=int(cycle_lengths.size),
        average_cycle_length=average_cycle,
        average_period_duration=average_duration,
        minimum_cycle_length=float(np.min(cycle_lengths)),
        maximum_cycle_length=float(np.max(cycle_lengths)),
        estimated_next_period_start=next_start,
        cycle_lengths=[int(value) for value in cycle_lengths],
    )


MINIMUM_COMPLETED_CYCLES = 2
ESTABLISHED_HISTORY_CYCLES = 3
RECENT_CYCLE_WINDOW = 3
INSUFFICIENT_DELAY_MESSAGE = (
    "Not enough cycle history to estimate a possible delay."
)
LIMITED_HISTORY_MESSAGE = (
    "This is a preliminary estimate based on limited cycle history."
)
MEDICAL_DISCLAIMER = (
    "This is an estimate based on your recorded history. "
    "It is not a medical diagnosis. Symptom notes are context only "
    "and do not mean that a symptom medically caused a delay."
)


@dataclass(frozen=True)
class DelayEstimate:
    has_enough_history: bool
    previous_cycle_lengths: list[int]
    average_cycle_length: float | None
    recent_average_cycle_length: float | None
    cycle_length_variation: float | None
    current_cycle_day: int | None
    expected_period_date: pd.Timestamp | None
    possible_delay_low_days: int | None
    possible_delay_high_days: int | None
    symptom_frequency: dict[str, int]
    severity_history: dict[str, int]
    explanations: list[str]
    possible_delay_text: str
    pattern_summary: str
    confidence_message: str
    disclaimer: str

    def to_dict(self) -> dict[str, Any]:
        expected = self.expected_period_date
        return {
            "has_enough_history": self.has_enough_history,
            "previous_cycle_lengths": self.previous_cycle_lengths,
            "average_cycle_length": self.average_cycle_length,
            "recent_average_cycle_length": self.recent_average_cycle_length,
            "cycle_length_variation": self.cycle_length_variation,
            "current_cycle_day": self.current_cycle_day,
            "expected_period_date": None
            if expected is None
            else expected.date().isoformat(),
            "possible_delay_low_days": self.possible_delay_low_days,
            "possible_delay_high_days": self.possible_delay_high_days,
            "symptom_frequency": self.symptom_frequency,
            "severity_history": self.severity_history,
            "explanations": self.explanations,
            "possible_delay_text": self.possible_delay_text,
            "pattern_summary": self.pattern_summary,
            "confidence_message": self.confidence_message,
            "disclaimer": self.disclaimer,
        }


def _records_to_frame(
    records: str | Path | pd.DataFrame | Sequence[Mapping[str, Any]],
) -> pd.DataFrame:
    if isinstance(records, Sequence) and not isinstance(records, (str, bytes, pd.DataFrame)):
        return pd.DataFrame(list(records))
    return records  # type: ignore[return-value]


def _symptom_stats(
    symptoms: Sequence[Mapping[str, Any]] | pd.DataFrame | None,
) -> tuple[dict[str, int], dict[str, int], pd.DataFrame]:
    if symptoms is None:
        return {}, {}, pd.DataFrame(columns=["date", "symptoms", "severity"])
    frame = pd.DataFrame(symptoms) if not isinstance(symptoms, pd.DataFrame) else symptoms.copy()
    if frame.empty:
        return {}, {}, pd.DataFrame(columns=["date", "symptoms", "severity"])

    if "date" not in frame.columns:
        return {}, {}, pd.DataFrame(columns=["date", "symptoms", "severity"])

    frame["date"] = pd.to_datetime(frame["date"], errors="coerce").dt.normalize()
    frame = frame.dropna(subset=["date"])
    if "severity" not in frame.columns:
        frame["severity"] = ""
    if "symptoms" not in frame.columns:
        frame["symptoms"] = [[] for _ in range(len(frame))]

    frequency: dict[str, int] = {}
    severity_history: dict[str, int] = {}
    exploded_rows: list[dict[str, Any]] = []
    for _, row in frame.iterrows():
        severity = str(row.get("severity") or "").strip()
        if severity:
            severity_history[severity] = severity_history.get(severity, 0) + 1
        names = row.get("symptoms")
        if isinstance(names, str):
            names = [part.strip() for part in names.split(",") if part.strip()]
        elif names is None or (isinstance(names, float) and np.isnan(names)):
            names = []
        else:
            names = [str(item).strip() for item in names if str(item).strip()]
        for name in names:
            frequency[name] = frequency.get(name, 0) + 1
        exploded_rows.append(
            {"date": row["date"], "symptoms": names, "severity": severity}
        )
    return frequency, severity_history, pd.DataFrame(exploded_rows)


def estimate_possible_delay(
    records: str | Path | pd.DataFrame | Sequence[Mapping[str, Any]],
    symptoms: Sequence[Mapping[str, Any]] | pd.DataFrame | None = None,
    today: str | pd.Timestamp | None = None,
) -> DelayEstimate:
    """Explainable delay estimate from historical cycle lengths.

    0-1 completed cycles: no delay estimate.
    2 completed cycles: preliminary estimate with low data quality.
    3 or more: standard estimate. Symptoms are contextual only.
    """
    frequency, severity_history, symptom_frame = _symptom_stats(symptoms)
    as_of = pd.Timestamp(today).normalize() if today is not None else pd.Timestamp.today().normalize()

    def insufficient() -> DelayEstimate:
        return DelayEstimate(
            has_enough_history=False,
            previous_cycle_lengths=[],
            average_cycle_length=None,
            recent_average_cycle_length=None,
            cycle_length_variation=None,
            current_cycle_day=None,
            expected_period_date=None,
            possible_delay_low_days=None,
            possible_delay_high_days=None,
            symptom_frequency=frequency,
            severity_history=severity_history,
            explanations=[INSUFFICIENT_DELAY_MESSAGE],
            possible_delay_text=INSUFFICIENT_DELAY_MESSAGE,
            pattern_summary=INSUFFICIENT_DELAY_MESSAGE,
            confidence_message=INSUFFICIENT_DELAY_MESSAGE,
            disclaimer=MEDICAL_DISCLAIMER,
        )

    try:
        periods = load_period_records(_records_to_frame(records))
    except (ValueError, pd.errors.EmptyDataError):
        return insufficient()

    if periods.empty or len(periods) < 2:
        return insufficient()

    starts = periods["start_date"].to_numpy()
    raw_gaps = np.diff(starts).astype("timedelta64[D]").astype(int)
    cycle_lengths = raw_gaps[raw_gaps > 0]
    if cycle_lengths.size < MINIMUM_COMPLETED_CYCLES:
        return DelayEstimate(
            has_enough_history=False,
            previous_cycle_lengths=[int(value) for value in cycle_lengths],
            average_cycle_length=None,
            recent_average_cycle_length=None,
            cycle_length_variation=None,
            current_cycle_day=None,
            expected_period_date=None,
            possible_delay_low_days=None,
            possible_delay_high_days=None,
            symptom_frequency=frequency,
            severity_history=severity_history,
            explanations=[INSUFFICIENT_DELAY_MESSAGE],
            possible_delay_text=INSUFFICIENT_DELAY_MESSAGE,
            pattern_summary=INSUFFICIENT_DELAY_MESSAGE,
            confidence_message=INSUFFICIENT_DELAY_MESSAGE,
            disclaimer=MEDICAL_DISCLAIMER,
        )

    average = float(np.mean(cycle_lengths))
    recent_n = min(RECENT_CYCLE_WINDOW, int(cycle_lengths.size))
    recent_average = float(np.mean(cycle_lengths[-recent_n:]))
    variation = float(np.mean(np.abs(cycle_lengths - average)))
    expected_length = int(round((0.4 * average) + (0.6 * recent_average)))
    last_start = pd.Timestamp(periods["start_date"].iloc[-1]).normalize()
    expected_date = last_start + pd.Timedelta(days=expected_length)
    days_since_start = int((as_of - last_start).days)
    current_cycle_day = max(1, days_since_start + 1)
    overdue_days = int((as_of - expected_date).days)
    variation_days = int(max(1, min(14, round(variation))))

    longer_than_average = [
        int(length) for length in cycle_lengths if length > round(average)
    ]
    lengths_list = [int(value) for value in cycle_lengths]

    if overdue_days <= 0:
        delay_low = None
        delay_high = None
        possible_delay_text = (
            "No possible delay estimated yet. Your recorded cycle lengths have "
            f"varied by about +/-{variation_days} days around your typical pattern."
        )
    else:
        delay_low = overdue_days
        delay_high = overdue_days + variation_days
        possible_delay_text = (
            f"Estimated possible delay: {delay_low}-{delay_high} days, based on how "
            "much your recorded cycle lengths have varied."
        )

    explanations = [
        "Expected period date uses 40% of your overall average cycle "
        f"({average:.1f} days) and 60% of your {RECENT_CYCLE_WINDOW} most "
        f"recent cycles ({recent_average:.1f} days).",
        "Previous cycle lengths were "
        + ", ".join(str(value) for value in lengths_list)
        + " days.",
        f"Cycle-length variation (average distance from your mean) is about {variation:.1f} days.",
    ]
    if int(cycle_lengths.size) < ESTABLISHED_HISTORY_CYCLES:
        explanations.insert(0, LIMITED_HISTORY_MESSAGE)
    if longer_than_average:
        explanations.append(
            "Some previous cycles were longer than your average "
            f"({', '.join(str(value) for value in longer_than_average)} days). "
            "That historical spread informs the possible delay range. This is not a diagnosis."
        )

    if symptom_frame.empty:
        explanations.append("No symptom history is available to add cycle context.")
    else:
        last_start_ts = last_start
        current_names: set[str] = set()
        previous_names: set[str] = set()
        for _, row in symptom_frame.iterrows():
            names = {str(name).strip().lower() for name in row["symptoms"] if str(name).strip()}
            if row["date"] < last_start_ts:
                previous_names.update(names)
            elif row["date"] <= as_of:
                current_names.update(names)
        if current_names and previous_names and current_names.intersection(previous_names):
            explanations.append("Similar symptoms were recorded in previous cycles.")
        else:
            explanations.append(
                "Symptom logs are shown as historical context only and are not used "
                "as a medical cause of delay."
            )

    cycle_count = int(cycle_lengths.size)
    if cycle_count < ESTABLISHED_HISTORY_CYCLES:
        confidence = (
            "Low: this is a preliminary estimate based on limited cycle history "
            f"({cycle_count} recorded cycles)."
        )
    elif cycle_count >= 7:
        confidence = (
            f"Higher confidence: based on {cycle_count} recorded cycles from your history."
        )
    elif cycle_count >= 4:
        confidence = (
            f"Moderate confidence: based on {cycle_count} recorded cycles from your history."
        )
    else:
        confidence = (
            f"Low confidence: based on {cycle_count} recorded cycles from your history."
        )
    if variation >= 4:
        confidence += (
            " Cycle lengths have varied widely, so the possible delay range is wider."
        )

    return DelayEstimate(
        has_enough_history=True,
        previous_cycle_lengths=lengths_list,
        average_cycle_length=average,
        recent_average_cycle_length=recent_average,
        cycle_length_variation=variation,
        current_cycle_day=current_cycle_day,
        expected_period_date=expected_date,
        possible_delay_low_days=delay_low,
        possible_delay_high_days=delay_high,
        symptom_frequency=frequency,
        severity_history=severity_history,
        explanations=explanations,
        possible_delay_text=possible_delay_text,
        pattern_summary=" ".join(explanations),
        confidence_message=confidence,
        disclaimer=MEDICAL_DISCLAIMER,
    )


def _format_optional(value: float | None, suffix: str = " days") -> str:
    if value is None:
        return "Not enough data"
    if float(value).is_integer():
        return f"{int(value)}{suffix}"
    return f"{value:.1f}{suffix}"


def _print_result(title: str, result: CycleAnalysisResult) -> None:
    summary = result.to_dict()
    print(title)
    print(f"  Period records: {summary['period_count']}")
    print(f"  Cycle lengths: {summary['cycle_lengths'] or 'none'}")
    print(f"  Average cycle length: {_format_optional(result.average_cycle_length)}")
    print(f"  Average period duration: {_format_optional(result.average_period_duration)}")
    print(f"  Minimum cycle length: {_format_optional(result.minimum_cycle_length)}")
    print(f"  Maximum cycle length: {_format_optional(result.maximum_cycle_length)}")
    next_start = summary["estimated_next_period_start"]
    print(f"  Estimated next period start: {next_start or 'Not enough data'}")
    print()


def _print_delay(title: str, estimate: DelayEstimate) -> None:
    data = estimate.to_dict()
    print(title)
    print(f"  Enough history: {data['has_enough_history']}")
    print(f"  Cycle lengths: {data['previous_cycle_lengths'] or 'none'}")
    print(f"  Average cycle length: {_format_optional(estimate.average_cycle_length)}")
    print(f"  Recent average cycle length: {_format_optional(estimate.recent_average_cycle_length)}")
    print(f"  Cycle-length variation: {_format_optional(estimate.cycle_length_variation)}")
    print(f"  Current cycle day: {data['current_cycle_day'] or 'Not enough data'}")
    print(f"  Expected period date: {data['expected_period_date'] or 'Not estimated'}")
    print(f"  Possible delay: {data['possible_delay_text']}")
    print(f"  Data quality: {data['confidence_message']}")
    print(f"  Pattern summary: {data['pattern_summary']}")
    print()


if __name__ == "__main__":
    sample = analyze_cycles(SAMPLE_DATA_PATH)
    _print_result("Sample dataset", sample)

    empty = analyze_cycles(pd.DataFrame(columns=list(REQUIRED_COLUMNS)))
    _print_result("Empty dataset", empty)

    one_period = analyze_cycles(
        [
            {"start_date": "2026-05-01", "end_date": "2026-05-05", "duration": 5},
        ]
    )
    _print_result("Insufficient dataset (one period)", one_period)

    regular = [
        {"start_date": "2026-05-04", "end_date": "2026-05-08", "duration": 5},
        {"start_date": "2026-06-01", "end_date": "2026-06-05", "duration": 5},
        {"start_date": "2026-06-29", "end_date": "2026-07-03", "duration": 5},
        {"start_date": "2026-07-27", "end_date": "2026-07-31", "duration": 5},
    ]
    _print_delay(
        "Delay estimate: regular cycles",
        estimate_possible_delay(regular, symptoms=None, today="2026-08-26"),
    )

    longer = [
        {"start_date": "2026-04-01", "end_date": "2026-04-06", "duration": 6},
        {"start_date": "2026-05-03", "end_date": "2026-05-08", "duration": 6},
        {"start_date": "2026-06-05", "end_date": "2026-06-11", "duration": 7},
        {"start_date": "2026-07-07", "end_date": "2026-07-13", "duration": 7},
    ]
    _print_delay(
        "Delay estimate: longer-cycle pattern",
        estimate_possible_delay(longer, today="2026-08-12"),
    )

    _print_delay(
        "Delay estimate: insufficient data",
        estimate_possible_delay(
            [
                {"start_date": "2026-07-01", "end_date": "2026-07-05", "duration": 5},
                {"start_date": "2026-07-29", "end_date": "2026-08-02", "duration": 5},
            ],
            today="2026-08-20",
        ),
    )

    _print_delay(
        "Delay estimate: no symptom history",
        estimate_possible_delay(regular, symptoms=[], today="2026-08-20"),
    )
