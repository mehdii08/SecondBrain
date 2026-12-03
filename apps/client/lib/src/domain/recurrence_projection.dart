import 'organization.dart';
import 'recurrence.dart';

/// A task occurrence projected from a series record and its durable exception.
class TaskOccurrenceProjection {
  const TaskOccurrenceProjection({
    required this.series,
    required this.occurrenceDate,
    required this.date,
    required this.title,
    required this.status,
    required this.exception,
  });

  final ProjectTask series;

  /// The original generated date; this is the stable occurrence identity.
  final String occurrenceDate;
  final String date;
  final String title;
  final TaskStatus status;
  final RecurrenceOccurrence? exception;

  bool get isRecurring => series.recurrenceRule != null;
}

/// An event occurrence keeps its original duration and local clock times.
class EventOccurrenceProjection {
  const EventOccurrenceProjection({
    required this.series,
    required this.occurrenceDate,
    required this.startDate,
    required this.endDate,
    required this.title,
    required this.exception,
  });

  final CalendarEvent series;
  final String occurrenceDate;
  final String startDate;
  final String endDate;
  final String title;
  final RecurrenceOccurrence? exception;

  bool get isRecurring => series.recurrenceRule != null;
}

List<TaskOccurrenceProjection> projectTaskOccurrences({
  required Iterable<ProjectTask> tasks,
  required Iterable<RecurrenceOccurrence> exceptions,
  required DateTime from,
  required DateTime through,
  bool includeOverdue = false,
}) {
  final exceptionMap = {
    for (final exception in exceptions)
      if (exception.kind == RecurrenceItemKind.task) exception.id: exception,
  };
  final lower = _dateOnly(from);
  final upper = _dateOnly(through);
  final result = <TaskOccurrenceProjection>[];

  for (final task in tasks) {
    if (task.parentTaskId != null || task.dueDate == null) continue;
    final anchor = _dateFromKey(task.dueDate!);
    final rule = task.recurrenceRule;
    if (rule == null) {
      if (_isVisible(anchor, lower, upper, includeOverdue)) {
        result.add(
          TaskOccurrenceProjection(
            series: task,
            occurrenceDate: task.dueDate!,
            date: task.dueDate!,
            title: task.title,
            status: task.status,
            exception: null,
          ),
        );
      }
      continue;
    }

    final generatedKeys = <String>{};
    if (rule.basis == RecurrenceBasis.completionDate) {
      var scheduledDate = anchor;
      var firstOccurrence = true;
      for (var index = 0; index < 1000; index++) {
        if (scheduledDate.isAfter(upper)) break;
        final scheduledKey = _dateKey(scheduledDate);
        generatedKeys.add(scheduledKey);
        final exception = exceptionMap['task__${task.id}__$scheduledKey'];
        final status =
            (exception?.isDeleted == true ? TaskStatus.skipped : null) ??
            exception?.taskStatus ??
            (firstOccurrence ? task.status : TaskStatus.toDo);
        final actualDate = _dateFromKey(
          exception?.dateOverride ?? scheduledKey,
        );
        if (exception?.isDeleted != true &&
            _isVisible(actualDate, lower, upper, includeOverdue)) {
          result.add(
            TaskOccurrenceProjection(
              series: task,
              occurrenceDate: scheduledKey,
              date: _dateKey(actualDate),
              title: exception?.titleOverride ?? task.title,
              status: status,
              exception: exception,
            ),
          );
        }
        if (status != TaskStatus.done && status != TaskStatus.skipped) break;
        final completedAt = exception?.completionDate != null
            ? _dateFromKey(exception!.completionDate!)
            : exception?.completedAt?.toLocal() ??
                  (firstOccurrence ? task.updatedAt.toLocal() : scheduledDate);
        scheduledDate = nextRecurrenceDate(completedAt, rule);
        firstOccurrence = false;
      }
    } else {
      final scheduledDates = recurrenceDates(
        anchor: anchor,
        rule: rule,
        from: includeOverdue
            ? _rollingWindowStart(anchor, lower, rule)
            : (lower.isAfter(anchor) ? lower : anchor),
        through: upper,
        limit: includeOverdue ? 2000 : 1000,
      );
      for (final scheduled in scheduledDates) {
        final scheduledKey = _dateKey(scheduled);
        generatedKeys.add(scheduledKey);
        final exception = exceptionMap['task__${task.id}__$scheduledKey'];
        final actualDate = _dateFromKey(
          exception?.dateOverride ?? scheduledKey,
        );
        if (exception?.isDeleted == true ||
            !_isVisible(actualDate, lower, upper, includeOverdue)) {
          continue;
        }
        result.add(
          TaskOccurrenceProjection(
            series: task,
            occurrenceDate: scheduledKey,
            date: _dateKey(actualDate),
            title: exception?.titleOverride ?? task.title,
            status:
                exception?.taskStatus ??
                (scheduledKey == task.dueDate ? task.status : TaskStatus.toDo),
            exception: exception,
          ),
        );
      }
    }

    final exceptionWindowStart = includeOverdue
        ? _rollingWindowStart(anchor, lower, rule)
        : lower;
    for (final exception in exceptionMap.values.where(
      (value) =>
          value.seriesId == task.id &&
          !value.isDeleted &&
          (value.taskStatus != null ||
              value.dateOverride != null ||
              value.titleOverride != null) &&
          !generatedKeys.contains(value.occurrenceDate),
    )) {
      final actualDate = _dateFromKey(
        exception.dateOverride ?? exception.occurrenceDate,
      );
      if (actualDate.isBefore(exceptionWindowStart) ||
          actualDate.isAfter(upper)) {
        continue;
      }
      result.add(
        TaskOccurrenceProjection(
          series: task,
          occurrenceDate: exception.occurrenceDate,
          date: _dateKey(actualDate),
          title: exception.titleOverride ?? task.title,
          status:
              exception.taskStatus ??
              (exception.occurrenceDate == task.dueDate
                  ? task.status
                  : TaskStatus.toDo),
          exception: exception,
        ),
      );
    }
  }
  return result;
}

