import 'package:sembast/sembast.dart';

import '../domain/organization.dart';
import '../domain/recurrence.dart';

abstract class OrganizationRepository {
  Future<OrganizationSnapshot> load();
  Future<void> saveArea(Area area);
  Future<void> deleteArea(String areaId);
  Future<void> saveProject(Project project);
  Future<void> saveTask(ProjectTask task);
  Future<void> saveEvent(CalendarEvent event);
}

class SembastOrganizationRepository implements OrganizationRepository {
  SembastOrganizationRepository(this.database);

  final Database database;
  final _areas = stringMapStoreFactory.store('areas');
  final _projects = stringMapStoreFactory.store('projects');
  final _tasks = stringMapStoreFactory.store('tasks');
  final _events = stringMapStoreFactory.store('events');

  @override
  Future<OrganizationSnapshot> load() async {
    final areaRecords = await _areas.find(database);
    final projectRecords = await _projects.find(database);
    final taskRecords = await _tasks.find(database);
    final eventRecords = await _events.find(database);
    final areas =
        areaRecords
            .map((record) => Area.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final projects =
        projectRecords
            .map((record) => Project.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final tasks =
        taskRecords
            .map((record) => ProjectTask.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final events =
        eventRecords
            .map((record) => CalendarEvent.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) => a.startDate.compareTo(b.startDate));
    return OrganizationSnapshot(
      areas: areas,
      projects: projects,
      tasks: tasks,
      events: events,
    );
  }

  @override
  Future<void> saveArea(Area area) async {
    await _areas.record(area.id).put(database, area.toMap());
  }

  @override
  Future<void> deleteArea(String areaId) async {
    await database.transaction((txn) async {
      final projects = await _projects.find(
        txn,
        finder: Finder(filter: Filter.equals('areaId', areaId)),
      );
      final now = DateTime.now().toUtc().toIso8601String();
      for (final project in projects) {
        await _projects.record(project.key).update(txn, {
          'areaId': null,
          'updatedAt': now,
        });
      }
      await _areas.record(areaId).delete(txn);
    });
  }

  @override
  Future<void> saveProject(Project project) async {
    if (project.areaId != null &&
        await _areas.record(project.areaId!).get(database) == null) {
      throw StateError('The selected area no longer exists.');
    }
    await _projects.record(project.id).put(database, project.toMap());
  }

  @override
  Future<void> saveTask(ProjectTask task) async {
    if (task.title.trim().isEmpty) {
      throw ArgumentError('Task title is required.');
    }
    if (task.recurrenceRule != null && !task.recurrenceRule!.isValid) {
      throw ArgumentError('Repeat interval must be positive.');
    }
    if (task.recurrenceRule != null && task.dueDate == null) {
      throw ArgumentError('A repeating task needs a starting date.');
    }
    if (task.parentTaskId != null && task.recurrenceRule != null) {
      throw ArgumentError('Subtasks cannot repeat independently.');
    }
    if (task.projectId != null &&
        await _projects.record(task.projectId!).get(database) == null) {
      throw StateError('The selected project no longer exists.');
    }
    if (task.parentTaskId != null) {
      final parent = await _tasks.record(task.parentTaskId!).get(database);
      if (parent == null || parent['parentTaskId'] != null) {
        throw ArgumentError('Subtasks can only be one level deep.');
      }
      if (parent['projectId'] != task.projectId) {
        throw ArgumentError('A subtask must stay with its parent.');
      }
    }
    final date = task.dueDate;
    if (date != null) {
      if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)) {
        throw ArgumentError('Invalid task due date.');
      }
      final parsed = DateTime.tryParse(date);
      if (parsed == null ||
          '${parsed.year.toString().padLeft(4, '0')}-'
                  '${parsed.month.toString().padLeft(2, '0')}-'
                  '${parsed.day.toString().padLeft(2, '0')}' !=
              date) {
        throw ArgumentError('Invalid task due date.');
      }
    }
    if (task.dueTime != null &&
        (date == null ||
            !RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(task.dueTime!))) {
      throw ArgumentError('A task time requires a valid due date.');
    }
    if (task.shade < 0 || task.shade > 5) {
      throw ArgumentError('Invalid task shade.');
    }
    await _tasks.record(task.id).put(database, task.toMap());
  }

  @override
  Future<void> saveEvent(CalendarEvent event) async {
    if (event.title.trim().isEmpty) {
      throw ArgumentError('Event title is required.');
    }
    if (event.recurrenceRule != null &&
        (!event.recurrenceRule!.isValid ||
            event.recurrenceRule!.basis != RecurrenceBasis.dueDate)) {
      throw ArgumentError('Events repeat by their scheduled dates.');
    }
    if (event.projectId != null &&
        await _projects.record(event.projectId!).get(database) == null) {
      throw StateError('The selected project no longer exists.');
    }
    bool validDate(String value) {
      if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return false;
      final parsed = DateTime.tryParse(value);
      return parsed != null &&
          '${parsed.year.toString().padLeft(4, '0')}-'
                  '${parsed.month.toString().padLeft(2, '0')}-'
                  '${parsed.day.toString().padLeft(2, '0')}' ==
              value;
    }

    bool validTime(String? value) =>
        value != null && RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(value);

    if (!validDate(event.startDate) || !validDate(event.endDate)) {
      throw ArgumentError('Invalid event date.');
    }
    if (event.allDay) {
      if (event.endDate.compareTo(event.startDate) < 0) {
        throw ArgumentError(
          'Event end date must not be before its start date.',
        );
      }
    } else {
      if (!validTime(event.startTime) || !validTime(event.endTime)) {
        throw ArgumentError('Timed events need valid start and end times.');
      }
      final start = DateTime.parse('${event.startDate}T${event.startTime}:00');
      final end = DateTime.parse('${event.endDate}T${event.endTime}:00');
      if (!end.isAfter(start)) {
        throw ArgumentError('Event end must be after its start.');
      }
    }
    if (event.shade < 0 || event.shade > 5) {
      throw ArgumentError('Invalid event shade.');
    }
    await _events.record(event.id).put(database, event.toMap());
  }
}
