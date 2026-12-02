import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/organization_repository.dart';
import '../domain/organization.dart';

class OrganizationController extends ChangeNotifier {
  OrganizationController(this.repository);

  final OrganizationRepository repository;
  final _uuid = const Uuid();

  List<Area> areas = const [];
  List<Project> projects = const [];
  List<ProjectTask> tasks = const [];
  bool loading = true;
  String? error;

  Future<void> initialize() async {
    try {
      await refresh();
    } catch (exception) {
      error = exception.toString();
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    final snapshot = await repository.load();
    areas = snapshot.areas;
    projects = snapshot.projects;
    tasks = snapshot.tasks;
    error = null;
    loading = false;
    notifyListeners();
  }

  Future<void> saveArea({
    Area? existing,
    required String name,
    required String iconKey,
    required int colorValue,
    required int shade,
  }) async {
    final now = DateTime.now().toUtc();
    final area = existing == null
        ? Area(
            id: _uuid.v4(),
            name: name.trim(),
            iconKey: iconKey,
            colorValue: colorValue,
            shade: shade,
            order: areas.length,
            createdAt: now,
            updatedAt: now,
          )
        : existing.copyWith(
            name: name.trim(),
            iconKey: iconKey,
            colorValue: colorValue,
            shade: shade,
            updatedAt: now,
          );
    await repository.saveArea(area);
    await refresh();
  }

  Future<void> deleteArea(Area area) async {
    await repository.deleteArea(area.id);
    await refresh();
  }

  Future<void> saveProject({
    Project? existing,
    required String name,
    required String? areaId,
    required ProjectKind kind,
    required ProjectStage stage,
    required String? dueDate,
    required String iconKey,
    required int colorValue,
    required int shade,
  }) async {
    final now = DateTime.now().toUtc();
    final project = existing == null
        ? Project(
            id: _uuid.v4(),
            name: name.trim(),
            areaId: areaId,
            kind: kind,
            stage: stage,
            dueDate: dueDate,
            iconKey: iconKey,
            colorValue: colorValue,
            shade: shade,
            order: projects.length,
            createdAt: now,
            updatedAt: now,
            archivedAt: null,
          )
        : existing.copyWith(
            name: name.trim(),
            areaId: areaId,
            kind: kind,
            stage: stage,
            dueDate: dueDate,
            iconKey: iconKey,
            colorValue: colorValue,
            shade: shade,
            updatedAt: now,
          );
    await repository.saveProject(project);
    await refresh();
  }

  Future<void> updateProject(Project project) async {
    await repository.saveProject(
      project.copyWith(updatedAt: DateTime.now().toUtc()),
    );
    await refresh();
  }

  Future<void> setArchived(Project project, bool archived) async {
    await updateProject(
      project.copyWith(archivedAt: archived ? DateTime.now().toUtc() : null),
    );
  }

  Future<void> reorderAreas(List<Area> reordered) async {
    for (var index = 0; index < reordered.length; index++) {
      await repository.saveArea(
        reordered[index].copyWith(
          order: index,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
    }
    await refresh();
  }

  Future<void> reorderProjects(List<Project> reordered) async {
    for (var index = 0; index < reordered.length; index++) {
      await repository.saveProject(
        reordered[index].copyWith(
          order: index,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
    }
    await refresh();
  }

  Future<void> createTask({
    required String projectId,
    required String title,
    String description = '',
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) throw ArgumentError('Task title is required.');
    final now = DateTime.now().toUtc();
    await repository.saveTask(
      ProjectTask(
        id: _uuid.v4(),
        projectId: projectId,
        title: trimmedTitle,
        description: description.trim(),
        isDone: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await refresh();
  }

  Future<void> setTaskDone(ProjectTask task, bool done) async {
    await repository.saveTask(
      task.copyWith(isDone: done, updatedAt: DateTime.now().toUtc()),
    );
    await refresh();
  }
}
