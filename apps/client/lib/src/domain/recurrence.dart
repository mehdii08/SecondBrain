enum RecurrencePattern { daily, weekdays, weekly, monthly, yearly, custom }

enum RecurrenceUnit { day, week, month, year }

enum RecurrenceBasis { dueDate, completionDate }

/// A repeat rule attached to a task or event series.
///
/// [interval] and [unit] are used by custom rules. Preset patterns always use
/// an interval of one. Completion-date rules are meaningful for tasks; events
/// must use [RecurrenceBasis.dueDate].
class RecurrenceRule {
  const RecurrenceRule({
    required this.pattern,
    this.interval = 1,
    this.unit = RecurrenceUnit.day,
    this.basis = RecurrenceBasis.dueDate,
  });

  final RecurrencePattern pattern;
  final int interval;
  final RecurrenceUnit unit;
  final RecurrenceBasis basis;

  bool get isValid => interval > 0;

  Map<String, Object?> toMap() => {
    'pattern': pattern.name,
    'interval': interval,
    'unit': unit.name,
    'basis': basis.name,
  };

  factory RecurrenceRule.fromMap(Map<String, Object?> map) => RecurrenceRule(
    pattern: RecurrencePattern.values.byName(map['pattern'] as String),
    interval: map['interval'] as int? ?? 1,
    unit: RecurrenceUnit.values.byName(map['unit'] as String? ?? 'day'),
    basis: RecurrenceBasis.values.byName(map['basis'] as String? ?? 'dueDate'),
  );
}

/// Returns scheduled calendar dates in the inclusive [from]–[through] range.
/// The anchor is the original start date, so month-end and leap-day rules do
/// not drift after a short month.
List<DateTime> recurrenceDates({
  required DateTime anchor,
  required RecurrenceRule rule,
  required DateTime from,
  required DateTime through,
  int limit = 1000,
}) {
  if (!rule.isValid) throw ArgumentError('Repeat interval must be positive.');
  if (limit < 1) return const [];

  final start = _dateOnly(anchor);
  final lowerBound = _dateOnly(from);
  final upperBound = _dateOnly(through);
  if (upperBound.isBefore(start) || upperBound.isBefore(lowerBound)) {
    return const [];
  }

  if (rule.pattern == RecurrencePattern.weekdays) {
    final dates = <DateTime>[];
    var firstCandidate = start.isAfter(lowerBound) ? start : lowerBound;
    while (firstCandidate.weekday > DateTime.friday) {
      firstCandidate = firstCandidate.add(const Duration(days: 1));
    }
    for (
      var candidate = firstCandidate;
      !candidate.isAfter(upperBound) && dates.length < limit;
      candidate = DateTime(candidate.year, candidate.month, candidate.day + 1)
    ) {
      if (candidate.weekday >= DateTime.monday &&
          candidate.weekday <= DateTime.friday) {
        dates.add(candidate);
      }
    }
    return dates;
  }

  final unit = rule.pattern == RecurrencePattern.custom
      ? rule.unit
      : switch (rule.pattern) {
          RecurrencePattern.daily => RecurrenceUnit.day,
          RecurrencePattern.weekly => RecurrenceUnit.week,
          RecurrencePattern.monthly => RecurrenceUnit.month,
          RecurrencePattern.yearly => RecurrenceUnit.year,
          RecurrencePattern.weekdays => RecurrenceUnit.day,
          RecurrencePattern.custom => rule.unit,
        };
  final interval = rule.pattern == RecurrencePattern.custom ? rule.interval : 1;

  var index = _firstCandidateIndex(start, lowerBound, unit, interval);
  final dates = <DateTime>[];
  while (dates.length < limit) {
    final candidate = _dateAt(start, index, unit, interval);
    if (candidate.isAfter(upperBound)) break;
    if (!candidate.isBefore(lowerBound)) dates.add(candidate);
    index++;
  }
  return dates;
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Returns the next scheduled date from the completion date of an occurrence.
/// This is used only when a task's recurrence basis is completion date.
DateTime nextRecurrenceDate(DateTime completedAt, RecurrenceRule rule) {
  if (!rule.isValid) throw ArgumentError('Repeat interval must be positive.');
  final anchor = _dateOnly(completedAt);
  final unit = rule.pattern == RecurrencePattern.custom
      ? rule.unit
      : switch (rule.pattern) {
          RecurrencePattern.daily ||
          RecurrencePattern.weekdays => RecurrenceUnit.day,
          RecurrencePattern.weekly => RecurrenceUnit.week,
          RecurrencePattern.monthly => RecurrenceUnit.month,
          RecurrencePattern.yearly => RecurrenceUnit.year,
          RecurrencePattern.custom => rule.unit,
        };
  final interval = rule.pattern == RecurrencePattern.custom ? rule.interval : 1;
  var next = _dateAt(anchor, 1, unit, interval);
  if (rule.pattern == RecurrencePattern.weekdays) {
    while (next.weekday == DateTime.saturday ||
        next.weekday == DateTime.sunday) {
      next = next.add(const Duration(days: 1));
    }
  }
  return next;
}

int _firstCandidateIndex(
  DateTime anchor,
  DateTime lowerBound,
  RecurrenceUnit unit,
  int interval,
) {
  if (!lowerBound.isAfter(anchor)) return 0;
  return switch (unit) {
    RecurrenceUnit.day =>
      _calendarDayDifference(anchor, lowerBound) ~/ interval,
    RecurrenceUnit.week =>
      _calendarDayDifference(anchor, lowerBound) ~/ (7 * interval),
    RecurrenceUnit.month =>
      ((lowerBound.year - anchor.year) * 12 +
              lowerBound.month -
              anchor.month) ~/
          interval,
    RecurrenceUnit.year => (lowerBound.year - anchor.year) ~/ interval,
  };
}

DateTime _dateAt(
  DateTime anchor,
  int index,
  RecurrenceUnit unit,
  int interval,
) {
  final offset = index * interval;
  return switch (unit) {
    RecurrenceUnit.day => DateTime(
      anchor.year,
      anchor.month,
      anchor.day + offset,
    ),
    RecurrenceUnit.week => DateTime(
      anchor.year,
      anchor.month,
      anchor.day + offset * 7,
    ),
    RecurrenceUnit.month => _dateInMonth(anchor, anchor.month + offset),
    RecurrenceUnit.year => _dateInYear(anchor, anchor.year + offset),
  };
}

int _calendarDayDifference(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

DateTime _dateInMonth(DateTime anchor, int absoluteMonth) {
  final year = anchor.year + (absoluteMonth - 1) ~/ 12;
  final month = (absoluteMonth - 1) % 12 + 1;
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, anchor.day.clamp(1, lastDay).toInt());
}

DateTime _dateInYear(DateTime anchor, int year) {
  final lastDay = DateTime(year, anchor.month + 1, 0).day;
  return DateTime(year, anchor.month, anchor.day.clamp(1, lastDay).toInt());
}
