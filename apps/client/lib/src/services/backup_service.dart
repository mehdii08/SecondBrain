import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../controllers/organization_controller.dart';
import '../controllers/settings_controller.dart';
import '../data/attachment_storage_contract.dart';
import '../data/local_database.dart';
import '../data/organization_repository.dart';
import '../domain/organization.dart';

const backupFormat = 'secondbrain-local-backup';
const backupFormatVersion = 6;

class BackupArchive {
  const BackupArchive({
    required this.bytes,
    required this.snapshot,
    required this.attachmentBytes,
    required this.languageCode,
    required this.calendarSystem,
    required this.themeMode,
    required this.textScale,
    required this.lastBackupAt,
    required this.exportedAt,
    required this.counts,
    required this.totalBytes,
    required this.formatVersion,
  });

  final Uint8List bytes;
  final OrganizationSnapshot snapshot;
  final Map<String, Uint8List> attachmentBytes;
  final String? languageCode;
  final String calendarSystem;
  final String themeMode;
  final double textScale;
  final DateTime? lastBackupAt;
  final DateTime exportedAt;
  final Map<String, int> counts;
  final int totalBytes;
  final int formatVersion;

  int get totalRecords => counts.values.fold(0, (sum, count) => sum + count);
}

class BackupService {
  BackupService({required this.organization, required this.settings});

  final OrganizationController organization;
  final SettingsController settings;

  Future<BackupArchive> createBackup() async {
    final snapshot = OrganizationSnapshot(
      areas: organization.areas,
      projects: organization.projects,
      folders: organization.folders,
      tags: organization.tags,
      tasks: organization.tasks,
      notes: organization.notes,
      noteDrafts: organization.noteDrafts,
      attachments: organization.attachments,
      links: organization.links,
      events: organization.events,
      occurrences: organization.occurrences,
      relationships: organization.relationships,
      tripPlaces: organization.tripPlaces,
      tripItineraryEntries: organization.tripItineraryEntries,
    );
    final attachmentBytes = <String, Uint8List>{};
    if (snapshot.attachments.isNotEmpty &&
        organization.attachmentStorage == null) {
      throw const BackupFormatException('Local file storage is unavailable.');
    }
    for (final attachment in snapshot.attachments) {
      final bytes = await organization.attachmentStorage!.get(attachment.id);
      if (bytes == null || bytes.length != attachment.sizeBytes) {
        throw BackupFormatException(
          'The stored file "${attachment.fileName}" is missing or incomplete.',
        );
      }
      attachmentBytes[attachment.id] = bytes;
    }
    return _encode(
      snapshot,
      attachmentBytes,
      languageCode: settings.languageCode,
      calendarSystem: settings.calendarSystem,
      themeMode: settings.themeMode,
      textScale: settings.textScale,
      lastBackupAt: settings.lastBackupAt,
      exportedAt: DateTime.now().toUtc(),
    );
  }

