import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:second_brain/src/controllers/organization_controller.dart';
import 'package:second_brain/src/data/organization_repository.dart';
import 'package:second_brain/src/data/settings_repository.dart';
import 'package:second_brain/src/domain/organization.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:sembast/sembast_io.dart';

void main() {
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
    expect(await SembastSettingsRepository(database).loadLanguageCode(), 'fa');
    await database.close();
  });
}
