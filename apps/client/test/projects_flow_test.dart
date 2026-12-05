import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:second_brain/main.dart';
import 'package:second_brain/src/controllers/organization_controller.dart';
import 'package:second_brain/src/controllers/settings_controller.dart';
import 'package:second_brain/src/data/organization_repository.dart';
import 'package:second_brain/src/data/settings_repository.dart';
import 'package:second_brain/src/domain/organization.dart';

class _MemoryOrganizationRepository implements OrganizationRepository {
  final areas = <Area>[];
  final projects = <Project>[];
  final folders = <ProjectFolder>[];
  final tags = <ProjectTag>[];
  final relationships = <ItemRelationship>[];
  final notes = <Note>[];
  final noteDrafts = <NoteDraft>[];
  final attachments = <StoredAttachment>[];
  final links = <SavedLink>[];
  final tasks = <ProjectTask>[];
  final events = <CalendarEvent>[];
  final occurrences = <RecurrenceOccurrence>[];

  @override
  Future<OrganizationSnapshot> load() async => OrganizationSnapshot(
    areas: List.of(areas),
    projects: List.of(projects),
    folders: List.of(folders),
    tags: List.of(tags),
    relationships: List.of(relationships),
    notes: List.of(notes),
    noteDrafts: List.of(noteDrafts),
    attachments: List.of(attachments),
    links: List.of(links),
    tasks: List.of(tasks),
    events: List.of(events),
    occurrences: List.of(occurrences),
  );

  @override
  Future<void> saveArea(Area area) async {
    areas.removeWhere((value) => value.id == area.id);
    areas.add(area);
  }

  @override
  Future<void> deleteArea(String areaId) async {
    for (var index = 0; index < projects.length; index++) {
      if (projects[index].areaId == areaId) {
        projects[index] = projects[index].copyWith(areaId: null);
      }
    }
    areas.removeWhere((value) => value.id == areaId);
  }

  @override
  Future<void> saveProject(Project project) async {
    projects.removeWhere((value) => value.id == project.id);
    projects.add(project);
  }

  @override
  Future<List<String>> deleteArchivedProject(String projectId) async {
    final project = projects
        .where((value) => value.id == projectId)
        .firstOrNull;
    if (project == null) return const [];
    if (!project.isArchived) {
      throw StateError('Only archived projects can be deleted permanently.');
    }
    final taskIds = tasks
        .where((value) => value.projectId == projectId)
        .map((value) => value.id)
        .toSet();
    final noteIds = notes
        .where((value) => value.projectId == projectId)
        .map((value) => value.id)
        .toSet();
    final fileIds = attachments
        .where((value) => value.projectId == projectId)
        .map((value) => value.id)
        .toSet();
    final linkIds = links
        .where((value) => value.projectId == projectId)
        .map((value) => value.id)
        .toSet();
    final eventIds = events
        .where((value) => value.projectId == projectId)
        .map((value) => value.id)
        .toSet();
    final removedReferences = <ContentReference>{
      for (final id in taskIds)
        ContentReference(type: ContentReferenceType.task, id: id),
      for (final id in noteIds)
        ContentReference(type: ContentReferenceType.note, id: id),
      for (final id in fileIds)
        ContentReference(type: ContentReferenceType.file, id: id),
      for (final id in linkIds)
        ContentReference(type: ContentReferenceType.link, id: id),
      for (final id in eventIds)
        ContentReference(type: ContentReferenceType.event, id: id),
    };
    relationships.removeWhere(
      (value) =>
          removedReferences.contains(value.first) ||
          removedReferences.contains(value.second),
    );
    tasks.removeWhere((value) => value.projectId == projectId);
    notes.removeWhere((value) => value.projectId == projectId);
    noteDrafts.removeWhere((value) => value.projectId == projectId);
    attachments.removeWhere((value) => value.projectId == projectId);
    links.removeWhere((value) => value.projectId == projectId);
    events.removeWhere((value) => value.projectId == projectId);
    folders.removeWhere((value) => value.projectId == projectId);
    tags.removeWhere((value) => value.projectId == projectId);
    occurrences.removeWhere(
      (value) =>
          taskIds.contains(value.seriesId) || eventIds.contains(value.seriesId),
    );
    projects.removeWhere((value) => value.id == projectId);
    return fileIds.toList(growable: false);
  }

