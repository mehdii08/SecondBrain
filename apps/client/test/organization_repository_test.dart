import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:second_brain/src/controllers/organization_controller.dart';
import 'package:second_brain/src/data/organization_repository.dart';
import 'package:second_brain/src/data/settings_repository.dart';
import 'package:second_brain/src/domain/organization.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:sembast/sembast_io.dart';

void main() {
  test('task metadata and Inbox placement preserve identity', () async {
    final database = await databaseFactoryMemory.openDatabase('task_fields');
    addTearDown(database.close);
    final controller = OrganizationController(
      SembastOrganizationRepository(database),
    );
    await controller.initialize();
    await controller.saveProject(
      name: 'Health',
      areaId: null,
      kind: ProjectKind.general,
      stage: ProjectStage.planned,
      dueDate: null,
      iconKey: 'health',
      colorValue: 0xFF22BF69,
      shade: 4,
    );
    final projectId = controller.projects.single.id;
    await controller.createTask(
      projectId: projectId,
      title: 'Drink water',
      description: 'After breakfast',
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
      dueDate: '2026-12-10',
      dueTime: '08:15',
    );
    final taskId = controller.tasks.single.id;
    expect(controller.tasks.single.iconKey, 'health');
    expect(controller.tasks.single.colorValue, 0xFF22BF69);
    expect(controller.tasks.single.shade, 4);
    expect(controller.tasks.single.copyWith(dueDate: null).dueTime, isNull);
    await controller.updateTask(
      controller.tasks.single.copyWith(projectId: null, dueTime: null),
    );
    final moved = controller.tasks.single;
    expect(moved.id, taskId);
    expect(moved.projectId, isNull);
    expect(moved.status, TaskStatus.inProgress);
    expect(moved.priority, TaskPriority.high);
    expect(moved.dueDate, '2026-12-10');
    expect(moved.dueTime, isNull);

    await controller.createTask(title: 'Inbox task');
    final inboxTask = controller.tasks.last;
    expect(inboxTask.projectId, isNull);
    expect(inboxTask.status, TaskStatus.toDo);
    expect(inboxTask.priority, TaskPriority.none);
    expect(inboxTask.colorValue, 0xFF71717A);
    await expectLater(
      controller.createTask(title: 'Invalid time', dueTime: '25:61'),
      throwsArgumentError,
    );
    await expectLater(
      controller.createTask(title: 'Invalid date', dueDate: '2026-02-31'),
      throwsArgumentError,
    );
    expect(controller.tasks.length, 2);
  });

  test('legacy saved tasks load with their completion state', () async {
    final database = await databaseFactoryMemory.openDatabase('legacy_task');
    addTearDown(database.close);
    final now = DateTime.utc(2026, 12, 2).toIso8601String();
    await stringMapStoreFactory.store('tasks').record('old-task').put(
      database,
      {
        'projectId': 'old-project',
        'title': 'Existing task',
        'description': '',
        'isDone': true,
        'createdAt': now,
        'updatedAt': now,
      },
    );
    final tasks = (await SembastOrganizationRepository(database).load()).tasks;
    expect(tasks.single.id, 'old-task');
    expect(tasks.single.status, TaskStatus.done);
    expect(tasks.single.priority, TaskPriority.none);
    expect(tasks.single.dueDate, isNull);
    expect(tasks.single.isDone, isTrue);
  });

  test('project edits and ordering survive area deletion', () async {
    final database = await databaseFactoryMemory.openDatabase(
      'milestone_one_flow',
    );
    addTearDown(database.close);
    final controller = OrganizationController(
      SembastOrganizationRepository(database),
    );
    await controller.initialize();
    await controller.saveArea(
      name: 'Work',
      iconKey: 'work',
      colorValue: 0xFF3B82F6,
      shade: 3,
    );
    await controller.saveArea(
      name: 'Personal',
      iconKey: 'person',
      colorValue: 0xFFA84BE8,
      shade: 3,
    );
    final workId = controller.areas.first.id;
    final personalId = controller.areas.last.id;
    await controller.reorderAreas(controller.areas.reversed.toList());
    expect(controller.areas.map((a) => a.id), [personalId, workId]);

    for (final name in ['Vinsta', 'Tapris']) {
      await controller.saveProject(
        name: name,
        areaId: workId,
        kind: ProjectKind.general,
        stage: ProjectStage.planned,
        dueDate: null,
        iconKey: 'project',
        colorValue: 0xFF3B82F6,
        shade: 3,
      );
    }
    final vinstaId = controller.projects.first.id;
    final taprisId = controller.projects.last.id;
    await controller.reorderProjects(controller.projects.reversed.toList());
    expect(controller.projects.map((p) => p.id), [taprisId, vinstaId]);

    await controller.saveProject(
      existing: controller.projects.last,
      name: 'Vinsta 2',
      areaId: workId,
      kind: ProjectKind.trip,
      stage: ProjectStage.inProgress,
      dueDate: '2026-12-30',
      iconKey: 'star',
      colorValue: 0xFFFFD218,
      shade: 5,
    );
    final edited = controller.projects.last;
    expect(edited.id, vinstaId);
    expect(edited.kind, ProjectKind.trip);
    expect(edited.stage, ProjectStage.inProgress);
    expect(edited.dueDate, '2026-12-30');
    expect(edited.iconKey, 'star');
    expect(edited.colorValue, 0xFFFFD218);
    expect(edited.shade, 5);

    await controller.deleteArea(controller.areas.last);
    expect(controller.areas.single.id, personalId);
    expect(controller.projects.map((p) => p.id), [taprisId, vinstaId]);
    expect(controller.projects.every((p) => p.areaId == null), isTrue);
    final reloaded = await SembastOrganizationRepository(database).load();
    expect(reloaded.projects.last.name, 'Vinsta 2');
    expect(reloaded.projects.last.dueDate, '2026-12-30');
  });

  test(
    'projects keep their identity when moved or their area is deleted',
    () async {
      final database = await databaseFactoryMemory.openDatabase(
        'area_move_test',
      );
      addTearDown(database.close);
      final repository = SembastOrganizationRepository(database);
      final controller = OrganizationController(repository);
      await controller.initialize();

      await controller.saveArea(
        name: 'Work',
        iconKey: 'work',
        colorValue: 0xFF3B82F6,
        shade: 3,
      );
      await controller.saveArea(
        name: 'Personal',
        iconKey: 'person',
        colorValue: 0xFFA84BE8,
        shade: 3,
      );
      final workId = controller.areas.first.id;
      final personalId = controller.areas.last.id;
      await controller.saveProject(
        name: 'Vinsta',
        areaId: workId,
        kind: ProjectKind.general,
        stage: ProjectStage.planned,
        dueDate: '2026-12-30',
        iconKey: 'project',
        colorValue: 0xFF3B82F6,
        shade: 3,
      );
      final original = controller.projects.single;

      await controller.updateProject(original.copyWith(areaId: personalId));
      expect(controller.projects.single.id, original.id);
      expect(controller.projects.single.areaId, personalId);
      await controller.deleteArea(controller.areas.last);
      expect(controller.projects.single.id, original.id);
      expect(controller.projects.single.areaId, isNull);
      expect(controller.projects.single.dueDate, '2026-12-30');

      final reloaded = SembastOrganizationRepository(database);
      final snapshot = await reloaded.load();
      expect(snapshot.areas.map((a) => a.id), [workId]);
      expect(snapshot.projects.single.id, original.id);
      expect(snapshot.projects.single.areaId, isNull);
    },
  );

  test(
    'archive and restore change visibility without replacing the project',
    () async {
      final database = await databaseFactoryMemory.openDatabase('archive_test');
      addTearDown(database.close);
      final controller = OrganizationController(
        SembastOrganizationRepository(database),
      );
      await controller.initialize();
      await controller.saveProject(
        name: 'Wish list',
        areaId: null,
        kind: ProjectKind.general,
        stage: ProjectStage.idea,
        dueDate: null,
        iconKey: 'project',
        colorValue: 0xFF3B82F6,
        shade: 3,
      );
      final id = controller.projects.single.id;
      await controller.setArchived(controller.projects.single, true);
      expect(controller.projects.single.isArchived, isTrue);
      await controller.setArchived(controller.projects.single, false);
      expect(controller.projects.single.isArchived, isFalse);
      expect(controller.projects.single.id, id);
    },
  );

  test('areas, projects, tasks, and language survive closing and reopening the file', () async {
    final directory = await Directory.systemTemp.createTemp(
      'second_brain_test_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}/client.db';
    var database = await databaseFactoryIo.openDatabase(path, version: 1);
    final controller = OrganizationController(
      SembastOrganizationRepository(database),
    );
    await controller.initialize();
    await controller.saveArea(
      name: 'Personal',
      iconKey: 'person',
      colorValue: 0xFFA84BE8,
      shade: 2,
    );
    await controller.saveProject(
      name: 'Health',
      areaId: controller.areas.single.id,
      kind: ProjectKind.general,
      stage: ProjectStage.inProgress,
      dueDate: '2026-12-10',
      iconKey: 'health',
      colorValue: 0xFF22BF69,
      shade: 4,
    );
    await controller.createTask(
      projectId: controller.projects.single.id,
      title: 'Drink water',
      description: 'After breakfast',
      priority: TaskPriority.medium,
      dueDate: '2026-12-10',
      dueTime: '08:15',
    );
    await controller.setTaskDone(controller.tasks.single, true);
    await SembastSettingsRepository(database).saveLanguageCode('fa');
    final areaId = controller.areas.single.id;
    final projectId = controller.projects.single.id;
    final taskId = controller.tasks.single.id;
    await database.close();

    database = await databaseFactoryIo.openDatabase(path, version: 1);
    final snapshot = await SembastOrganizationRepository(database).load();
    expect(snapshot.areas.single.id, areaId);
    expect(snapshot.projects.single.id, projectId);
    expect(snapshot.projects.single.areaId, areaId);
    expect(snapshot.projects.single.dueDate, '2026-12-10');
    expect(snapshot.tasks.single.id, taskId);
    expect(snapshot.tasks.single.projectId, projectId);
    expect(snapshot.tasks.single.description, 'After breakfast');
    expect(snapshot.tasks.single.isDone, isTrue);
    expect(snapshot.tasks.single.priority, TaskPriority.medium);
    expect(snapshot.tasks.single.dueDate, '2026-12-10');
    expect(snapshot.tasks.single.dueTime, '08:15');
    expect(await SembastSettingsRepository(database).loadLanguageCode(), 'fa');
    await database.close();
  });
}
