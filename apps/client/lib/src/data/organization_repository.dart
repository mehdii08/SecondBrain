import 'dart:convert';
import 'dart:typed_data';

import 'package:sembast/blob.dart';
import 'package:sembast/sembast.dart';

import '../domain/organization.dart';
import '../domain/recurrence.dart';

abstract class OrganizationRepository {
  Future<OrganizationSnapshot> load();
  Future<void> saveArea(Area area);
  Future<void> deleteArea(String areaId);
  Future<void> saveProject(Project project);
  Future<List<String>> deleteArchivedProject(String projectId);
  Future<void> saveFolder(ProjectFolder folder);
  Future<void> saveTag(ProjectTag tag);
  Future<void> deleteTag(String tagId);
  Future<void> mergeTags(String sourceTagId, String destinationTagId);
  Future<void> saveRelationship(ItemRelationship relationship);
  Future<void> deleteRelationship(String relationshipId);
  Future<void> deleteFolder(
    String folderId, {
    required String? destinationFolderId,
  });
  Future<void> saveNote(Note note, {ContentReference? linkTo});
  Future<void> saveNoteDraft(NoteDraft draft);
  Future<void> saveAttachment(
    StoredAttachment attachment, {
    ContentReference? linkTo,
  });
  Future<void> saveLink(SavedLink link, {ContentReference? linkTo});
  Future<List<ItemRelationship>> deleteLink(String linkId);
  Future<AttachmentReferences> deleteAttachment(String attachmentId);
  Future<void> restoreAttachment(
    StoredAttachment attachment,
    AttachmentReferences references,
  );
  Future<void> deleteNoteDraft(String noteId);
  Future<List<ItemRelationship>> deleteNote(String noteId);
  Future<void> saveTask(ProjectTask task);
  Future<List<ItemRelationship>> deleteTask(String taskId);
  Future<void> saveEvent(CalendarEvent event, {ContentReference? linkTo});
  Future<List<ItemRelationship>> deleteEvent(String eventId);
  Future<void> saveOccurrence(RecurrenceOccurrence occurrence);
  Future<void> deleteOccurrence(RecurrenceOccurrence occurrence);
}

abstract interface class TripPlaceRepository {
  Future<void> saveTripPlace(TripPlace place);
  Future<void> deleteTripPlace(String placeId);
}

abstract interface class TripItineraryRepository {
  Future<void> saveTripItineraryEntry(TripItineraryEntry entry);
  Future<void> deleteTripItineraryEntry(String entryId);
}

abstract interface class ReplaceableOrganizationRepository {
  Future<void> replaceAll(
    OrganizationSnapshot snapshot, {
    required String? languageCode,
    required String calendarSystem,
    required String themeMode,
    required double textScale,
    required DateTime? lastBackupAt,
  });
}

abstract interface class RestoreJournalRepository {
  Future<void> saveRestoreJournal(Uint8List backupBytes);
  Future<Uint8List?> loadRestoreJournal();
  Future<void> clearRestoreJournal();
}