  @override
  Future<void> saveFolder(ProjectFolder folder) async {
    folders.removeWhere((value) => value.id == folder.id);
    folders.add(folder);
  }

  @override
  Future<void> saveTag(ProjectTag tag) async {
    tags.removeWhere((value) => value.id == tag.id);
    tags.add(tag);
  }

  @override
  Future<void> deleteTag(String tagId) async {
    tags.removeWhere((value) => value.id == tagId);
    for (var index = 0; index < tasks.length; index++) {
      tasks[index] = tasks[index].copyWith(
        tagIds: tasks[index].tagIds.where((id) => id != tagId).toList(),
      );
    }
    for (var index = 0; index < notes.length; index++) {
      notes[index] = notes[index].copyWith(
        tagIds: notes[index].tagIds.where((id) => id != tagId).toList(),
      );
    }
    for (var index = 0; index < noteDrafts.length; index++) {
      noteDrafts[index] = noteDrafts[index].copyWith(
        tagIds: noteDrafts[index].tagIds.where((id) => id != tagId).toList(),
      );
    }
    for (var index = 0; index < attachments.length; index++) {
      attachments[index] = attachments[index].copyWith(
        tagIds: attachments[index].tagIds.where((id) => id != tagId).toList(),
      );
    }
    for (var index = 0; index < links.length; index++) {
      links[index] = links[index].copyWith(
        tagIds: links[index].tagIds.where((id) => id != tagId).toList(),
      );
    }
    for (var index = 0; index < events.length; index++) {
      events[index] = events[index].copyWith(
        tagIds: events[index].tagIds.where((id) => id != tagId).toList(),
      );
    }
  }

  @override
  Future<void> mergeTags(String sourceTagId, String destinationTagId) async {
    List<String> merged(List<String> ids) => {
      for (final id in ids)
        if (id == sourceTagId) destinationTagId else id,
    }.toList();
    tags.removeWhere((value) => value.id == sourceTagId);
    for (var index = 0; index < tasks.length; index++) {
      tasks[index] = tasks[index].copyWith(tagIds: merged(tasks[index].tagIds));
    }
    for (var index = 0; index < notes.length; index++) {
      notes[index] = notes[index].copyWith(tagIds: merged(notes[index].tagIds));
    }
    for (var index = 0; index < noteDrafts.length; index++) {
      noteDrafts[index] = noteDrafts[index].copyWith(
        tagIds: merged(noteDrafts[index].tagIds),
      );
    }
    for (var index = 0; index < attachments.length; index++) {
      attachments[index] = attachments[index].copyWith(
        tagIds: merged(attachments[index].tagIds),
      );
    }
    for (var index = 0; index < links.length; index++) {
      links[index] = links[index].copyWith(tagIds: merged(links[index].tagIds));
    }
    for (var index = 0; index < events.length; index++) {
      events[index] = events[index].copyWith(
        tagIds: merged(events[index].tagIds),
      );
    }
  }

  @override
  Future<void> saveRelationship(ItemRelationship relationship) async {
    final normalized = ItemRelationship.between(
      relationship.first,
      relationship.second,
      createdAt: relationship.createdAt,
    );
    if (!relationships.any((item) => item.id == normalized.id)) {
      relationships.add(normalized);
    }
  }

  @override
  Future<void> deleteRelationship(String relationshipId) async {
    relationships.removeWhere((item) => item.id == relationshipId);
  }

  List<ItemRelationship> _removeRelationshipsFor(
    Set<ContentReference> references,
  ) {
    final removed = relationships
        .where(
          (item) =>
              references.contains(item.first) ||
              references.contains(item.second),
        )
        .toList();
    relationships.removeWhere(removed.contains);
    return removed;
  }