List<EventOccurrenceProjection> projectEventOccurrences({
  required Iterable<CalendarEvent> events,
  required Iterable<RecurrenceOccurrence> exceptions,
  required DateTime from,
  required DateTime through,
}) {
  final exceptionMap = {
    for (final exception in exceptions)
      if (exception.kind == RecurrenceItemKind.event) exception.id: exception,
  };
  final lower = _dateOnly(from);
  final upper = _dateOnly(through);
  final result = <EventOccurrenceProjection>[];

  for (final event in events) {
    final anchor = _dateFromKey(event.startDate);
    final originalEnd = _dateFromKey(event.endDate);
    final durationDays = originalEnd.difference(anchor).inDays;
    final rule = event.recurrenceRule;
    final startDates = rule == null
        ? [anchor]
        : recurrenceDates(
            anchor: anchor,
            rule: rule,
            from: lower.subtract(Duration(days: durationDays)),
            through: upper,
            limit: 1000,
          );

    final generatedKeys = <String>{};
    for (final scheduled in startDates) {
      final scheduledKey = _dateKey(scheduled);
      generatedKeys.add(scheduledKey);
      final exception = exceptionMap['event__${event.id}__$scheduledKey'];
      if (exception?.isDeleted == true) continue;
      final start = _dateFromKey(exception?.dateOverride ?? scheduledKey);
      final end = start.add(Duration(days: durationDays));
      if (end.isBefore(lower) || start.isAfter(upper)) continue;
      result.add(
        EventOccurrenceProjection(
          series: event,
          occurrenceDate: scheduledKey,
          startDate: _dateKey(start),
          endDate: _dateKey(end),
          title: exception?.titleOverride ?? event.title,
          exception: exception,
        ),
      );
    }
    if (rule != null) {
      for (final exception in exceptionMap.values.where(
        (value) =>
            value.seriesId == event.id &&
            !value.isDeleted &&
            (value.dateOverride != null || value.titleOverride != null) &&
            !generatedKeys.contains(value.occurrenceDate),
      )) {
        final start = _dateFromKey(
          exception.dateOverride ?? exception.occurrenceDate,
        );
        final end = start.add(Duration(days: durationDays));
        if (end.isBefore(lower) || start.isAfter(upper)) continue;
        result.add(
          EventOccurrenceProjection(
            series: event,
            occurrenceDate: exception.occurrenceDate,
            startDate: _dateKey(start),
            endDate: _dateKey(end),
            title: exception.titleOverride ?? event.title,
            exception: exception,
          ),
        );
      }
    }
  }
  return result;
}

bool _isVisible(
  DateTime value,
  DateTime from,
  DateTime through,
  bool includePast,
) => (includePast || !value.isBefore(from)) && !value.isAfter(through);

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime _rollingWindowStart(
  DateTime anchor,
  DateTime lower,
  RecurrenceRule rule,
) {
  final daysPerStep = switch (rule.pattern) {
    RecurrencePattern.weekdays => 2,
    RecurrencePattern.daily => 1,
    RecurrencePattern.weekly => 7,
    RecurrencePattern.monthly => 31,
    RecurrencePattern.yearly => 366,
    RecurrencePattern.custom => switch (rule.unit) {
      RecurrenceUnit.day => 1,
      RecurrenceUnit.week => 7,
      RecurrenceUnit.month => 31,
      RecurrenceUnit.year => 366,
    },
  };
  final interval = rule.pattern == RecurrencePattern.custom ? rule.interval : 1;
  final span = (daysPerStep * interval * 1000).clamp(0, 2000000);
  final windowStart = lower.subtract(Duration(days: span));
  return windowStart.isAfter(anchor) ? windowStart : anchor;
}

DateTime _dateFromKey(String value) => DateTime.parse(value);

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
