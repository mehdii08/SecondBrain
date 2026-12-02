import 'package:sembast/sembast.dart';

import '../domain/organization.dart';

abstract class OrganizationRepository {
  Future<OrganizationSnapshot> load();
  Future<void> saveArea(Area area);
  Future<void> deleteArea(String areaId);
  Future<void> saveProject(Project project);
  Future<void> saveTask(ProjectTask task);
}

class SembastOrganizationRepository implements OrganizationRepository {
  SembastOrganizationRepository(this.database);

  final Database database;
  final _areas = stringMapStoreFactory.store('areas');
  final _projects = stringMapStoreFactory.store('projects');
  final _tasks = stringMapStoreFactory.store('tasks');

  @override
  Future<OrganizationSnapshot> load() async {
    final areaRecords = await _areas.find(database);
    final projectRecords = await _projects.find(database);
    final taskRecords = await _tasks.find(database);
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
    return OrganizationSnapshot(areas: areas, projects: projects, tasks: tasks);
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
    if (await _projects.record(task.projectId).get(database) == null) {
      throw StateError('The selected project no longer exists.');
    }
    await _tasks.record(task.id).put(database, task.toMap());
  }
}
