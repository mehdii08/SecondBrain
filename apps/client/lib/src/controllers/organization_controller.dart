import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/organization_repository.dart';
import '../data/attachment_storage_contract.dart';
import '../domain/organization.dart';
import '../domain/recurrence.dart';
import '../domain/recurrence_projection.dart';
import '../services/reminder_service.dart';

class ArchivedProjectFileCleanupException implements Exception {
  const ArchivedProjectFileCleanupException();
}

class OrganizationController extends ChangeNotifier {
  OrganizationController(
    this.repository, {
    this.reminders,
    this.attachmentStorage,
  });

  final OrganizationRepository repository;
  final ReminderService? reminders;
  final AttachmentStorage? attachmentStorage;
  final _uuid = const Uuid();

  List<Area> areas = const [];
  List<Project> projects = const [];
  List<TripPlace> tripPlaces = const [];
  List<TripItineraryEntry> tripItineraryEntries = const [];
  List<ProjectFolder> folders = const [];
  List<ProjectTag> tags = const [];
  List<ProjectTask> tasks = const [];
  List<Note> notes = const [];
  List<NoteDraft> noteDrafts = const [];
  List<StoredAttachment> attachments = const [];
  List<SavedLink> links = const [];
  List<CalendarEvent> events = const [];
  List<RecurrenceOccurrence> occurrences = const [];
  List<ItemRelationship> relationships = const [];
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
    tripPlaces = snapshot.tripPlaces;
    tripItineraryEntries = snapshot.tripItineraryEntries;
    folders = snapshot.folders;
    tags = snapshot.tags;
    tasks = snapshot.tasks;
    notes = snapshot.notes;
    noteDrafts = snapshot.noteDrafts;
    attachments = snapshot.attachments;
    links = snapshot.links;
    events = snapshot.events;
    occurrences = snapshot.occurrences;
    relationships = snapshot.relationships;
    error = null;
    loading = false;
    notifyListeners();
    final service = reminders;
    if (service != null) unawaited(service.synchronize(snapshot));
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
    String? tripDestination,
    String? tripStartDate,
    String? tripEndDate,
    required String iconKey,
    required int colorValue,
    required int shade,
  }) async {
    final start = tripStartDate == null ? null : DateTime.parse(tripStartDate);
    final end = tripEndDate == null ? null : DateTime.parse(tripEndDate);
    if (start != null && end != null && end.isBefore(start)) {
      throw ArgumentError('Trip end date must be on or after the start date.');
    }
    final now = DateTime.now().toUtc();
    final project = existing == null
        ? Project(
            id: _uuid.v4(),
            name: name.trim(),
            areaId: areaId,
            kind: kind,
            stage: stage,
            dueDate: dueDate,
            tripDestination: tripDestination,
            tripStartDate: tripStartDate,
            tripEndDate: tripEndDate,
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
            tripDestination: tripDestination,
            tripStartDate: tripStartDate,
            tripEndDate: tripEndDate,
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

  Future<TripPlace> saveTripPlace({
    TripPlace? existing,
    required String projectId,
    required String name,
    required String? address,
    required String? mapUrl,
    required double? latitude,
    required double? longitude,
    required String notes,
  }) async {
    if (existing != null && existing.projectId != projectId) {
      throw ArgumentError('A Trip place cannot change projects.');
    }
    if (!projects.any(
      (project) => project.id == projectId && project.kind == ProjectKind.trip,
    )) {
      throw ArgumentError('Places can only be saved in a Trip project.');
    }
    if ((latitude == null) != (longitude == null) ||
        (latitude != null && (latitude < -90 || latitude > 90)) ||
        (longitude != null && (longitude < -180 || longitude > 180))) {
      throw ArgumentError('The place coordinates are invalid.');
    }
    final normalizedUrl = mapUrl?.trim();
    if (normalizedUrl != null && normalizedUrl.isNotEmpty) {
      final uri = Uri.tryParse(normalizedUrl);
      if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
        throw ArgumentError('The map URL must use HTTP or HTTPS.');
      }
    }
    final now = DateTime.now().toUtc();
    final place = existing == null
        ? TripPlace(
            id: _uuid.v4(),
            projectId: projectId,
            name: name.trim(),
            address: address?.trim().isEmpty == true ? null : address?.trim(),
            mapUrl: normalizedUrl?.isEmpty == true ? null : normalizedUrl,
            latitude: latitude,
            longitude: longitude,
            notes: notes.trim(),
            order: tripPlaces
                .where((item) => item.projectId == projectId)
                .length,
            createdAt: now,
            updatedAt: now,
          )
        : existing.copyWith(
            name: name.trim(),
            address: address?.trim().isEmpty == true ? null : address?.trim(),
            mapUrl: normalizedUrl?.isEmpty == true ? null : normalizedUrl,
            latitude: latitude,
            longitude: longitude,
            notes: notes.trim(),
            updatedAt: now,
          );
    if (repository is! TripPlaceRepository) {
      throw StateError('Trip places are unavailable in this data source.');
    }
    final placeRepository = repository as TripPlaceRepository;
    await placeRepository.saveTripPlace(place);
    await refresh();
    return place;
  }

  Future<DeletedContentReferences> deleteTripPlace(TripPlace place) async {
    if (repository is! TripPlaceRepository) {
      throw StateError('Trip places are unavailable in this data source.');
    }
    final itineraryEntries = tripItineraryEntries
        .where(
          (entry) =>
              entry.contentType == TripItineraryContentType.place &&
              entry.contentId == place.id,
        )
        .toList();
    final placeRepository = repository as TripPlaceRepository;
    await placeRepository.deleteTripPlace(place.id);
    await refresh();
    return DeletedContentReferences(tripItineraryEntries: itineraryEntries);
  }

  Future<void> restoreTripPlace(
    TripPlace place, {
    DeletedContentReferences references = const DeletedContentReferences(),
  }) async {
    if (repository is! TripPlaceRepository) {
      throw StateError('Trip places are unavailable in this data source.');
    }
    final placeRepository = repository as TripPlaceRepository;
    await placeRepository.saveTripPlace(place);
    await _restoreTripItineraryEntries(references.tripItineraryEntries);
    await refresh();
  }

  Future<TripItineraryEntry> addTripItineraryEntry({
    required String projectId,
    required String travelDate,
    required TripItineraryContentType contentType,
    required String contentId,
  }) async {
    if (repository is! TripItineraryRepository) {
      throw StateError('Trip itinerary is unavailable in this data source.');
    }
    final entry = TripItineraryEntry(
      id: _uuid.v4(),
      projectId: projectId,
      travelDate: travelDate,
      contentType: contentType,
      contentId: contentId,
      order: tripItineraryEntries
          .where(
            (item) =>
                item.projectId == projectId && item.travelDate == travelDate,
          )
          .length,
      createdAt: DateTime.now().toUtc(),
    );
    final itineraryRepository = repository as TripItineraryRepository;
    await itineraryRepository.saveTripItineraryEntry(entry);
    await refresh();
    return entry;
  }

  Future<void> removeTripItineraryEntry(TripItineraryEntry entry) async {
    if (repository is! TripItineraryRepository) {
      throw StateError('Trip itinerary is unavailable in this data source.');
    }
    final itineraryRepository = repository as TripItineraryRepository;
    await itineraryRepository.deleteTripItineraryEntry(entry.id);
    await refresh();
  }

  Future<ProjectTag> saveTag({
    ProjectTag? existing,
    required String? projectId,
    required String name,
    int colorValue = 0xFFA855F7,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) throw ArgumentError('A tag name is required.');
    if (existing != null && existing.projectId != projectId) {
      throw ArgumentError('A tag cannot change its scope.');
    }
    final now = DateTime.now().toUtc();
    final tag = existing == null
        ? ProjectTag(
            id: _uuid.v4(),
            projectId: projectId,
            name: trimmedName,
            colorValue: colorValue,
            order: tags.where((item) => item.projectId == projectId).length,
            createdAt: now,
            updatedAt: now,
          )
        : existing.copyWith(
            name: trimmedName,
            colorValue: colorValue,
            updatedAt: now,
          );
    await repository.saveTag(tag);
    await refresh();
    return tag;
  }

  Future<void> deleteTag(ProjectTag tag) async {
    await repository.deleteTag(tag.id);
    await refresh();
  }

  Future<void> mergeTags(ProjectTag source, ProjectTag destination) async {
    await repository.mergeTags(source.id, destination.id);
    await refresh();
  }

  Future<void> addRelationships(
    ContentReference source,
    Iterable<ContentReference> targets,
  ) async {
    final existing = relationships
        .where((relationship) => relationship.connects(source))
        .map((relationship) => relationship.other(source)!)
        .toSet();
    for (final target in targets.toSet()) {
      if (target == source || existing.contains(target)) continue;
      await repository.saveRelationship(
        ItemRelationship.between(
          source,
          target,
          createdAt: DateTime.now().toUtc(),
        ),
      );
    }
    await refresh();
  }

  Future<void> removeRelationship(ItemRelationship relationship) async {
    await repository.deleteRelationship(relationship.id);
    await refresh();
  }

  Future<ProjectFolder> saveFolder({
    ProjectFolder? existing,
    required String projectId,
    required String? parentFolderId,
    required String name,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) throw ArgumentError('A folder name is required.');
    final parentChanged = existing?.parentFolderId != parentFolderId;
    final siblingCount = folders
        .where(
          (folder) =>
              folder.projectId == projectId &&
              folder.parentFolderId == parentFolderId &&
              folder.id != existing?.id,
        )
        .length;
    final now = DateTime.now().toUtc();
    final folder = existing == null
        ? ProjectFolder(
            id: _uuid.v4(),
            projectId: projectId,
            parentFolderId: parentFolderId,
            name: trimmedName,
            order: siblingCount,
            createdAt: now,
            updatedAt: now,
          )
        : existing.copyWith(
            name: trimmedName,
            parentFolderId: parentFolderId,
            order: parentChanged ? siblingCount : existing.order,
            updatedAt: now,
          );
    await repository.saveFolder(folder);
    await refresh();
    return folder;
  }

  Future<void> reorderFolders(List<ProjectFolder> reordered) async {
    for (var index = 0; index < reordered.length; index++) {
      await repository.saveFolder(
        reordered[index].copyWith(
          order: index,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
    }
    await refresh();
  }

  Future<ProjectFolderDeletion> deleteFolder(
    ProjectFolder folder, {
    required String? destinationFolderId,
  }) async {
    final deletion = ProjectFolderDeletion(
      folder: folder,
      children: folders
          .where((candidate) => candidate.parentFolderId == folder.id)
          .toList(),
      tasks: tasks.where((task) => task.folderId == folder.id).toList(),
      notes: notes.where((note) => note.folderId == folder.id).toList(),
      noteDrafts: noteDrafts
          .where((draft) => draft.folderId == folder.id)
          .toList(),
      attachments: attachments
          .where((attachment) => attachment.folderId == folder.id)
          .toList(),
      links: links.where((link) => link.folderId == folder.id).toList(),
      events: events.where((event) => event.folderId == folder.id).toList(),
    );
    await repository.deleteFolder(
      folder.id,
      destinationFolderId: destinationFolderId,
    );
    await refresh();
    return deletion;
  }

  Future<void> restoreFolderDeletion(ProjectFolderDeletion deletion) async {
    await repository.saveFolder(deletion.folder);
    for (final child in deletion.children) {
      await repository.saveFolder(child);
    }
    for (final task in deletion.tasks) {
      await repository.saveTask(task);
    }
    for (final note in deletion.notes) {
      await repository.saveNote(note);
    }
    for (final draft in deletion.noteDrafts) {
      await repository.saveNoteDraft(draft);
    }
    for (final attachment in deletion.attachments) {
      await repository.saveAttachment(attachment);
    }
    for (final link in deletion.links) {
      await repository.saveLink(link);
    }
    for (final event in deletion.events) {
      await repository.saveEvent(event);
    }
    await refresh();
  }

  Future<void> setArchived(Project project, bool archived) async {
    await updateProject(
      project.copyWith(archivedAt: archived ? DateTime.now().toUtc() : null),
    );
  }

  Future<void> deleteArchivedProject(Project project) async {
    if (!project.isArchived) {
      throw StateError('Only archived projects can be deleted permanently.');
    }
    final projectAttachments = attachments.where(
      (attachment) => attachment.projectId == project.id,
    );
    if (projectAttachments.isNotEmpty && attachmentStorage == null) {
      throw StateError('Local attachment storage is not configured.');
    }

    final attachmentIds = await repository.deleteArchivedProject(project.id);
    Object? cleanupFailure;
    for (final id in attachmentIds) {
      try {
        await attachmentStorage!.delete(id);
      } catch (exception) {
        cleanupFailure ??= exception;
      }
    }
    await refresh();
    if (cleanupFailure != null) {
      throw const ArchivedProjectFileCleanupException();
    }
  }

  Future<NoteDraft> openNoteDraft({Note? note, String? projectId}) async {
    final noteId = note?.id;
    final existing = noteId == null
        ? null
        : noteDrafts.where((draft) => draft.id == noteId).firstOrNull;
    if (existing != null) return existing;
    final now = DateTime.now().toUtc();
    final draft = NoteDraft(
      id: noteId ?? _uuid.v4(),
      projectId: note?.projectId ?? projectId,
      folderId: note?.folderId,
      tagIds: note?.tagIds ?? const [],
      content: note?.content ?? '',
      richContent: note?.richContent,
      attachmentIds: note?.attachmentIds ?? const [],
      createdAt: note?.createdAt ?? now,
      updatedAt: now,
    );
    await repository.saveNoteDraft(draft);
    noteDrafts = [...noteDrafts.where((item) => item.id != draft.id), draft]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    notifyListeners();
    return draft;
  }

  Future<void> saveNoteDraft(NoteDraft draft) async {
    await repository.saveNoteDraft(draft);
    noteDrafts = [...noteDrafts.where((item) => item.id != draft.id), draft]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> saveNote(NoteDraft draft, {ContentReference? linkTo}) async {
    final previous = notes.where((note) => note.id == draft.id).firstOrNull;
    final selectedFolder = draft.folderId == null
        ? null
        : folders.where((folder) => folder.id == draft.folderId).firstOrNull;
    final normalizedDraft =
        draft.folderId != null && selectedFolder?.projectId != draft.projectId
        ? draft.copyWith(folderId: null)
        : draft;
    if (previous != null &&
        (previous.projectId != normalizedDraft.projectId ||
            previous.folderId != normalizedDraft.folderId)) {
      final linkedIds = normalizedDraft.attachmentIds.toSet();
      for (final attachment in attachments) {
        if (linkedIds.contains(attachment.id)) {
          await repository.saveAttachment(
            attachment.copyWith(
              projectId: normalizedDraft.projectId,
              folderId: normalizedDraft.folderId,
              updatedAt: DateTime.now().toUtc(),
            ),
          );
        }
      }
    }
    final now = DateTime.now().toUtc();
    await repository.saveNote(
      Note(
        id: normalizedDraft.id,
        projectId: normalizedDraft.projectId,
        folderId: normalizedDraft.folderId,
        tagIds: normalizedDraft.tagIds,
        content: normalizedDraft.content,
        richContent: normalizedDraft.richContent,
        attachmentIds: normalizedDraft.attachmentIds,
        createdAt: previous?.createdAt ?? normalizedDraft.createdAt,
        updatedAt: now,
      ),
      linkTo: linkTo,
    );
    await refresh();
  }

  Future<void> updateNote(Note note) async {
    final oldNote = notes.where((item) => item.id == note.id).firstOrNull;
    final selectedFolder = note.folderId == null
        ? null
        : folders.where((folder) => folder.id == note.folderId).firstOrNull;
    final normalizedNote =
        note.folderId != null && selectedFolder?.projectId != note.projectId
        ? note.copyWith(folderId: null)
        : note;
    if (oldNote != null &&
        (oldNote.projectId != normalizedNote.projectId ||
            oldNote.folderId != normalizedNote.folderId)) {
      final linkedIds = oldNote.attachmentIds.toSet();
      for (final attachment in attachments) {
        if (linkedIds.contains(attachment.id)) {
          await repository.saveAttachment(
            attachment.copyWith(
              projectId: normalizedNote.projectId,
              folderId: normalizedNote.folderId,
              updatedAt: DateTime.now().toUtc(),
            ),
          );
        }
      }
    }
    await repository.saveNote(
      normalizedNote.copyWith(updatedAt: DateTime.now().toUtc()),
    );
    await refresh();
  }

  Future<StoredAttachment> addImageAttachment({
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
    required String? projectId,
    String? folderId,
    List<String> tagIds = const [],
  }) => addAttachment(
    fileName: fileName,
    mimeType: mimeType,
    bytes: bytes,
    projectId: projectId,
    folderId: folderId,
    tagIds: tagIds,
  );

  Future<StoredAttachment> addAttachment({
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
    required String? projectId,
    String? folderId,
    List<String> tagIds = const [],
    ContentReference? linkTo,
  }) async {
    final storage = attachmentStorage;
    if (storage == null) {
      throw StateError('Local attachment storage is not configured.');
    }
    if (projectId != null &&
        !projects.any((project) => project.id == projectId)) {
      throw StateError('The selected project no longer exists.');
    }
    final now = DateTime.now().toUtc();
    final attachment = StoredAttachment(
      id: _uuid.v4(),
      projectId: projectId,
      folderId: folderId,
      tagIds: tagIds,
      fileName: fileName,
      mimeType: mimeType,
      sizeBytes: bytes.length,
      createdAt: now,
      updatedAt: now,
    );
    await storage.put(attachment.id, bytes);
    try {
      await repository.saveAttachment(attachment, linkTo: linkTo);
    } catch (_) {
      await storage.delete(attachment.id);
      rethrow;
    }
    await refresh();
    return attachment;
  }

  Future<void> updateAttachment(StoredAttachment attachment) async {
    if (attachment.projectId != null &&
        !projects.any((project) => project.id == attachment.projectId)) {
      throw StateError('The selected project no longer exists.');
    }
    final selectedFolder = attachment.folderId == null
        ? null
        : folders
              .where((folder) => folder.id == attachment.folderId)
              .firstOrNull;
    final normalizedAttachment =
        attachment.folderId != null &&
            selectedFolder?.projectId != attachment.projectId
        ? attachment.copyWith(folderId: null)
        : attachment;
    await repository.saveAttachment(
      normalizedAttachment.copyWith(updatedAt: DateTime.now().toUtc()),
    );
    await refresh();
  }

  Future<SavedLink> saveLink({
    SavedLink? existing,
    required String? projectId,
    required String url,
    required String? title,
    required String? description,
    required String? folderId,
    List<String> tagIds = const [],
    String? previewTitle,
    String? previewDescription,
    String? previewImageUrl,
    String? faviconUrl,
    ContentReference? linkTo,
  }) async {
    if (projectId != null && !projects.any((item) => item.id == projectId)) {
      throw StateError('The selected project no longer exists.');
    }
    final now = DateTime.now().toUtc();
    final link = SavedLink(
      id: existing?.id ?? _uuid.v4(),
      projectId: projectId,
      folderId: folderId,
      tagIds: tagIds,
      url: url.trim(),
      title: _trimToNull(title),
      description: _trimToNull(description),
      previewTitle: _trimToNull(previewTitle),
      previewDescription: _trimToNull(previewDescription),
      previewImageUrl: _trimToNull(previewImageUrl),
      faviconUrl: _trimToNull(faviconUrl),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await repository.saveLink(link, linkTo: linkTo);
    await refresh();
    return link;
  }

  Future<void> updateLink(SavedLink link) async {
    if (link.projectId != null &&
        !projects.any((item) => item.id == link.projectId)) {
      throw StateError('The selected project no longer exists.');
    }
    final selectedFolder = link.folderId == null
        ? null
        : folders.where((folder) => folder.id == link.folderId).firstOrNull;
    final normalizedLink =
        link.folderId != null && selectedFolder?.projectId != link.projectId
        ? link.copyWith(folderId: null)
        : link;
    await repository.saveLink(
      normalizedLink.copyWith(updatedAt: DateTime.now().toUtc()),
    );
    await refresh();
  }

  Future<List<ItemRelationship>> deleteLink(SavedLink link) async {
    final relationships = await repository.deleteLink(link.id);
    await refresh();
    return relationships;
  }

  Future<void> restoreLink(
    SavedLink link, {
    List<ItemRelationship> relationships = const [],
  }) async {
    await repository.saveLink(link);
    for (final relationship in relationships) {
      await repository.saveRelationship(relationship);
    }
    await refresh();
  }

  Future<AttachmentDeletion> deleteAttachment(
    StoredAttachment attachment,
  ) async {
    final storage = attachmentStorage;
    if (storage == null) {
      throw StateError('Local attachment storage is not configured.');
    }
    final bytes = await storage.get(attachment.id);
    if (bytes == null) throw StateError('The attachment bytes are missing.');
    await storage.delete(attachment.id);
    late final AttachmentReferences references;
    try {
      references = await repository.deleteAttachment(attachment.id);
    } catch (_) {
      await storage.put(attachment.id, bytes);
      rethrow;
    }
    await refresh();
    return AttachmentDeletion(
      attachment: attachment,
      bytes: bytes,
      references: references,
    );
  }

  Future<void> restoreAttachment(AttachmentDeletion deletion) async {
    final storage = attachmentStorage;
    if (storage == null) {
      throw StateError('Local attachment storage is not configured.');
    }
    await storage.put(deletion.attachment.id, deletion.bytes);
    try {
      await repository.restoreAttachment(
        deletion.attachment,
        deletion.references,
      );
    } catch (_) {
      await storage.delete(deletion.attachment.id);
      rethrow;
    }
    await refresh();
  }

  String? _trimToNull(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();

  Future<void> discardNoteDraft(NoteDraft draft) async {
    await repository.deleteNoteDraft(draft.id);
    await refresh();
  }

  Future<DeletedContentReferences> deleteNote(Note note) async {
    final itineraryEntries = tripItineraryEntries
        .where(
          (entry) =>
              entry.contentType == TripItineraryContentType.note &&
              entry.contentId == note.id,
        )
        .toList();
    final relationships = await repository.deleteNote(note.id);
    await refresh();
    return DeletedContentReferences(
      relationships: relationships,
      tripItineraryEntries: itineraryEntries,
    );
  }

  Future<void> restoreNote(
    Note note, {
    DeletedContentReferences references = const DeletedContentReferences(),
  }) async {
    await repository.saveNote(note);
    for (final relationship in references.relationships) {
      await repository.saveRelationship(relationship);
    }
    await _restoreTripItineraryEntries(references.tripItineraryEntries);
    await refresh();
  }

  Future<void> _restoreTripItineraryEntries(
    List<TripItineraryEntry> entries,
  ) async {
    if (repository is! TripItineraryRepository) return;
    final repo = repository as TripItineraryRepository;
    for (final entry in entries) {
      await repo.saveTripItineraryEntry(entry);
    }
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

  Future<void> setProjectTaskSort(String projectId, bool newestFirst) async {
    final project = projects.where((item) => item.id == projectId).firstOrNull;
    if (project == null) return;
    await repository.saveProject(
      project.copyWith(
        tasksNewestFirst: newestFirst,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    await refresh();
  }

  Future<void> reorderProjectTasks(List<ProjectTask> reordered) async {
    if (reordered.isEmpty) return;
    final projectId = reordered.first.projectId;
    final folderId = reordered.first.folderId;
    final parentTaskId = reordered.first.parentTaskId;
    if (reordered.any(
      (task) =>
          task.projectId != projectId ||
          task.folderId != folderId ||
          task.parentTaskId != parentTaskId,
    )) {
      throw ArgumentError('Tasks can only be reordered within their group.');
    }
    for (var index = 0; index < reordered.length; index++) {
      await repository.saveTask(
        reordered[index].copyWith(
          order: index,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
    }
    await refresh();
  }

  Future<ProjectTask> createTask({
    String? projectId,
    String? folderId,
    List<String> tagIds = const [],
    String? parentTaskId,
    required String title,
    String description = '',
    TaskStatus status = TaskStatus.toDo,
    TaskPriority priority = TaskPriority.none,
    String? dueDate,
    String? dueTime,
    RecurrenceRule? recurrenceRule,
    List<int> reminderOffsetsMinutes = const [],
    String? iconKey,
    int? colorValue,
    int? shade,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) throw ArgumentError('Task title is required.');
    var project = projectId == null
        ? null
        : projects.where((item) => item.id == projectId).firstOrNull;
    if (parentTaskId != null) {
      final parent = tasks.where((item) => item.id == parentTaskId).firstOrNull;
      if (parent == null || parent.parentTaskId != null) {
        throw ArgumentError('Subtasks can only be one level deep.');
      }
      projectId = parent.projectId;
      folderId = parent.folderId;
      project = projectId == null
          ? null
          : projects.where((item) => item.id == projectId).firstOrNull;
    }
    final now = DateTime.now().toUtc();
    final siblings = tasks.where(
      (task) =>
          task.projectId == projectId &&
          task.folderId == folderId &&
          task.parentTaskId == parentTaskId,
    );
    final task = ProjectTask(
      id: _uuid.v4(),
      projectId: projectId,
      folderId: folderId,
      tagIds: tagIds,
      parentTaskId: parentTaskId,
      title: trimmedTitle,
      description: description.trim(),
      status: status,
      priority: priority,
      dueDate: dueDate,
      dueTime: dueTime,
      recurrenceRule: recurrenceRule,
      reminderOffsetsMinutes: reminderOffsetsMinutes.toSet().toList()..sort(),
      order: siblings.isEmpty
          ? 0
          : siblings.map((task) => task.order).reduce((a, b) => a > b ? a : b) +
                1,
      iconKey: iconKey ?? project?.iconKey ?? 'project',
      colorValue: colorValue ?? project?.colorValue ?? 0xFF71717A,
      shade: shade ?? project?.shade ?? 3,
      createdAt: now,
      updatedAt: now,
    );
    await repository.saveTask(task);
    await refresh();
    return task;
  }

  Future<void> setTaskDone(ProjectTask task, bool done) async {
    await updateTask(
      task.copyWith(status: done ? TaskStatus.done : TaskStatus.toDo),
    );
  }

  Future<void> updateTask(ProjectTask task) async {
    if (task.parentTaskId case final parentTaskId?) {
      final parent = tasks.where((item) => item.id == parentTaskId).firstOrNull;
      if (parent != null && parent.projectId == task.projectId) {
        task = task.copyWith(folderId: parent.folderId);
      }
    }
    final selectedFolder = task.folderId == null
        ? null
        : folders.where((folder) => folder.id == task.folderId).firstOrNull;
    if (task.folderId != null && selectedFolder?.projectId != task.projectId) {
      task = task.copyWith(folderId: null);
    }
    final previous = tasks.where((value) => value.id == task.id).firstOrNull;
    if (previous != null &&
        (previous.projectId != task.projectId ||
            previous.folderId != task.folderId ||
            previous.parentTaskId != task.parentTaskId)) {
      final destination = tasks.where(
        (candidate) =>
            candidate.id != task.id &&
            candidate.projectId == task.projectId &&
            candidate.folderId == task.folderId &&
            candidate.parentTaskId == task.parentTaskId,
      );
      task = task.copyWith(
        order: destination.isEmpty
            ? 0
            : destination
                      .map((candidate) => candidate.order)
                      .reduce((a, b) => a > b ? a : b) +
                  1,
      );
    }
    if (previous != null &&
        previous.recurrenceRule != null &&
        task.title != previous.title) {
      for (final occurrence in occurrences.where(
        (value) =>
            value.kind == RecurrenceItemKind.task &&
            value.seriesId == task.id &&
            value.titleOverride == null &&
            (value.taskStatus == TaskStatus.done ||
                value.taskStatus == TaskStatus.skipped),
      )) {
        await repository.saveOccurrence(
          occurrence.copyWith(
            titleOverride: previous.title,
            updatedAt: DateTime.now().toUtc(),
          ),
        );
      }
    }
    await repository.saveTask(task.copyWith(updatedAt: DateTime.now().toUtc()));
    await refresh();
  }

  Future<DeletedContentReferences> deleteTaskSeries(ProjectTask task) async {
    final itineraryEntries = tripItineraryEntries
        .where(
          (entry) =>
              entry.contentType == TripItineraryContentType.task &&
              entry.contentId == task.id,
        )
        .toList();
    final relationships = await repository.deleteTask(task.id);
    await refresh();
    return DeletedContentReferences(
      relationships: relationships,
      tripItineraryEntries: itineraryEntries,
    );
  }

  Future<void> restoreTaskSeries({
    required ProjectTask task,
    List<ProjectTask> subtasks = const [],
    List<RecurrenceOccurrence> exceptions = const [],
    DeletedContentReferences references = const DeletedContentReferences(),
  }) async {
    await repository.saveTask(task);
    for (final subtask in subtasks) {
      await repository.saveTask(subtask);
    }
    for (final exception in exceptions) {
      await repository.saveOccurrence(exception);
    }
    for (final relationship in references.relationships) {
      await repository.saveRelationship(relationship);
    }
    await _restoreTripItineraryEntries(references.tripItineraryEntries);
    await refresh();
  }

  Future<void> createEvent({
    String? projectId,
    String? folderId,
    List<String> tagIds = const [],
    required String title,
    String description = '',
    required bool allDay,
    required String startDate,
    required String endDate,
    String? startTime,
    String? endTime,
    int? timeZoneOffsetMinutes,
    RecurrenceRule? recurrenceRule,
    List<int> reminderOffsetsMinutes = const [],
    int? colorValue,
    int shade = 3,
    ContentReference? linkTo,
  }) async {
    final project = projectId == null
        ? null
        : projects.where((item) => item.id == projectId).firstOrNull;
    final now = DateTime.now().toUtc();
    await repository.saveEvent(
      CalendarEvent(
        id: _uuid.v4(),
        projectId: projectId,
        folderId: folderId,
        tagIds: tagIds,
        title: title.trim(),
        description: description.trim(),
        allDay: allDay,
        startDate: startDate,
        endDate: endDate,
        startTime: allDay ? null : startTime,
        endTime: allDay ? null : endTime,
        timeZoneOffsetMinutes: allDay
            ? 0
            : timeZoneOffsetMinutes ?? DateTime.now().timeZoneOffset.inMinutes,
        recurrenceRule: recurrenceRule,
        reminderOffsetsMinutes: reminderOffsetsMinutes.toSet().toList()..sort(),
        colorValue: colorValue ?? project?.colorValue ?? 0xFF3B82F6,
        shade: shade,
        createdAt: now,
        updatedAt: now,
      ),
      linkTo: linkTo,
    );
    await refresh();
  }

  Future<void> updateEvent(CalendarEvent event) async {
    final selectedFolder = event.folderId == null
        ? null
        : folders.where((folder) => folder.id == event.folderId).firstOrNull;
    if (event.folderId != null &&
        selectedFolder?.projectId != event.projectId) {
      event = event.copyWith(folderId: null);
    }
    await repository.saveEvent(
      event.copyWith(updatedAt: DateTime.now().toUtc()),
    );
    await refresh();
  }

  Future<DeletedContentReferences> deleteEventSeries(
    CalendarEvent event,
  ) async {
    final itineraryEntries = tripItineraryEntries
        .where(
          (entry) =>
              entry.contentType == TripItineraryContentType.event &&
              entry.contentId == event.id,
        )
        .toList();
    final relationships = await repository.deleteEvent(event.id);
    await refresh();
    return DeletedContentReferences(
      relationships: relationships,
      tripItineraryEntries: itineraryEntries,
    );
  }

  Future<void> restoreEventSeries({
    required CalendarEvent event,
    List<RecurrenceOccurrence> exceptions = const [],
    DeletedContentReferences references = const DeletedContentReferences(),
  }) async {
    await repository.saveEvent(event);
    for (final exception in exceptions) {
      await repository.saveOccurrence(exception);
    }
    for (final relationship in references.relationships) {
      await repository.saveRelationship(relationship);
    }
    await _restoreTripItineraryEntries(references.tripItineraryEntries);
    await refresh();
  }

  Future<void> saveOccurrence(RecurrenceOccurrence occurrence) async {
    await repository.saveOccurrence(
      occurrence.copyWith(updatedAt: DateTime.now().toUtc()),
    );
    await refresh();
  }

  Future<void> deleteOccurrence(RecurrenceOccurrence occurrence) async {
    await repository.deleteOccurrence(occurrence);
    await refresh();
  }

  Future<void> setTaskOccurrenceStatus(
    TaskOccurrenceProjection occurrence,
    TaskStatus status,
  ) async {
    final previous = occurrence.exception;
    final series = occurrence.series;
    final baseStatus = occurrence.occurrenceDate == series.dueDate
        ? series.status
        : TaskStatus.toDo;
    final keepsOtherOverrides =
        previous?.dateOverride != null || previous?.titleOverride != null;
    if (status == baseStatus && !keepsOtherOverrides) {
      if (previous != null) await repository.deleteOccurrence(previous);
      await refresh();
      return;
    }
    final terminal = status == TaskStatus.done || status == TaskStatus.skipped;
    final now = DateTime.now();
    final completionDate = terminal ? _localDateKey(now) : null;
    final exception = previous == null
        ? RecurrenceOccurrence(
            kind: RecurrenceItemKind.task,
            seriesId: series.id,
            occurrenceDate: occurrence.occurrenceDate,
            taskStatus: status == baseStatus ? null : status,
            completedAt: terminal ? now.toUtc() : null,
            completionDate: completionDate,
            updatedAt: now.toUtc(),
          )
        : previous.copyWith(
            taskStatus: status == baseStatus ? null : status,
            completedAt: terminal ? now.toUtc() : null,
            completionDate: completionDate,
            updatedAt: now.toUtc(),
          );
    await repository.saveOccurrence(exception);
    await refresh();
  }

  Future<void> saveTaskOccurrenceEdits(
    TaskOccurrenceProjection occurrence, {
    required String title,
    required String date,
  }) async {
    final previous = occurrence.exception;
    final now = DateTime.now().toUtc();
    final exception = previous == null
        ? RecurrenceOccurrence(
            kind: RecurrenceItemKind.task,
            seriesId: occurrence.series.id,
            occurrenceDate: occurrence.occurrenceDate,
            dateOverride: date == occurrence.occurrenceDate ? null : date,
            titleOverride: title.trim() == occurrence.series.title
                ? null
                : title.trim(),
            updatedAt: now,
          )
        : previous.copyWith(
            dateOverride: date == occurrence.occurrenceDate ? null : date,
            titleOverride: title.trim() == occurrence.series.title
                ? null
                : title.trim(),
            updatedAt: now,
          );
    await repository.saveOccurrence(exception);
    await refresh();
  }

  Future<void> saveEventOccurrenceEdits(
    EventOccurrenceProjection occurrence, {
    required String title,
    required String date,
  }) async {
    final previous = occurrence.exception;
    final now = DateTime.now().toUtc();
    final exception = previous == null
        ? RecurrenceOccurrence(
            kind: RecurrenceItemKind.event,
            seriesId: occurrence.series.id,
            occurrenceDate: occurrence.occurrenceDate,
            dateOverride: date == occurrence.occurrenceDate ? null : date,
            titleOverride: title.trim() == occurrence.series.title
                ? null
                : title.trim(),
            updatedAt: now,
          )
        : previous.copyWith(
            dateOverride: date == occurrence.occurrenceDate ? null : date,
            titleOverride: title.trim() == occurrence.series.title
                ? null
                : title.trim(),
            updatedAt: now,
          );
    await repository.saveOccurrence(exception);
    await refresh();
  }

  Future<RecurrenceOccurrence> deleteTaskOccurrence(
    TaskOccurrenceProjection occurrence,
  ) async {
    final now = DateTime.now();
    final previous = occurrence.exception;
    final deleted = previous == null
        ? RecurrenceOccurrence(
            kind: RecurrenceItemKind.task,
            seriesId: occurrence.series.id,
            occurrenceDate: occurrence.occurrenceDate,
            taskStatus: TaskStatus.skipped,
            completedAt: now.toUtc(),
            completionDate: _localDateKey(now),
            isDeleted: true,
            updatedAt: now.toUtc(),
          )
        : previous.copyWith(
            taskStatus: TaskStatus.skipped,
            completedAt: now.toUtc(),
            completionDate: _localDateKey(now),
            isDeleted: true,
            updatedAt: now.toUtc(),
          );
    await repository.saveOccurrence(deleted);
    await refresh();
    return deleted;
  }

  Future<RecurrenceOccurrence> deleteEventOccurrence(
    EventOccurrenceProjection occurrence,
  ) async {
    final previous = occurrence.exception;
    final now = DateTime.now().toUtc();
    final deleted = previous == null
        ? RecurrenceOccurrence(
            kind: RecurrenceItemKind.event,
            seriesId: occurrence.series.id,
            occurrenceDate: occurrence.occurrenceDate,
            isDeleted: true,
            updatedAt: now,
          )
        : previous.copyWith(isDeleted: true, updatedAt: now);
    await repository.saveOccurrence(deleted);
    await refresh();
    return deleted;
  }

  Future<void> restoreOccurrence({
    required RecurrenceOccurrence deleted,
    RecurrenceOccurrence? previous,
  }) async {
    if (previous == null) {
      await repository.deleteOccurrence(deleted);
    } else {
      await repository.saveOccurrence(previous);
    }
    await refresh();
  }
}

class AttachmentDeletion {
  const AttachmentDeletion({
    required this.attachment,
    required this.bytes,
    required this.references,
  });

  final StoredAttachment attachment;
  final Uint8List bytes;
  final AttachmentReferences references;
}

String _localDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