  @override
  Future<void> deleteFolder(
    String folderId, {
    required String? destinationFolderId,
  }) async {
    for (var index = 0; index < folders.length; index++) {
      if (folders[index].parentFolderId == folderId) {
        folders[index] = folders[index].copyWith(
          parentFolderId: destinationFolderId,
        );
      }
    }
    for (var index = 0; index < tasks.length; index++) {
      if (tasks[index].folderId == folderId) {
        tasks[index] = tasks[index].copyWith(folderId: destinationFolderId);
      }
    }
    folders.removeWhere((value) => value.id == folderId);
  }

  @override
  Future<void> saveNote(Note note, {ContentReference? linkTo}) async {
    notes.removeWhere((value) => value.id == note.id);
    notes.add(note);
    noteDrafts.removeWhere((value) => value.id == note.id);
    await _linkIfRequested(ContentReferenceType.note, note.id, linkTo);
  }

  @override
  Future<void> saveNoteDraft(NoteDraft draft) async {
    noteDrafts.removeWhere((value) => value.id == draft.id);
    noteDrafts.add(draft);
  }

  @override
  Future<void> saveAttachment(
    StoredAttachment attachment, {
    ContentReference? linkTo,
  }) async {
    attachments.removeWhere((value) => value.id == attachment.id);
    attachments.add(attachment);
    await _linkIfRequested(ContentReferenceType.file, attachment.id, linkTo);
  }

  @override
  Future<void> saveLink(SavedLink link, {ContentReference? linkTo}) async {
    links.removeWhere((value) => value.id == link.id);
    links.add(link);
    await _linkIfRequested(ContentReferenceType.link, link.id, linkTo);
  }