  static BackupArchive parseBackup(Uint8List bytes) {
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      final root = _asMap(decoded, 'backup');
      if (root['format'] != backupFormat) {
        throw const BackupFormatException('This is not a Second Brain backup.');
      }
      final version = root['formatVersion'];
      if (version is! int || version < 1 || version > backupFormatVersion) {
        throw BackupFormatException(
          'Backup format version $version is not supported.',
        );
      }
      final schemaVersion = root['appSchemaVersion'];
      if (schemaVersion is! int ||
          schemaVersion < 1 ||
          schemaVersion > localSchemaVersion) {
        throw const BackupFormatException(
          'This backup was created by a newer version of Second Brain.',
        );
      }
      final integrity = _asMap(root['integrity'], 'integrity');
      if (integrity['algorithm'] != 'SHA-256' ||
          integrity['sha256'] is! String) {
        throw const BackupFormatException(
          'The backup integrity data is invalid.',
        );
      }
      final payload = Map<String, Object?>.from(root)..remove('integrity');
      final actualDigest = sha256
          .convert(utf8.encode(_canonicalJson(payload)))
          .toString();
      if (actualDigest != integrity['sha256']) {
        throw const BackupFormatException(
          'The backup is damaged or has been changed.',
        );
      }

      final dateStorage = _asMap(root['dateStorage'], 'date storage');
      if (dateStorage['calendar'] != 'gregorian' ||
          dateStorage['timestamps'] != 'UTC' ||
          dateStorage['dateOnlyValues'] != 'YYYY-MM-DD' ||
          dateStorage['taskTimes'] != 'local HH:mm' ||
          dateStorage['eventTimes'] != 'local HH:mm with UTC offset minutes') {
        throw const BackupFormatException(
          'The backup uses unsupported date storage rules.',
        );
      }
      final preferences = _asMap(root['preferences'], 'preferences');
      final languageCode = preferences['languageCode'];
      if (languageCode != null &&
          languageCode != 'en' &&
          languageCode != 'fa') {
        throw const BackupFormatException(
          'The backup contains an unsupported language setting.',
        );
      }
      final calendarSystem = preferences['calendarSystem'] ?? 'gregorian';
      if (calendarSystem != 'gregorian' && calendarSystem != 'jalali') {
        throw const BackupFormatException(
          'The backup contains an unsupported calendar setting.',
        );
      }
      final themeMode = preferences['themeMode'] ?? 'system';
      if (themeMode != 'system' &&
          themeMode != 'light' &&
          themeMode != 'dark') {
        throw const BackupFormatException(
          'The backup contains an unsupported theme setting.',
        );
      }
      final rawTextScale = preferences['textScale'] ?? 1.0;
      if (rawTextScale is! num ||
          !const [1.0, 1.15, 1.3].contains(rawTextScale.toDouble())) {
        throw const BackupFormatException(
          'The backup contains an unsupported text-size setting.',
        );
      }
      final textScale = rawTextScale.toDouble();
      final exportedAt = DateTime.parse(root['exportedAt'] as String).toUtc();
      final lastBackupValue = preferences['lastBackupAt'];
      final lastBackupAt = switch (lastBackupValue) {
        null => null,
        String value when DateTime.tryParse(value) != null => DateTime.parse(
          value,
        ).toUtc(),
        _ => throw const BackupFormatException(
          'The backup timestamp preference is invalid.',
        ),
      };
      final rawRecords = _asMap(root['records'], 'records');
      final areas = _readRecords(rawRecords, 'areas', Area.fromMap);
      final projects = _readRecords(rawRecords, 'projects', Project.fromMap);
      final tripPlaces = version >= 5
          ? _readRecords(rawRecords, 'tripPlaces', TripPlace.fromMap)
          : <TripPlace>[];
      final tripItineraryEntries = version >= 6
          ? _readRecords(
              rawRecords,
              'tripItineraryEntries',
              TripItineraryEntry.fromMap,
            )
          : <TripItineraryEntry>[];
      final folders = _readRecords(
        rawRecords,
        'folders',
        ProjectFolder.fromMap,
      );
      final tags = _readRecords(rawRecords, 'tags', ProjectTag.fromMap);
      final tasks = _readRecords(rawRecords, 'tasks', ProjectTask.fromMap);
      final notes = _readRecords(rawRecords, 'notes', Note.fromMap);
      final noteDrafts = _readRecords(
        rawRecords,
        'noteDrafts',
        NoteDraft.fromMap,
      );
      final links = _readRecords(rawRecords, 'links', SavedLink.fromMap);
      final events = _readRecords(rawRecords, 'events', CalendarEvent.fromMap);
      final relationships = _readRecords(
        rawRecords,
        'relationships',
        ItemRelationship.fromMap,
      );
      final occurrences = <RecurrenceOccurrence>[];
      final occurrenceIds = <String>{};
      for (final record in _readRawRecords(rawRecords, 'occurrences')) {
        final occurrence = RecurrenceOccurrence.fromMap(record.value);
        if (record.id != occurrence.id || !occurrenceIds.add(occurrence.id)) {
          throw const BackupFormatException(
            'A recurring item record is invalid.',
          );
        }
        occurrences.add(occurrence);
      }

      final attachmentBytes = <String, Uint8List>{};
      final attachments = <StoredAttachment>[];
      for (final record in _readRawRecords(rawRecords, 'attachments')) {
        final metadata = _asMap(record.value['metadata'], 'file metadata');
        final attachment = StoredAttachment.fromMap(record.id, metadata);
        final encodedBytes = record.value['bytesBase64'];
        final expectedFileDigest = record.value['sha256'];
        if (encodedBytes is! String || expectedFileDigest is! String) {
          throw const BackupFormatException(
            'A file is missing its original bytes.',
          );
        }
        final fileBytes = base64Decode(encodedBytes);
        if (fileBytes.length != attachment.sizeBytes ||
            sha256.convert(fileBytes).toString() != expectedFileDigest) {
          throw BackupFormatException(
            'The stored bytes for "${attachment.fileName}" are invalid.',
          );
        }
        if (attachmentBytes.containsKey(attachment.id)) {
          throw const BackupFormatException(
            'The backup contains duplicate file IDs.',
          );
        }
        attachmentBytes[attachment.id] = fileBytes;
        attachments.add(attachment);
      }

      final snapshot = OrganizationSnapshot(
        areas: areas,
        projects: projects,
        folders: folders,
        tags: tags,
        tasks: tasks,
        notes: notes,
        noteDrafts: noteDrafts,
        attachments: attachments,
        links: links,
        events: events,
        occurrences: occurrences,
        relationships: relationships,
        tripPlaces: tripPlaces,
        tripItineraryEntries: tripItineraryEntries,
      );
      _validateSnapshot(snapshot);
      final counts = _counts(snapshot);
      if (version < 5) counts.remove('tripPlaces');
      if (version < 6) counts.remove('tripItineraryEntries');
      final storedCounts = _asMap(root['counts'], 'record counts');
      for (final entry in counts.entries) {
        if (storedCounts[entry.key] != entry.value) {
          throw const BackupFormatException(
            'The backup record counts are invalid.',
          );
        }
      }
      return BackupArchive(
        bytes: bytes,
        snapshot: snapshot,
        attachmentBytes: attachmentBytes,
        languageCode: languageCode as String?,
        calendarSystem: calendarSystem as String,
        themeMode: themeMode as String,
        textScale: textScale,
        lastBackupAt: lastBackupAt,
        exportedAt: exportedAt,
        counts: counts,
        totalBytes: attachmentBytes.values.fold(
          0,
          (sum, file) => sum + file.length,
        ),
        formatVersion: version,
      );
    } on BackupFormatException {
      rethrow;
    } catch (error) {
      throw BackupFormatException('The backup could not be validated: $error');
    }
  }

  Future<void> restoreBackup(
    BackupArchive archive, {
    required BackupArchive safetyCopy,
  }) async {
    final storage = organization.attachmentStorage;
    if ((archive.attachmentBytes.isNotEmpty ||
            safetyCopy.attachmentBytes.isNotEmpty) &&
        storage == null) {
      throw const BackupFormatException('Local file storage is unavailable.');
    }
    final repository = organization.repository;
    if (repository is! ReplaceableOrganizationRepository) {
      throw const BackupFormatException(
        'This data source does not support workspace restore.',
      );
    }
    if (repository is! RestoreJournalRepository) {
      throw const BackupFormatException(
        'This data source does not support interrupted-restore recovery.',
      );
    }
    try {
      await (repository as RestoreJournalRepository).saveRestoreJournal(
        safetyCopy.bytes,
      );
      if (storage != null) await storage.replaceAll(archive.attachmentBytes);
      await (repository as ReplaceableOrganizationRepository).replaceAll(
        archive.snapshot,
        languageCode: archive.languageCode,
        calendarSystem: archive.calendarSystem,
        themeMode: archive.themeMode,
        textScale: archive.textScale,
        lastBackupAt: DateTime.now().toUtc(),
      );
      await settings.initialize();
      await organization.refresh();
      await (repository as RestoreJournalRepository).clearRestoreJournal();
    } catch (error) {
      try {
        if (storage != null) {
          await storage.replaceAll(safetyCopy.attachmentBytes);
        }
        await (repository as ReplaceableOrganizationRepository).replaceAll(
          safetyCopy.snapshot,
          languageCode: safetyCopy.languageCode,
          calendarSystem: safetyCopy.calendarSystem,
          themeMode: safetyCopy.themeMode,
          textScale: safetyCopy.textScale,
          lastBackupAt: safetyCopy.lastBackupAt,
        );
        await settings.initialize();
        await organization.refresh();
        await (repository as RestoreJournalRepository).clearRestoreJournal();
      } catch (rollbackError) {
        throw BackupFormatException(
          'Restore failed and automatic recovery was incomplete. Use the saved safety copy. $rollbackError',
        );
      }
      throw BackupFormatException(
        'Restore failed; the previous workspace was recovered. $error',
      );
    }
  }

  static Future<void> recoverPendingRestore({
    required OrganizationRepository repository,
    required AttachmentStorage? attachmentStorage,
  }) async {
    if (repository is! RestoreJournalRepository) return;
    final journalRepository = repository as RestoreJournalRepository;
    final bytes = await journalRepository.loadRestoreJournal();
    if (bytes == null) return;
    final safetyCopy = parseBackup(bytes);
    if (safetyCopy.attachmentBytes.isNotEmpty && attachmentStorage == null) {
      throw const BackupFormatException(
        'A restore recovery needs local file storage, but it is unavailable.',
      );
    }
    if (attachmentStorage != null) {
      await attachmentStorage.replaceAll(safetyCopy.attachmentBytes);
    }
    final replaceable = repository;
    if (replaceable is! ReplaceableOrganizationRepository) {
      throw const BackupFormatException(
        'A restore recovery needs a replaceable local data source.',
      );
    }
    await (replaceable as ReplaceableOrganizationRepository).replaceAll(
      safetyCopy.snapshot,
      languageCode: safetyCopy.languageCode,
      calendarSystem: safetyCopy.calendarSystem,
      themeMode: safetyCopy.themeMode,
      textScale: safetyCopy.textScale,
      lastBackupAt: safetyCopy.lastBackupAt,
    );
    await journalRepository.clearRestoreJournal();
  }

  BackupArchive _encode(
    OrganizationSnapshot snapshot,
    Map<String, Uint8List> attachmentBytes, {
    required String? languageCode,
    required String calendarSystem,
    required String themeMode,
    required double textScale,
    required DateTime? lastBackupAt,
    required DateTime exportedAt,
  }) {
    final counts = _counts(snapshot);
    final payload = <String, Object?>{
      'format': backupFormat,
      'formatVersion': backupFormatVersion,
      'appSchemaVersion': localSchemaVersion,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'dateStorage': const {
        'calendar': 'gregorian',
        'timestamps': 'UTC',
        'dateOnlyValues': 'YYYY-MM-DD',
        'taskTimes': 'local HH:mm',
        'eventTimes': 'local HH:mm with UTC offset minutes',
      },
      'preferences': {
        'languageCode': languageCode,
        'calendarSystem': calendarSystem,
        'themeMode': themeMode,
        'textScale': textScale,
        'lastBackupAt': lastBackupAt?.toUtc().toIso8601String(),
      },
      'counts': counts,
      'records': {
        'areas': snapshot.areas
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'projects': snapshot.projects
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'tripPlaces': snapshot.tripPlaces
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'tripItineraryEntries': snapshot.tripItineraryEntries
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'folders': snapshot.folders
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'tags': snapshot.tags
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'tasks': snapshot.tasks
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'notes': snapshot.notes
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'noteDrafts': snapshot.noteDrafts
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'attachments': snapshot.attachments.map((item) {
          final bytes = attachmentBytes[item.id]!;
          return {
            'id': item.id,
            'metadata': item.toMap(),
            'bytesBase64': base64Encode(bytes),
            'sha256': sha256.convert(bytes).toString(),
          };
        }).toList(),
        'links': snapshot.links
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'events': snapshot.events
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'occurrences': snapshot.occurrences
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
        'relationships': snapshot.relationships
            .map((item) => _record(item.id, item.toMap()))
            .toList(),
      },
    };
    final digest = sha256
        .convert(utf8.encode(_canonicalJson(payload)))
        .toString();
    final document = <String, Object?>{
      ...payload,
      'integrity': {'algorithm': 'SHA-256', 'sha256': digest},
    };
    return BackupArchive(
      bytes: Uint8List.fromList(utf8.encode(jsonEncode(document))),
      snapshot: snapshot,
      attachmentBytes: attachmentBytes,
      languageCode: languageCode,
      calendarSystem: calendarSystem,
      themeMode: themeMode,
      textScale: textScale,
      lastBackupAt: lastBackupAt,
      exportedAt: exportedAt,
      counts: counts,
      totalBytes: attachmentBytes.values.fold(
        0,
        (sum, file) => sum + file.length,
      ),
      formatVersion: backupFormatVersion,
    );
  }

  static Map<String, Object?> _record(String id, Map<String, Object?> values) =>
      {'id': id, ...values};

  static Map<String, int> _counts(OrganizationSnapshot snapshot) => {
    'areas': snapshot.areas.length,
    'projects': snapshot.projects.length,
    'tripPlaces': snapshot.tripPlaces.length,
    'tripItineraryEntries': snapshot.tripItineraryEntries.length,
    'folders': snapshot.folders.length,
    'tags': snapshot.tags.length,
    'tasks': snapshot.tasks.length,
    'notes': snapshot.notes.length,
    'noteDrafts': snapshot.noteDrafts.length,
    'files': snapshot.attachments.length,
    'links': snapshot.links.length,
    'events': snapshot.events.length,
    'occurrences': snapshot.occurrences.length,
    'relationships': snapshot.relationships.length,
  };

  static List<T> _readRecords<T>(
    Map<String, Object?> records,
    String key,
    T Function(String id, Map<String, Object?> values) parse,
  ) {
    final items = <T>[];
    final ids = <String>{};
    for (final record in _readRawRecords(records, key)) {
      if (!ids.add(record.id)) {
        throw BackupFormatException('The backup contains duplicate $key IDs.');
      }
      items.add(parse(record.id, record.value));
    }
    return items;
  }

  static List<_RawBackupRecord> _readRawRecords(
    Map<String, Object?> records,
    String key,
  ) {
    final raw = records[key];
    if (raw is! List) {
      throw BackupFormatException('The backup is missing $key.');
    }
    return raw.map((entry) {
      final item = _asMap(entry, key);
      final id = item['id'];
      if (id is! String || id.isEmpty) {
        throw BackupFormatException('A $key record has no ID.');
      }
      item.remove('id');
      return _RawBackupRecord(id, item);
    }).toList();
  }

  static Map<String, Object?> _asMap(Object? value, String label) {
    if (value is! Map) {
      throw BackupFormatException('The $label data is invalid.');
    }
    return Map<String, Object?>.from(value);
  }

  static void _validateSnapshot(OrganizationSnapshot snapshot) {
    final areas = {for (final item in snapshot.areas) item.id: item};
    final projects = {for (final item in snapshot.projects) item.id: item};
    final tripPlaces = {for (final item in snapshot.tripPlaces) item.id: item};
    final itineraryEntries = {
      for (final item in snapshot.tripItineraryEntries) item.id: item,
    };
    final folders = {for (final item in snapshot.folders) item.id: item};
    final tags = {for (final item in snapshot.tags) item.id: item};
    final tasks = {for (final item in snapshot.tasks) item.id: item};
    final files = {for (final item in snapshot.attachments) item.id: item};
    final notes = {for (final item in snapshot.notes) item.id: item};
    final links = {for (final item in snapshot.links) item.id: item};
    final events = {for (final item in snapshot.events) item.id: item};
    if (areas.length != snapshot.areas.length ||
        projects.length != snapshot.projects.length ||
        tripPlaces.length != snapshot.tripPlaces.length ||
        itineraryEntries.length != snapshot.tripItineraryEntries.length ||
        folders.length != snapshot.folders.length ||
        tags.length != snapshot.tags.length ||
        tasks.length != snapshot.tasks.length ||
        files.length != snapshot.attachments.length ||
        notes.length != snapshot.notes.length ||
        links.length != snapshot.links.length ||
        events.length != snapshot.events.length) {
      throw const BackupFormatException(
        'The backup contains duplicate record IDs.',
      );
    }
    for (final project in snapshot.projects) {
      _validateDate(project.dueDate, 'project due date');
      _validateDate(project.tripStartDate, 'Trip start date');
      _validateDate(project.tripEndDate, 'Trip end date');
      if (project.tripStartDate != null &&
          project.tripEndDate != null &&
          project.tripEndDate!.compareTo(project.tripStartDate!) < 0) {
        throw const BackupFormatException('A Trip date range is invalid.');
      }
      if (project.areaId != null && !areas.containsKey(project.areaId)) {
        throw const BackupFormatException(
          'A project points to a missing area.',
        );
      }
    }
    for (final place in snapshot.tripPlaces) {
      if (!projects.containsKey(place.projectId) || place.name.trim().isEmpty) {
        throw const BackupFormatException(
          'A Trip place has no valid project or name.',
        );
      }
      if ((place.latitude == null) != (place.longitude == null) ||
          (place.latitude != null &&
              (place.latitude! < -90 || place.latitude! > 90)) ||
          (place.longitude != null &&
              (place.longitude! < -180 || place.longitude! > 180))) {
        throw const BackupFormatException(
          'A Trip place coordinate is invalid.',
        );
      }
      if (place.mapUrl != null) {
        final uri = Uri.tryParse(place.mapUrl!);
        if (uri == null ||
            !uri.hasAuthority ||
            (uri.scheme != 'https' && uri.scheme != 'http')) {
          throw const BackupFormatException('A Trip place map URL is invalid.');
        }
      }
    }
    final itineraryKeys = <String>{};
    for (final entry in snapshot.tripItineraryEntries) {
      final project = projects[entry.projectId];
      if (project == null) {
        throw const BackupFormatException(
          'A Trip itinerary entry points to a missing project.',
        );
      }
      _validateDate(entry.travelDate, 'Trip itinerary date');
      final sourceProjectId = switch (entry.contentType) {
        TripItineraryContentType.task => tasks[entry.contentId]?.projectId,
        TripItineraryContentType.event => events[entry.contentId]?.projectId,
        TripItineraryContentType.place =>
          tripPlaces[entry.contentId]?.projectId,
        TripItineraryContentType.note => notes[entry.contentId]?.projectId,
      };
      if (sourceProjectId != entry.projectId) {
        throw const BackupFormatException(
          'A Trip itinerary entry points to missing or unrelated content.',
        );
      }
      final key =
          '${entry.projectId}|${entry.travelDate}|'
          '${entry.contentType.name}|${entry.contentId}';
      if (!itineraryKeys.add(key)) {
        throw const BackupFormatException(
          'A Trip itinerary contains a duplicate item for one day.',
        );
      }
    }
    for (final folder in snapshot.folders) {
      if (!projects.containsKey(folder.projectId)) {
        throw const BackupFormatException(
          'A folder points to a missing project.',
        );
      }
      final parent = folder.parentFolderId;
      if (parent != null && folders[parent]?.projectId != folder.projectId) {
        throw const BackupFormatException(
          'A project folder has an invalid parent.',
        );
      }
      final seen = <String>{folder.id};
      var parentId = parent;
      while (parentId != null) {
        if (!seen.add(parentId)) {
          throw const BackupFormatException(
            'The backup contains a folder cycle.',
          );
        }
        parentId = folders[parentId]?.parentFolderId;
      }
    }
    for (final tag in snapshot.tags) {
      if (tag.projectId != null && !projects.containsKey(tag.projectId)) {
        throw const BackupFormatException('A tag points to a missing project.');
      }
    }

    void validatePlacement(
      String? projectId,
      String? folderId,
      List<String> tagIds,
    ) {
      final project = projectId == null ? null : projects[projectId];
      if (projectId != null && project == null) {
        throw const BackupFormatException(
          'An item points to a missing project.',
        );
      }
      if (folderId != null &&
          (project == null || folders[folderId]?.projectId != projectId)) {
        throw const BackupFormatException(
          'An item has an invalid project folder.',
        );
      }
      for (final tagId in tagIds) {
        final tag = tags[tagId];
        if (tag == null ||
            (tag.projectId != null && tag.projectId != projectId)) {
          throw const BackupFormatException(
            'An item has an invalid tag assignment.',
          );
        }
      }
    }

    for (final task in snapshot.tasks) {
      validatePlacement(task.projectId, task.folderId, task.tagIds);
      _validateDate(task.dueDate, 'task due date');
      _validateTime(task.dueTime, 'task due time');
      if (task.dueTime != null && task.dueDate == null) {
        throw const BackupFormatException(
          'A task has a time without a due date.',
        );
      }
      final parentTaskId = task.parentTaskId;
      if (parentTaskId != null &&
          (tasks[parentTaskId] == null ||
              tasks[parentTaskId]!.projectId != task.projectId)) {
        throw const BackupFormatException(
          'A sub-task has an invalid parent task.',
        );
      }
    }
    for (final note in snapshot.notes) {
      validatePlacement(note.projectId, note.folderId, note.tagIds);
      if (note.attachmentIds.any((id) => !files.containsKey(id))) {
        throw const BackupFormatException('A note refers to a missing file.');
      }
    }
    for (final draft in snapshot.noteDrafts) {
      validatePlacement(draft.projectId, draft.folderId, draft.tagIds);
      if (draft.attachmentIds.any((id) => !files.containsKey(id))) {
        throw const BackupFormatException(
          'A note draft refers to a missing file.',
        );
      }
    }
    for (final file in snapshot.attachments) {
      validatePlacement(file.projectId, file.folderId, file.tagIds);
    }
    for (final link in snapshot.links) {
      validatePlacement(link.projectId, link.folderId, link.tagIds);
      final uri = Uri.tryParse(link.url);
      if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
        throw const BackupFormatException('A saved link URL is invalid.');
      }
    }
    for (final event in snapshot.events) {
      validatePlacement(event.projectId, event.folderId, event.tagIds);
      _validateDate(event.startDate, 'event start date');
      _validateDate(event.endDate, 'event end date');
      _validateTime(event.startTime, 'event start time');
      _validateTime(event.endTime, 'event end time');
      if (event.endDate.compareTo(event.startDate) < 0 ||
          (event.endDate == event.startDate &&
              event.startTime != null &&
              event.endTime != null &&
              event.endTime!.compareTo(event.startTime!) <= 0) ||
          event.timeZoneOffsetMinutes.abs() > 14 * 60) {
        throw const BackupFormatException('An event schedule is invalid.');
      }
    }
    for (final occurrence in snapshot.occurrences) {
      _validateDate(occurrence.occurrenceDate, 'occurrence date');
      _validateDate(occurrence.dateOverride, 'occurrence override date');
      _validateDate(occurrence.completionDate, 'occurrence completion date');
      final hasSeries = occurrence.kind == RecurrenceItemKind.task
          ? tasks[occurrence.seriesId]?.recurrenceRule != null
          : events[occurrence.seriesId]?.recurrenceRule != null;
      if (!hasSeries) {
        throw const BackupFormatException(
          'A recurring occurrence has no series.',
        );
      }
    }
    bool hasEndpoint(ContentReference reference) => switch (reference.type) {
      ContentReferenceType.task => tasks.containsKey(reference.id),
      ContentReferenceType.note => notes.containsKey(reference.id),
      ContentReferenceType.file => files.containsKey(reference.id),
      ContentReferenceType.link => links.containsKey(reference.id),
      ContentReferenceType.event => events.containsKey(reference.id),
    };
    final relationshipIds = <String>{};
    for (final relationship in snapshot.relationships) {
      final canonical = ItemRelationship.between(
        relationship.first,
        relationship.second,
        createdAt: relationship.createdAt,
      );
      if (relationship.id != canonical.id ||
          relationship.first == relationship.second ||
          !hasEndpoint(relationship.first) ||
          !hasEndpoint(relationship.second) ||
          !relationshipIds.add(relationship.id)) {
        throw const BackupFormatException('A related-item link is invalid.');
      }
    }
  }

  static void _validateDate(String? value, String label) {
    if (value == null) return;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) throw BackupFormatException('A $label is invalid.');
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      throw BackupFormatException('A $label is invalid.');
    }
  }

  static void _validateTime(String? value, String label) {
    if (value == null) return;
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(value);
    if (match == null ||
        int.parse(match[1]!) > 23 ||
        int.parse(match[2]!) > 59) {
      throw BackupFormatException('A $label is invalid.');
    }
  }

  static String _canonicalJson(Object? value) {
    Object? canonicalize(Object? item) {
      if (item is Map) {
        final keys = item.keys.cast<String>().toList()..sort();
        return {for (final key in keys) key: canonicalize(item[key])};
      }
      if (item is List) return item.map(canonicalize).toList();
      return item;
    }

    return jsonEncode(canonicalize(value));
  }
}

class _RawBackupRecord {
  const _RawBackupRecord(this.id, this.value);

  final String id;
  final Map<String, Object?> value;
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}