class SembastOrganizationRepository
    implements
        OrganizationRepository,
        ReplaceableOrganizationRepository,
        RestoreJournalRepository,
        TripPlaceRepository,
        TripItineraryRepository {
  SembastOrganizationRepository(this.database);

  final Database database;
  final _areas = stringMapStoreFactory.store('areas');
  final _projects = stringMapStoreFactory.store('projects');
  final _tripPlaces = stringMapStoreFactory.store('trip_places');
  final _tripItinerary = stringMapStoreFactory.store('trip_itinerary');
  final _folders = stringMapStoreFactory.store('project_folders');
  final _tags = stringMapStoreFactory.store('tags');
  final _relationships = stringMapStoreFactory.store('item_relationships');
  final _notes = stringMapStoreFactory.store('notes');
  final _noteDrafts = stringMapStoreFactory.store('note_drafts');
  final _attachments = stringMapStoreFactory.store('attachments');
  final _links = stringMapStoreFactory.store('links');
  final _tasks = stringMapStoreFactory.store('tasks');
  final _events = stringMapStoreFactory.store('events');
  final _occurrences = stringMapStoreFactory.store('recurrence_occurrences');
  final _settings = stringMapStoreFactory.store('settings');
  final _restoreJournal = stringMapStoreFactory.store('restore_journal');

  @override
  Future<void> saveRestoreJournal(Uint8List backupBytes) async {
    await _restoreJournal.record('pending').put(database, {
      'backup': Blob(backupBytes),
    });
  }

  @override
  Future<Uint8List?> loadRestoreJournal() async {
    final values = await _restoreJournal.record('pending').get(database);
    return (values?['backup'] as Blob?)?.bytes;
  }

  @override
  Future<void> clearRestoreJournal() async {
    await _restoreJournal.record('pending').delete(database);
  }

  @override
  Future<void> replaceAll(
    OrganizationSnapshot snapshot, {
    required String? languageCode,
    required String calendarSystem,
    required String themeMode,
    required double textScale,
    required DateTime? lastBackupAt,
  }) async {
    await database.transaction((txn) async {
      for (final store in [
        _areas,
        _projects,
        _tripPlaces,
        _tripItinerary,
        _folders,
        _tags,
        _relationships,
        _notes,
        _noteDrafts,
        _attachments,
        _links,
        _tasks,
        _events,
        _occurrences,
      ]) {
        await store.delete(txn);
      }
      for (final item in snapshot.areas) {
        await _areas.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.projects) {
        await _projects.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.tripPlaces) {
        await _tripPlaces.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.tripItineraryEntries) {
        await _tripItinerary.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.folders) {
        await _folders.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.tags) {
        await _tags.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.relationships) {
        await _relationships.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.notes) {
        await _notes.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.noteDrafts) {
        await _noteDrafts.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.attachments) {
        await _attachments.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.links) {
        await _links.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.tasks) {
        await _tasks.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.events) {
        await _events.record(item.id).put(txn, item.toMap());
      }
      for (final item in snapshot.occurrences) {
        await _occurrences.record(item.id).put(txn, item.toMap());
      }
      await _settings.record('preferences').put(txn, {
        'languageCode': languageCode,
        'calendarSystem': calendarSystem,
        'themeMode': themeMode,
        'textScale': textScale,
        'lastBackupAt': lastBackupAt?.toUtc().toIso8601String(),
      });
    });
  }

  @override
  Future<OrganizationSnapshot> load() async {
    final areaRecords = await _areas.find(database);
    final projectRecords = await _projects.find(database);
    final tripPlaceRecords = await _tripPlaces.find(database);
    final tripItineraryRecords = await _tripItinerary.find(database);
    final folderRecords = await _folders.find(database);
    final tagRecords = await _tags.find(database);
    final relationshipRecords = await _relationships.find(database);
    final noteRecords = await _notes.find(database);
    final noteDraftRecords = await _noteDrafts.find(database);
    final attachmentRecords = await _attachments.find(database);
    final linkRecords = await _links.find(database);
    final taskRecords = await _tasks.find(database);
    final eventRecords = await _events.find(database);
    final occurrenceRecords = await _occurrences.find(database);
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
    final tripPlaces =
        tripPlaceRecords
            .map((record) => TripPlace.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) {
            final projectCompare = a.projectId.compareTo(b.projectId);
            return projectCompare != 0
                ? projectCompare
                : a.order.compareTo(b.order);
          });
    final tripItineraryEntries =
        tripItineraryRecords
            .map(
              (record) => TripItineraryEntry.fromMap(record.key, record.value),
            )
            .toList()
          ..sort((a, b) {
            final dateCompare = a.travelDate.compareTo(b.travelDate);
            return dateCompare != 0 ? dateCompare : a.order.compareTo(b.order);
          });
    final folders =
        folderRecords
            .map((record) => ProjectFolder.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) {
            final parentCompare = (a.parentFolderId ?? '').compareTo(
              b.parentFolderId ?? '',
            );
            return parentCompare != 0
                ? parentCompare
                : a.order.compareTo(b.order);
          });
    final tags =
        tagRecords
            .map((record) => ProjectTag.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) {
            final scopeCompare = (a.projectId ?? '').compareTo(
              b.projectId ?? '',
            );
            return scopeCompare != 0
                ? scopeCompare
                : a.order.compareTo(b.order);
          });
    final relationships =
        relationshipRecords
            .map((record) => ItemRelationship.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final notes =
        noteRecords
            .map((record) => Note.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final noteDrafts =
        noteDraftRecords
            .map((record) => NoteDraft.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final attachments =
        attachmentRecords
            .map((record) => StoredAttachment.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final links =
        linkRecords
            .map((record) => SavedLink.fromMap(record.key, record.value))
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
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
    final occurrences = occurrenceRecords
        .map((record) => RecurrenceOccurrence.fromMap(record.value))
        .toList();
    return OrganizationSnapshot(
      areas: areas,
      projects: projects,
      tripPlaces: tripPlaces,
      tripItineraryEntries: tripItineraryEntries,
      folders: folders,
      tags: tags,
      relationships: relationships,
      tasks: tasks,
      notes: notes,
      noteDrafts: noteDrafts,
      attachments: attachments,
      links: links,
      events: events,
      occurrences: occurrences,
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
  Future<List<String>> deleteArchivedProject(String projectId) async {
    return database.transaction((txn) async {
      final project = await _projects.record(projectId).get(txn);
      if (project == null) return const [];
      if (project['archivedAt'] == null) {
        throw StateError('Only archived projects can be deleted permanently.');
      }

      Future<List<RecordSnapshot<String, Map<String, Object?>>>> recordsFor(
        StoreRef<String, Map<String, Object?>> store,
      ) => store.find(
        txn,
        finder: Finder(filter: Filter.equals('projectId', projectId)),
      );

      final taskRecords = await recordsFor(_tasks);
      final noteRecords = await recordsFor(_notes);
      final draftRecords = await recordsFor(_noteDrafts);
      final attachmentRecords = await recordsFor(_attachments);
      final linkRecords = await recordsFor(_links);
      final eventRecords = await recordsFor(_events);
      final placeRecords = await recordsFor(_tripPlaces);
      final folderRecords = await recordsFor(_folders);
      final tagRecords = await recordsFor(_tags);

      final taskIds = taskRecords.map((record) => record.key).toSet();
      final noteIds = noteRecords.map((record) => record.key).toSet();
      final attachmentIds = attachmentRecords
          .map((record) => record.key)
          .toSet();
      final linkIds = linkRecords.map((record) => record.key).toSet();
      final eventIds = eventRecords.map((record) => record.key).toSet();
      final placeIds = placeRecords.map((record) => record.key).toSet();

      final removedReferences = <ContentReference>{
        for (final id in taskIds)
          ContentReference(type: ContentReferenceType.task, id: id),
        for (final id in noteIds)
          ContentReference(type: ContentReferenceType.note, id: id),
        for (final id in attachmentIds)
          ContentReference(type: ContentReferenceType.file, id: id),
        for (final id in linkIds)
          ContentReference(type: ContentReferenceType.link, id: id),
        for (final id in eventIds)
          ContentReference(type: ContentReferenceType.event, id: id),
      };

      // Remove project-file embeds from surviving notes and drafts. If a note
      // contained only deleted images, remove it and its relationships too.
      for (final record in await _notes.find(txn)) {
        final note = Note.fromMap(record.key, record.value);
        if (note.projectId == projectId ||
            !note.attachmentIds.any(attachmentIds.contains)) {
          continue;
        }
        final remainingIds = note.attachmentIds
            .where((id) => !attachmentIds.contains(id))
            .toList();
        final updated = note.copyWith(
          richContent: _removeFileEmbeds(note.richContent, attachmentIds),
          attachmentIds: remainingIds,
          updatedAt: DateTime.now().toUtc(),
        );
        if (updated.title.isEmpty && remainingIds.isEmpty) {
          noteIds.add(note.id);
          removedReferences.add(
            ContentReference(type: ContentReferenceType.note, id: note.id),
          );
          await _notes.record(note.id).delete(txn);
        } else {
          await _notes.record(note.id).put(txn, updated.toMap());
        }
      }
      for (final record in await _noteDrafts.find(txn)) {
        final draft = NoteDraft.fromMap(record.key, record.value);
        if (draft.projectId == projectId ||
            !draft.attachmentIds.any(attachmentIds.contains)) {
          continue;
        }
        final remainingIds = draft.attachmentIds
            .where((id) => !attachmentIds.contains(id))
            .toList();
        final updated = draft.copyWith(
          richContent: _removeFileEmbeds(draft.richContent, attachmentIds),
          attachmentIds: remainingIds,
          updatedAt: DateTime.now().toUtc(),
        );
        if (updated.content.trim().isEmpty && remainingIds.isEmpty) {
          await _noteDrafts.record(draft.id).delete(txn);
        } else {
          await _noteDrafts.record(draft.id).put(txn, updated.toMap());
        }
      }

      await _removeRelationshipsFor(txn, removedReferences);

      final deletedContentIds = {
        TripItineraryContentType.task: taskIds,
        TripItineraryContentType.event: eventIds,
        TripItineraryContentType.place: placeIds,
        TripItineraryContentType.note: noteIds,
      };
      for (final record in await _tripItinerary.find(txn)) {
        final entry = TripItineraryEntry.fromMap(record.key, record.value);
        if (entry.projectId == projectId ||
            (deletedContentIds[entry.contentType]?.contains(entry.contentId) ??
                false)) {
          await _tripItinerary.record(record.key).delete(txn);
        }
      }

      final deletedSeriesIds = {...taskIds, ...eventIds};
      if (deletedSeriesIds.isNotEmpty) {
        for (final record in await _occurrences.find(txn)) {
          if (deletedSeriesIds.contains(record.value['seriesId'])) {
            await _occurrences.record(record.key).delete(txn);
          }
        }
      }

      for (final record in taskRecords) {
        await _tasks.record(record.key).delete(txn);
      }
      for (final record in noteRecords) {
        await _notes.record(record.key).delete(txn);
      }
      for (final record in draftRecords) {
        await _noteDrafts.record(record.key).delete(txn);
      }
      for (final record in attachmentRecords) {
        await _attachments.record(record.key).delete(txn);
      }
      for (final record in linkRecords) {
        await _links.record(record.key).delete(txn);
      }
      for (final record in eventRecords) {
        await _events.record(record.key).delete(txn);
      }
      for (final record in placeRecords) {
        await _tripPlaces.record(record.key).delete(txn);
      }
      for (final record in folderRecords) {
        await _folders.record(record.key).delete(txn);
      }
      for (final record in tagRecords) {
        await _tags.record(record.key).delete(txn);
      }
      await _projects.record(projectId).delete(txn);
      return attachmentIds.toList(growable: false);
    });
  }

  @override
  Future<void> saveTripPlace(TripPlace place) async {
    if (place.name.trim().isEmpty) {
      throw ArgumentError('A place name is required.');
    }
    if (await _projects.record(place.projectId).get(database) == null) {
      throw StateError('The selected project no longer exists.');
    }
    await _tripPlaces.record(place.id).put(database, place.toMap());
  }

  @override
  Future<void> deleteTripPlace(String placeId) async {
    await database.transaction((txn) async {
      await _tripPlaces.record(placeId).delete(txn);
      await _removeTripItineraryEntriesFor(
        txn,
        TripItineraryContentType.place,
        placeId,
      );
    });
  }

  @override
  Future<void> saveTripItineraryEntry(TripItineraryEntry entry) async {
    if (!_validDate(entry.travelDate)) {
      throw ArgumentError('The itinerary date is invalid.');
    }
    final project = await _projects.record(entry.projectId).get(database);
    if (project == null) {
      throw StateError('The selected Trip project no longer exists.');
    }
    final sourceProjectId = await _itinerarySourceProjectId(
      database,
      entry.contentType,
      entry.contentId,
    );
    if (sourceProjectId != entry.projectId) {
      throw ArgumentError('Itinerary content must belong to this Trip.');
    }
    final duplicate = await _tripItinerary.find(
      database,
      finder: Finder(
        filter: Filter.and([
          Filter.equals('projectId', entry.projectId),
          Filter.equals('travelDate', entry.travelDate),
          Filter.equals('contentType', entry.contentType.name),
          Filter.equals('contentId', entry.contentId),
        ]),
      ),
    );
    if (duplicate.any((record) => record.key != entry.id)) {
      throw ArgumentError('This item is already on that itinerary day.');
    }
    await _tripItinerary.record(entry.id).put(database, entry.toMap());
  }

  @override
  Future<void> deleteTripItineraryEntry(String entryId) async {
    await _tripItinerary.record(entryId).delete(database);
  }

  Future<String?> _itinerarySourceProjectId(
    DatabaseClient client,
    TripItineraryContentType type,
    String id,
  ) async {
    final record = switch (type) {
      TripItineraryContentType.task => await _tasks.record(id).get(client),
      TripItineraryContentType.event => await _events.record(id).get(client),
      TripItineraryContentType.place =>
        await _tripPlaces.record(id).get(client),
      TripItineraryContentType.note => await _notes.record(id).get(client),
    };
    return record?['projectId'] as String?;
  }

  @override
  Future<void> saveFolder(ProjectFolder folder) async {
    if (folder.name.trim().isEmpty) {
      throw ArgumentError('A folder name is required.');
    }
    if (await _projects.record(folder.projectId).get(database) == null) {
      throw StateError('The selected project no longer exists.');
    }
    if (folder.parentFolderId != null) {
      final parent = await _folders
          .record(folder.parentFolderId!)
          .get(database);
      if (parent == null || parent['projectId'] != folder.projectId) {
        throw ArgumentError('A folder parent must belong to the same project.');
      }
      var ancestorId = folder.parentFolderId;
      while (ancestorId != null) {
        if (ancestorId == folder.id) {
          throw ArgumentError('A folder cannot be nested inside itself.');
        }
        final ancestor = await _folders.record(ancestorId).get(database);
        ancestorId = ancestor?['parentFolderId'] as String?;
      }
    }
    final siblings = await _folders.find(
      database,
      finder: Finder(
        filter: Filter.and([
          Filter.equals('projectId', folder.projectId),
          Filter.equals('parentFolderId', folder.parentFolderId),
        ]),
      ),
    );
    if (siblings.any(
      (record) =>
          record.key != folder.id &&
          (record.value['name'] as String).trim().toLowerCase() ==
              folder.name.trim().toLowerCase(),
    )) {
      throw ArgumentError('A folder with that name already exists here.');
    }
    await _folders.record(folder.id).put(database, folder.toMap());
  }

  @override
  Future<void> saveTag(ProjectTag tag) async {
    final name = tag.name.trim();
    if (name.isEmpty) throw ArgumentError('A tag name is required.');
    if (tag.projectId != null &&
        await _projects.record(tag.projectId!).get(database) == null) {
      throw StateError('The selected project no longer exists.');
    }
    final siblings = await _tags.find(
      database,
      finder: Finder(filter: Filter.equals('projectId', tag.projectId)),
    );
    if (siblings.any(
      (record) =>
          record.key != tag.id &&
          (record.value['name'] as String).trim().toLowerCase() ==
              name.toLowerCase(),
    )) {
      throw ArgumentError('A tag with that name already exists in this scope.');
    }
    await _tags.record(tag.id).put(database, tag.copyWith(name: name).toMap());
  }

  @override
  Future<void> deleteTag(String tagId) async {
    await database.transaction((txn) async {
      for (final store in [
        _tasks,
        _notes,
        _noteDrafts,
        _attachments,
        _links,
        _events,
      ]) {
        final records = await store.find(txn);
        for (final record in records) {
          final ids = (record.value['tagIds'] as List<Object?>? ?? const [])
              .whereType<String>()
              .where((id) => id != tagId)
              .toList();
          if (ids.length !=
              (record.value['tagIds'] as List<Object?>? ?? const []).length) {
            await store.record(record.key).update(txn, {'tagIds': ids});
          }
        }
      }
      await _tags.record(tagId).delete(txn);
    });
  }

  @override
  Future<void> mergeTags(String sourceTagId, String destinationTagId) async {
    if (sourceTagId == destinationTagId) return;
    await database.transaction((txn) async {
      final source = await _tags.record(sourceTagId).get(txn);
      final destination = await _tags.record(destinationTagId).get(txn);
      if (source == null || destination == null) {
        throw StateError('Both tags must exist before merging.');
      }
      if (source['projectId'] != destination['projectId']) {
        throw ArgumentError('Tags can only be merged within the same scope.');
      }
      for (final store in [
        _tasks,
        _notes,
        _noteDrafts,
        _attachments,
        _links,
        _events,
      ]) {
        final records = await store.find(txn);
        for (final record in records) {
          final ids = (record.value['tagIds'] as List<Object?>? ?? const [])
              .whereType<String>()
              .toList();
          if (!ids.contains(sourceTagId)) continue;
          final merged = <String>{
            for (final id in ids)
              if (id == sourceTagId) destinationTagId else id,
          }.toList();
          await store.record(record.key).update(txn, {'tagIds': merged});
        }
      }
      await _tags.record(sourceTagId).delete(txn);
    });
  }

  @override
  Future<void> saveRelationship(ItemRelationship relationship) async {
    final normalized = ItemRelationship.between(
      relationship.first,
      relationship.second,
      createdAt: relationship.createdAt,
    );
    await database.transaction((txn) => _putRelationship(txn, normalized));
  }

  Future<void> _putRelationship(
    DatabaseClient client,
    ItemRelationship relationship,
  ) async {
    for (final reference in [relationship.first, relationship.second]) {
      if (!await _referenceExists(client, reference)) {
        throw StateError('A related item no longer exists.');
      }
    }
    final record = _relationships.record(relationship.id);
    if (await record.get(client) == null) {
      await record.put(client, relationship.toMap());
    }
  }

  Future<void> _saveContent(
    RecordRef<String, Map<String, Object?>> record,
    Map<String, Object?> value, {
    required ContentReferenceType type,
    required ContentReference? linkTo,
  }) async {
    if (linkTo == null && type != ContentReferenceType.note) {
      await record.put(database, value);
      return;
    }
    await database.transaction((txn) async {
      await record.put(txn, value);
      if (type == ContentReferenceType.note) {
        await _noteDrafts.record(record.key).delete(txn);
      }
      if (linkTo != null) {
        await _putRelationship(
          txn,
          ItemRelationship.between(
            linkTo,
            ContentReference(type: type, id: record.key),
            createdAt: DateTime.now().toUtc(),
          ),
        );
      }
    });
  }

  @override
  Future<void> deleteRelationship(String relationshipId) async {
    await _relationships.record(relationshipId).delete(database);
  }

  Future<bool> _referenceExists(
    DatabaseClient client,
    ContentReference reference,
  ) async => switch (reference.type) {
    ContentReferenceType.task =>
      await _tasks.record(reference.id).get(client) != null,
    ContentReferenceType.note =>
      await _notes.record(reference.id).get(client) != null,
    ContentReferenceType.file =>
      await _attachments.record(reference.id).get(client) != null,
    ContentReferenceType.link =>
      await _links.record(reference.id).get(client) != null,
    ContentReferenceType.event =>
      await _events.record(reference.id).get(client) != null,
  };

  Future<List<ItemRelationship>> _removeRelationshipsFor(
    DatabaseClient client,
    Iterable<ContentReference> references,
  ) async {
    final targets = references.toSet();
    if (targets.isEmpty) return const [];
    final removed = <ItemRelationship>[];
    for (final record in await _relationships.find(client)) {
      final relationship = ItemRelationship.fromMap(record.key, record.value);
      if (!targets.contains(relationship.first) &&
          !targets.contains(relationship.second)) {
        continue;
      }
      removed.add(relationship);
      await _relationships.record(record.key).delete(client);
    }
    return removed;
  }

  Future<List<TripItineraryEntry>> _removeTripItineraryEntriesFor(
    DatabaseClient client,
    TripItineraryContentType type,
    String contentId,
  ) async {
    final removed = <TripItineraryEntry>[];
    for (final record in await _tripItinerary.find(client)) {
      final entry = TripItineraryEntry.fromMap(record.key, record.value);
      if (entry.contentType != type || entry.contentId != contentId) continue;
      removed.add(entry);
      await _tripItinerary.record(record.key).delete(client);
    }
    return removed;
  }

  Future<void> _validateTagAssignments(
    String? projectId,
    List<String> tagIds,
  ) async {
    for (final tagId in tagIds.toSet()) {
      final tag = await _tags.record(tagId).get(database);
      if (tag == null ||
          (tag['projectId'] != null && tag['projectId'] != projectId)) {
        throw ArgumentError('A tag must be global or belong to its project.');
      }
    }
  }

  @override
  Future<void> deleteFolder(
    String folderId, {
    required String? destinationFolderId,
  }) async {
    await database.transaction((txn) async {
      final record = await _folders.record(folderId).get(txn);
      if (record == null) return;
      final current = ProjectFolder.fromMap(folderId, record);
      if (destinationFolderId != null) {
        final destination = await _folders.record(destinationFolderId).get(txn);
        if (destination == null ||
            destination['projectId'] != current.projectId ||
            destinationFolderId == folderId) {
          throw ArgumentError('Choose a valid destination folder.');
        }
        var ancestorId = destination['parentFolderId'] as String?;
        while (ancestorId != null) {
          if (ancestorId == folderId) {
            throw ArgumentError(
              'Folder contents cannot be moved into a child.',
            );
          }
          final ancestor = await _folders.record(ancestorId).get(txn);
          ancestorId = ancestor?['parentFolderId'] as String?;
        }
      }
      final children = await _folders.find(
        txn,
        finder: Finder(filter: Filter.equals('parentFolderId', folderId)),
      );
      final destinationSiblings = await _folders.find(
        txn,
        finder: Finder(
          filter: Filter.and([
            Filter.equals('projectId', current.projectId),
            Filter.equals('parentFolderId', destinationFolderId),
          ]),
        ),
      );
      final destinationNames = destinationSiblings
          .where((candidate) => candidate.key != folderId)
          .map((candidate) => (candidate.value['name'] as String).toLowerCase())
          .toSet();
      if (children.any(
        (child) => destinationNames.contains(
          (child.value['name'] as String).toLowerCase(),
        ),
      )) {
        throw StateError('The destination has a folder with the same name.');
      }
      final now = DateTime.now().toUtc().toIso8601String();
      for (final child in children) {
        await _folders.record(child.key).update(txn, {
          'parentFolderId': destinationFolderId,
          'updatedAt': now,
        });
      }
      final tasks = await _tasks.find(
        txn,
        finder: Finder(filter: Filter.equals('folderId', folderId)),
      );
      for (final task in tasks) {
        await _tasks.record(task.key).update(txn, {
          'folderId': destinationFolderId,
          'updatedAt': now,
        });
      }
      for (final store in [
        _notes,
        _noteDrafts,
        _attachments,
        _links,
        _events,
      ]) {
        final records = await store.find(
          txn,
          finder: Finder(filter: Filter.equals('folderId', folderId)),
        );
        for (final item in records) {
          await store.record(item.key).update(txn, {
            'folderId': destinationFolderId,
            'updatedAt': now,
          });
        }
      }
      await _folders.record(folderId).delete(txn);
    });
  }

  Future<void> _validateFolderPlacement(
    String? projectId,
    String? folderId,
  ) async {
    if (folderId == null) return;
    if (projectId == null) {
      throw ArgumentError('Inbox items cannot be assigned to project folders.');
    }
    final folder = await _folders.record(folderId).get(database);
    if (folder == null || folder['projectId'] != projectId) {
      throw ArgumentError('The selected folder must belong to its project.');
    }
  }

  @override
  Future<void> saveNote(Note note, {ContentReference? linkTo}) async {
    if (note.title.isEmpty && note.attachmentIds.isEmpty) {
      throw ArgumentError('A note needs at least one non-empty line.');
    }
    if (note.projectId != null &&
        await _projects.record(note.projectId!).get(database) == null) {
      throw StateError('The selected project no longer exists.');
    }
    await _validateFolderPlacement(note.projectId, note.folderId);
    await _validateTagAssignments(note.projectId, note.tagIds);
    await _saveContent(
      _notes.record(note.id),
      note.toMap(),
      type: ContentReferenceType.note,
      linkTo: linkTo,
    );
  }

  @override
  Future<void> saveNoteDraft(NoteDraft draft) async {
    if (draft.projectId != null &&
        await _projects.record(draft.projectId!).get(database) == null) {
      throw StateError('The selected project no longer exists.');
    }
    await _validateFolderPlacement(draft.projectId, draft.folderId);
    await _validateTagAssignments(draft.projectId, draft.tagIds);
    await _noteDrafts.record(draft.id).put(database, draft.toMap());
  }

  @override
  Future<void> saveAttachment(
    StoredAttachment attachment, {
    ContentReference? linkTo,
  }) async {
    if (attachment.projectId != null &&
        await _projects.record(attachment.projectId!).get(database) == null) {
      throw StateError('The selected project no longer exists.');
    }
    await _validateFolderPlacement(attachment.projectId, attachment.folderId);
    await _validateTagAssignments(attachment.projectId, attachment.tagIds);
    await _saveContent(
      _attachments.record(attachment.id),
      attachment.toMap(),
      type: ContentReferenceType.file,
      linkTo: linkTo,
    );
  }

  @override
  Future<void> saveLink(SavedLink link, {ContentReference? linkTo}) async {
    final uri = Uri.tryParse(link.url);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw ArgumentError('A link needs a valid http or https URL.');
    }
    if (link.projectId != null &&
        await _projects.record(link.projectId!).get(database) == null) {
      throw StateError('The selected project no longer exists.');
    }
    await _validateFolderPlacement(link.projectId, link.folderId);
    await _validateTagAssignments(link.projectId, link.tagIds);
    await _saveContent(
      _links.record(link.id),
      link.toMap(),
      type: ContentReferenceType.link,
      linkTo: linkTo,
    );
  }

  @override
  Future<List<ItemRelationship>> deleteLink(String linkId) async {
    return database.transaction((txn) async {
      await _links.record(linkId).delete(txn);
      return _removeRelationshipsFor(txn, [
        ContentReference(type: ContentReferenceType.link, id: linkId),
      ]);
    });
  }

  @override
  Future<AttachmentReferences> deleteAttachment(String attachmentId) async {
    return database.transaction((txn) async {
      final noteRecords = await _notes.find(txn);
      final draftRecords = await _noteDrafts.find(txn);
      final affectedNotes = <Note>[];
      final affectedDrafts = <NoteDraft>[];
      final deletedNoteIds = <String>[];
      for (final record in noteRecords) {
        final note = Note.fromMap(record.key, record.value);
        if (!note.attachmentIds.contains(attachmentId)) continue;
        affectedNotes.add(note);
        final attachmentIds = note.attachmentIds
            .where((id) => id != attachmentId)
            .toList();
        final updated = note.copyWith(
          richContent: _removeFileEmbed(note.richContent, attachmentId),
          attachmentIds: attachmentIds,
          updatedAt: DateTime.now().toUtc(),
        );
        if (updated.title.isEmpty && attachmentIds.isEmpty) {
          await _notes.record(note.id).delete(txn);
          deletedNoteIds.add(note.id);
        } else {
          await _notes.record(note.id).put(txn, updated.toMap());
        }
      }
      for (final record in draftRecords) {
        final draft = NoteDraft.fromMap(record.key, record.value);
        if (!draft.attachmentIds.contains(attachmentId)) continue;
        affectedDrafts.add(draft);
        final attachmentIds = draft.attachmentIds
            .where((id) => id != attachmentId)
            .toList();
        final updated = draft.copyWith(
          richContent: _removeFileEmbed(draft.richContent, attachmentId),
          attachmentIds: attachmentIds,
          updatedAt: DateTime.now().toUtc(),
        );
        if (updated.content.trim().isEmpty && attachmentIds.isEmpty) {
          await _noteDrafts.record(draft.id).delete(txn);
        } else {
          await _noteDrafts.record(draft.id).put(txn, updated.toMap());
        }
      }
      await _attachments.record(attachmentId).delete(txn);
      final relationships = await _removeRelationshipsFor(txn, [
        ContentReference(type: ContentReferenceType.file, id: attachmentId),
        for (final noteId in deletedNoteIds)
          ContentReference(type: ContentReferenceType.note, id: noteId),
      ]);
      return AttachmentReferences(
        notes: affectedNotes,
        drafts: affectedDrafts,
        relationships: relationships,
      );
    });
  }

  @override
  Future<void> restoreAttachment(
    StoredAttachment attachment,
    AttachmentReferences references,
  ) async {
    await database.transaction((txn) async {
      await _attachments.record(attachment.id).put(txn, attachment.toMap());
      for (final note in references.notes) {
        await _notes.record(note.id).put(txn, note.toMap());
      }
      for (final draft in references.drafts) {
        await _noteDrafts.record(draft.id).put(txn, draft.toMap());
      }
      for (final relationship in references.relationships) {
        await _relationships
            .record(relationship.id)
            .put(txn, relationship.toMap());
      }
    });
  }

  @override
  Future<void> deleteNoteDraft(String noteId) async {
    await _noteDrafts.record(noteId).delete(database);
  }

  @override
  Future<List<ItemRelationship>> deleteNote(String noteId) async {
    return database.transaction((txn) async {
      await _notes.record(noteId).delete(txn);
      await _noteDrafts.record(noteId).delete(txn);
      final relationships = await _removeRelationshipsFor(txn, [
        ContentReference(type: ContentReferenceType.note, id: noteId),
      ]);
      await _removeTripItineraryEntriesFor(
        txn,
        TripItineraryContentType.note,
        noteId,
      );
      return relationships;
    });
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
    if (task.folderId != null) {
      final folder = await _folders.record(task.folderId!).get(database);
      if (folder == null || folder['projectId'] != task.projectId) {
        throw ArgumentError('A task folder must belong to its project.');
      }
    }
    await _validateTagAssignments(task.projectId, task.tagIds);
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
    if (task.reminderOffsetsMinutes.any(
      (offset) => offset < 0 || offset > 525600,
    )) {
      throw ArgumentError('Reminder offsets must be between 0 and 365 days.');
    }
    await database.transaction((txn) async {
      final record = _tasks.record(task.id);
      if (task.parentTaskId case final parentTaskId?) {
        final parent = await _tasks.record(parentTaskId).get(txn);
        if (parent == null || parent['parentTaskId'] != null) {
          throw ArgumentError('Subtasks can only be one level deep.');
        }
        if (parent['projectId'] != task.projectId) {
          throw ArgumentError('A subtask must stay with its parent.');
        }
        if (parent['folderId'] != task.folderId) {
          throw ArgumentError('A subtask must stay in its parent folder.');
        }
      } else {
        final previous = await record.get(txn);
        if (previous != null &&
            previous['projectId'] == task.projectId &&
            previous['folderId'] != task.folderId) {
          await _tasks.update(
            txn,
            {
              'folderId': task.folderId,
              'updatedAt': task.updatedAt.toUtc().toIso8601String(),
            },
            finder: Finder(
              filter: Filter.and([
                Filter.equals('parentTaskId', task.id),
                Filter.equals('projectId', task.projectId),
              ]),
            ),
          );
        }
      }
      await record.put(txn, task.toMap());
    });
  }

  @override
  Future<List<ItemRelationship>> deleteTask(String taskId) async {
    return database.transaction((txn) async {
      final subtasks = await _tasks.find(
        txn,
        finder: Finder(filter: Filter.equals('parentTaskId', taskId)),
      );
      final now = DateTime.now().toUtc().toIso8601String();
      for (final subtask in subtasks) {
        await _tasks.record(subtask.key).update(txn, {
          'parentTaskId': null,
          'updatedAt': now,
        });
      }
      await _tasks.record(taskId).delete(txn);
      final relationships = await _removeRelationshipsFor(txn, [
        ContentReference(type: ContentReferenceType.task, id: taskId),
      ]);
      final exceptions = await _occurrences.find(
        txn,
        finder: Finder(
          filter: Filter.and([
            Filter.equals('kind', RecurrenceItemKind.task.name),
            Filter.equals('seriesId', taskId),
          ]),
        ),
      );
      for (final exception in exceptions) {
        await _occurrences.record(exception.key).delete(txn);
      }
      await _removeTripItineraryEntriesFor(
        txn,
        TripItineraryContentType.task,
        taskId,
      );
      return relationships;
    });
  }

  @override
  Future<void> saveEvent(
    CalendarEvent event, {
    ContentReference? linkTo,
  }) async {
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
    await _validateFolderPlacement(event.projectId, event.folderId);
    await _validateTagAssignments(event.projectId, event.tagIds);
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
    if (event.reminderOffsetsMinutes.any(
      (offset) => offset < 0 || offset > 525600,
    )) {
      throw ArgumentError('Reminder offsets must be between 0 and 365 days.');
    }
    await _saveContent(
      _events.record(event.id),
      event.toMap(),
      type: ContentReferenceType.event,
      linkTo: linkTo,
    );
  }

  @override
  Future<List<ItemRelationship>> deleteEvent(String eventId) async {
    return database.transaction((txn) async {
      await _events.record(eventId).delete(txn);
      final relationships = await _removeRelationshipsFor(txn, [
        ContentReference(type: ContentReferenceType.event, id: eventId),
      ]);
      final exceptions = await _occurrences.find(
        txn,
        finder: Finder(
          filter: Filter.and([
            Filter.equals('kind', RecurrenceItemKind.event.name),
            Filter.equals('seriesId', eventId),
          ]),
        ),
      );
      for (final exception in exceptions) {
        await _occurrences.record(exception.key).delete(txn);
      }
      await _removeTripItineraryEntriesFor(
        txn,
        TripItineraryContentType.event,
        eventId,
      );
      return relationships;
    });
  }

  @override
  Future<void> saveOccurrence(RecurrenceOccurrence occurrence) async {
    final date = occurrence.occurrenceDate;
    if (!_validDate(date) ||
        (occurrence.dateOverride != null &&
            !_validDate(occurrence.dateOverride!))) {
      throw ArgumentError('Invalid recurrence occurrence date.');
    }
    if (occurrence.kind == RecurrenceItemKind.task) {
      final task = await _tasks.record(occurrence.seriesId).get(database);
      if (task == null || task['recurrenceRule'] == null) {
        throw StateError('The repeating task no longer exists.');
      }
    } else {
      final event = await _events.record(occurrence.seriesId).get(database);
      if (event == null || event['recurrenceRule'] == null) {
        throw StateError('The repeating event no longer exists.');
      }
      if (occurrence.taskStatus != null ||
          occurrence.completedAt != null ||
          occurrence.completionDate != null) {
        throw ArgumentError('Events do not have task completion states.');
      }
    }
    if (occurrence.completionDate != null &&
        !_validDate(occurrence.completionDate!)) {
      throw ArgumentError('Invalid occurrence completion date.');
    }
    if (occurrence.titleOverride != null &&
        occurrence.titleOverride!.trim().isEmpty) {
      throw ArgumentError('Occurrence title cannot be empty.');
    }
    await _occurrences.record(occurrence.id).put(database, occurrence.toMap());
  }

  @override
  Future<void> deleteOccurrence(RecurrenceOccurrence occurrence) async {
    await _occurrences.record(occurrence.id).delete(database);
  }

  bool _validDate(String value) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return false;
    final parsed = DateTime.tryParse(value);
    return parsed != null &&
        '${parsed.year.toString().padLeft(4, '0')}-'
                '${parsed.month.toString().padLeft(2, '0')}-'
                '${parsed.day.toString().padLeft(2, '0')}' ==
            value;
  }
}

String? _removeFileEmbed(String? richContent, String attachmentId) {
  if (richContent == null) return null;
  try {
    final delta = jsonDecode(richContent) as List<dynamic>;
    final filtered = delta.where((operation) {
      if (operation is! Map) return true;
      final insert = operation['insert'];
      return insert is! Map || insert['secondBrainFile'] != attachmentId;
    }).toList();
    return jsonEncode(filtered);
  } on Object {
    return null;
  }
}

String? _removeFileEmbeds(String? richContent, Set<String> attachmentIds) {
  var result = richContent;
  for (final attachmentId in attachmentIds) {
    result = _removeFileEmbed(result, attachmentId);
  }
  return result;
}