  Future<void> _linkIfRequested(
    ContentReferenceType type,
    String id,
    ContentReference? linkTo,
  ) async {
    if (linkTo == null) return;
    await saveRelationship(
      ItemRelationship.between(
        linkTo,
        ContentReference(type: type, id: id),
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  @override
  Future<List<ItemRelationship>> deleteLink(String linkId) async {
    links.removeWhere((value) => value.id == linkId);
    return _removeRelationshipsFor({
      ContentReference(type: ContentReferenceType.link, id: linkId),
    });
  }

  @override
  Future<AttachmentReferences> deleteAttachment(String attachmentId) async {
    final oldNotes = notes
        .where((note) => note.attachmentIds.contains(attachmentId))
        .toList();
    final deletedNoteIds = <String>[];
    final oldDrafts = noteDrafts
        .where((draft) => draft.attachmentIds.contains(attachmentId))
        .toList();
    for (final note in oldNotes) {
      notes.removeWhere((value) => value.id == note.id);
      final ids = note.attachmentIds.where((id) => id != attachmentId).toList();
      if (note.title.isNotEmpty || ids.isNotEmpty) {
        notes.add(note.copyWith(richContent: null, attachmentIds: ids));
      } else {
        deletedNoteIds.add(note.id);
      }
    }
    for (final draft in oldDrafts) {
      noteDrafts.removeWhere((value) => value.id == draft.id);
      final ids = draft.attachmentIds
          .where((id) => id != attachmentId)
          .toList();
      if (draft.content.trim().isNotEmpty || ids.isNotEmpty) {
        noteDrafts.add(draft.copyWith(richContent: null, attachmentIds: ids));
      }
    }
    attachments.removeWhere((value) => value.id == attachmentId);
    return AttachmentReferences(
      notes: oldNotes,
      drafts: oldDrafts,
      relationships: _removeRelationshipsFor({
        ContentReference(type: ContentReferenceType.file, id: attachmentId),
        for (final noteId in deletedNoteIds)
          ContentReference(type: ContentReferenceType.note, id: noteId),
      }),
    );
  }

  @override
  Future<void> restoreAttachment(
    StoredAttachment attachment,
    AttachmentReferences references,
  ) async {
    await saveAttachment(attachment);
    notes.addAll(references.notes);
    noteDrafts.addAll(references.drafts);
    relationships.addAll(references.relationships);
  }

  @override
  Future<void> deleteNoteDraft(String noteId) async {
    noteDrafts.removeWhere((value) => value.id == noteId);
  }

  @override
  Future<List<ItemRelationship>> deleteNote(String noteId) async {
    notes.removeWhere((value) => value.id == noteId);
    await deleteNoteDraft(noteId);
    return _removeRelationshipsFor({
      ContentReference(type: ContentReferenceType.note, id: noteId),
    });
  }

  @override
  Future<void> saveTask(ProjectTask task) async {
    final previous = tasks.where((item) => item.id == task.id).firstOrNull;
    if (previous != null &&
        task.parentTaskId == null &&
        previous.projectId == task.projectId &&
        previous.folderId != task.folderId) {
      for (var index = 0; index < tasks.length; index++) {
        final item = tasks[index];
        if (item.parentTaskId == task.id && item.projectId == task.projectId) {
          tasks[index] = item.copyWith(folderId: task.folderId);
        }
      }
    }
    tasks.removeWhere((value) => value.id == task.id);
    tasks.add(task);
  }

  @override
  Future<List<ItemRelationship>> deleteTask(String taskId) async {
    for (var index = 0; index < tasks.length; index++) {
      if (tasks[index].parentTaskId == taskId) {
        tasks[index] = tasks[index].copyWith(parentTaskId: null);
      }
    }
    tasks.removeWhere((value) => value.id == taskId);
    occurrences.removeWhere(
      (value) =>
          value.kind == RecurrenceItemKind.task && value.seriesId == taskId,
    );
    return _removeRelationshipsFor({
      ContentReference(type: ContentReferenceType.task, id: taskId),
    });
  }

  @override
  Future<void> saveEvent(
    CalendarEvent event, {
    ContentReference? linkTo,
  }) async {
    events.removeWhere((value) => value.id == event.id);
    events.add(event);
    await _linkIfRequested(ContentReferenceType.event, event.id, linkTo);
  }

  @override
  Future<List<ItemRelationship>> deleteEvent(String eventId) async {
    events.removeWhere((value) => value.id == eventId);
    occurrences.removeWhere(
      (value) =>
          value.kind == RecurrenceItemKind.event && value.seriesId == eventId,
    );
    return _removeRelationshipsFor({
      ContentReference(type: ContentReferenceType.event, id: eventId),
    });
  }

  @override
  Future<void> saveOccurrence(RecurrenceOccurrence occurrence) async {
    occurrences.removeWhere((value) => value.id == occurrence.id);
    occurrences.add(occurrence);
  }

  @override
  Future<void> deleteOccurrence(RecurrenceOccurrence occurrence) async {
    occurrences.removeWhere((value) => value.id == occurrence.id);
  }
}

class _MemorySettingsRepository implements SettingsRepository {
  String? _languageCode = 'en';

  @override
  Future<String?> loadLanguageCode() async => _languageCode;

  @override
  Future<void> saveLanguageCode(String? languageCode) async {
    _languageCode = languageCode;
  }
}

void main() {
  testWidgets('project reorder menu changes order within its area', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final organization = OrganizationController(
      _MemoryOrganizationRepository(),
    );
    final settings = SettingsController(_MemorySettingsRepository());
    await organization.initialize();
    await settings.initialize();
    await organization.saveArea(
      name: 'Work',
      iconKey: 'work',
      colorValue: 0xFF3B82F6,
      shade: 3,
    );
    for (final name in ['One', 'Two']) {
      await organization.saveProject(
        name: name,
        areaId: organization.areas.single.id,
        kind: ProjectKind.general,
        stage: ProjectStage.planned,
        dueDate: null,
        iconKey: 'project',
        colorValue: 0xFF3B82F6,
        shade: 3,
      );
    }
    await tester.pumpWidget(
      SecondBrainApp(organization: organization, settings: settings),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PopupMenuButton<String>).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move down').last);
    await tester.pumpAndSettle();
    expect(organization.projects.map((p) => p.name), ['Two', 'One']);
  });

  testWidgets('area and project editors remain reachable after creation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final organization = OrganizationController(
      _MemoryOrganizationRepository(),
    );
    final settings = SettingsController(_MemorySettingsRepository());
    await organization.initialize();
    await settings.initialize();
    await organization.saveArea(
      name: 'Work',
      iconKey: 'work',
      colorValue: 0xFF3B82F6,
      shade: 3,
    );
    await organization.saveProject(
      name: 'Vinsta',
      areaId: organization.areas.single.id,
      kind: ProjectKind.general,
      stage: ProjectStage.planned,
      dueDate: null,
      iconKey: 'project',
      colorValue: 0xFF3B82F6,
      shade: 3,
    );
    final areaId = organization.areas.single.id;
    final projectId = organization.projects.single.id;
    await tester.pumpWidget(
      SecondBrainApp(organization: organization, settings: settings),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Office');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.check).first);
    await tester.pumpAndSettle();
    expect(organization.areas.single.id, areaId);
    expect(organization.areas.single.name, 'Office');

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Vinsta 2');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trip').last);
    await tester.tap(find.text('No area').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.check).first);
    await tester.pumpAndSettle();
    expect(organization.projects.single.id, projectId);
    expect(organization.projects.single.name, 'Vinsta 2');
    expect(organization.projects.single.kind, ProjectKind.trip);
    expect(organization.projects.single.areaId, isNull);
    expect(find.text('Vinsta 2'), findsOneWidget);
  });

  testWidgets('empty area action creates a project in that area', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final organization = OrganizationController(
      _MemoryOrganizationRepository(),
    );
    final settings = SettingsController(_MemorySettingsRepository());
    await organization.initialize();
    await settings.initialize();
    await organization.saveArea(
      name: 'A1',
      iconKey: 'work',
      colorValue: 0xFF3B82F6,
      shade: 3,
    );
    await tester.pumpWidget(
      SecondBrainApp(organization: organization, settings: settings),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unsorted projects'), findsNothing);
    expect(find.text('New project in A1 area'), findsOneWidget);
    await tester.tap(find.text('A1'));
    await tester.pumpAndSettle();
    expect(find.text('New project in A1 area'), findsNothing);
    await tester.tap(find.text('A1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New project in A1 area'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('General').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'p1');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.check).first);
    await tester.pumpAndSettle();

    expect(organization.projects.single.areaId, organization.areas.single.id);
    expect(find.text('New project in A1 area'), findsNothing);
    await tester.tap(find.text('p1'));
    await tester.pumpAndSettle();
    expect(find.text('No tasks in this project'), findsOneWidget);
    expect(find.text('New Task'), findsOneWidget);
    await tester.tap(find.text('New Task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'First task');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(organization.tasks.single.title, 'First task');
    expect(
      organization.tasks.single.projectId,
      organization.projects.single.id,
    );
    expect(find.text('No tasks in this project'), findsNothing);
    expect(find.text('First task'), findsOneWidget);
  });

  testWidgets('a project can be created from the Projects screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final organization = OrganizationController(
      _MemoryOrganizationRepository(),
    );
    final settings = SettingsController(_MemorySettingsRepository());
    await organization.initialize();
    await settings.initialize();
    await organization.saveArea(
      name: 'Personal',
      iconKey: 'person',
      colorValue: 0xFFA84BE8,
      shade: 3,
    );

    await tester.pumpWidget(
      SecondBrainApp(organization: organization, settings: settings),
    );
    await tester.pumpAndSettle();
    expect(find.text('Projects by Area'), findsOneWidget);

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Project').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('General').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Wish list');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.check).first);
    await tester.pumpAndSettle();

    expect(organization.projects.single.name, 'Wish list');
    expect(organization.projects.single.areaId, isNull);
    expect(find.text('Wish list'), findsOneWidget);
  });

  testWidgets('an area is created and Persian switches the layout to RTL', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final organization = OrganizationController(
      _MemoryOrganizationRepository(),
    );
    final settings = SettingsController(_MemorySettingsRepository());
    await organization.initialize();
    await settings.initialize();
    await tester.pumpWidget(
      SecondBrainApp(organization: organization, settings: settings),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Second Brain'), findsOneWidget);
    expect(find.text('Areas'), findsOneWidget);
    expect(find.text('Projects'), findsWidgets);
    expect(find.text('Start by creating your first area.'), findsOneWidget);
    expect(find.text('Projects by Area'), findsNothing);
    expect(find.byType(PopupMenuButton<String>), findsNothing);
    expect(find.byTooltip('Settings'), findsOneWidget);
    await tester.tap(find.text('Create your first area'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Personal');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.check).first);
    await tester.pumpAndSettle();
    expect(organization.areas.single.name, 'Personal');
    expect(find.text('Welcome to Second Brain'), findsNothing);
    expect(find.text('Projects by Area'), findsOneWidget);
    expect(find.text('Personal'), findsOneWidget);

    await organization.saveProject(
      name: 'Health',
      areaId: organization.areas.single.id,
      kind: ProjectKind.general,
      stage: ProjectStage.planned,
      dueDate: null,
      iconKey: 'health',
      colorValue: 0xFF22BF69,
      shade: 3,
    );
    await tester.pumpAndSettle();
    expect(find.text('Health'), findsOneWidget);
    await tester.tap(find.text('Personal'));
    await tester.pumpAndSettle();
    expect(find.text('Health'), findsNothing);
    await tester.tap(find.text('Personal'));
    await tester.pumpAndSettle();
    expect(find.text('Health'), findsOneWidget);

    await settings.setLanguageCode('fa');
    await tester.pumpAndSettle();
    final title = find.text('پروژه‌ها بر اساس حوزه');
    expect(title, findsOneWidget);
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
  });

  testWidgets('moving and archiving a project keep its ID', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final organization = OrganizationController(
      _MemoryOrganizationRepository(),
    );
    final settings = SettingsController(_MemorySettingsRepository());
    await organization.initialize();
    await settings.initialize();
    await organization.saveArea(
      name: 'Work',
      iconKey: 'work',
      colorValue: 0xFF3B82F6,
      shade: 3,
    );
    await organization.saveArea(
      name: 'Personal',
      iconKey: 'person',
      colorValue: 0xFFA84BE8,
      shade: 3,
    );
    await organization.saveProject(
      name: 'Vinsta',
      areaId: organization.areas.first.id,
      kind: ProjectKind.general,
      stage: ProjectStage.planned,
      dueDate: null,
      iconKey: 'project',
      colorValue: 0xFF3B82F6,
      shade: 3,
    );
    final originalId = organization.projects.single.id;
    await tester.pumpWidget(
      SecondBrainApp(organization: organization, settings: settings),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move down').last);
    await tester.pumpAndSettle();
    expect(organization.areas.map((a) => a.name), ['Personal', 'Work']);

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move to area').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Personal').last);
    await tester.pumpAndSettle();
    expect(organization.projects.single.id, originalId);
    expect(organization.projects.single.areaId, organization.areas.first.id);

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive').last);
    await tester.pumpAndSettle();
    expect(organization.projects.single.isArchived, isTrue);
    expect(find.text('Vinsta'), findsNothing);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Restore'), 150);
    await tester.tap(find.text('Restore').last);
    await tester.pumpAndSettle();
    expect(organization.projects.single.id, originalId);
    expect(organization.projects.single.isArchived, isFalse);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Vinsta'), findsOneWidget);

    await tester.longPress(find.text('Personal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete area').last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Projects in this area will become independent.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(organization.areas.map((a) => a.name), ['Work']);
    expect(organization.projects.single.id, originalId);
    expect(organization.projects.single.areaId, isNull);
    expect(find.text('Vinsta'), findsOneWidget);
  });
}
