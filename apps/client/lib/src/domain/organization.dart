import 'recurrence.dart';

enum ProjectKind { general, trip, journal }

enum ProjectStage { idea, planned, inProgress, completed, cancelled }

const Object _unchanged = Object();

class Area {
  const Area({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.shade,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final int shade;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  Area copyWith({
    String? name,
    String? iconKey,
    int? colorValue,
    int? shade,
    int? order,
    DateTime? updatedAt,
  }) => Area(
    id: id,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    colorValue: colorValue ?? this.colorValue,
    shade: shade ?? this.shade,
    order: order ?? this.order,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'name': name,
    'iconKey': iconKey,
    'colorValue': colorValue,
    'shade': shade,
    'order': order,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory Area.fromMap(String id, Map<String, Object?> map) => Area(
    id: id,
    name: map['name'] as String,
    iconKey: map['iconKey'] as String? ?? 'person',
    colorValue: map['colorValue'] as int? ?? 0xFF3B82F6,
    shade: map['shade'] as int? ?? 3,
    order: map['order'] as int? ?? 0,
    createdAt: DateTime.parse(map['createdAt'] as String),
    updatedAt: DateTime.parse(map['updatedAt'] as String),
  );
}

class Project {
  const Project({
    required this.id,
    required this.name,
    required this.areaId,
    required this.kind,
    required this.stage,
    required this.dueDate,
    this.tripDestination,
    this.tripStartDate,
    this.tripEndDate,
    required this.iconKey,
    required this.colorValue,
    required this.shade,
    required this.order,
    this.tasksNewestFirst = false,
    required this.createdAt,
    required this.updatedAt,
    required this.archivedAt,
  });

  final String id;
  final String name;
  final String? areaId;
  final ProjectKind kind;
  final ProjectStage stage;

  /// A calendar date in YYYY-MM-DD form, independent of timezone and locale.
  final String? dueDate;

  /// Optional Trip-specific details, retained when the project type changes.
  final String? tripDestination;
  final String? tripStartDate;
  final String? tripEndDate;
  final String iconKey;
  final int colorValue;
  final int shade;
  final int order;
  final bool tasksNewestFirst;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? archivedAt;

  bool get isArchived => archivedAt != null;

  Project copyWith({
    String? name,
    Object? areaId = _unchanged,
    ProjectKind? kind,
    ProjectStage? stage,
    Object? dueDate = _unchanged,
    Object? tripDestination = _unchanged,
    Object? tripStartDate = _unchanged,
    Object? tripEndDate = _unchanged,
    String? iconKey,
    int? colorValue,
    int? shade,
    int? order,
    bool? tasksNewestFirst,
    DateTime? updatedAt,
    Object? archivedAt = _unchanged,
  }) => Project(
    id: id,
    name: name ?? this.name,
    areaId: identical(areaId, _unchanged) ? this.areaId : areaId as String?,
    kind: kind ?? this.kind,
    stage: stage ?? this.stage,
    dueDate: identical(dueDate, _unchanged) ? this.dueDate : dueDate as String?,
    tripDestination: identical(tripDestination, _unchanged)
        ? this.tripDestination
        : tripDestination as String?,
    tripStartDate: identical(tripStartDate, _unchanged)
        ? this.tripStartDate
        : tripStartDate as String?,
    tripEndDate: identical(tripEndDate, _unchanged)
        ? this.tripEndDate
        : tripEndDate as String?,
    iconKey: iconKey ?? this.iconKey,
    colorValue: colorValue ?? this.colorValue,
    shade: shade ?? this.shade,
    order: order ?? this.order,
    tasksNewestFirst: tasksNewestFirst ?? this.tasksNewestFirst,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    archivedAt: identical(archivedAt, _unchanged)
        ? this.archivedAt
        : archivedAt as DateTime?,
  );

  Map<String, Object?> toMap() => {
    'name': name,
    'areaId': areaId,
    'kind': kind.name,
    'stage': stage.name,
    'dueDate': dueDate,
    'tripDestination': tripDestination,
    'tripStartDate': tripStartDate,
    'tripEndDate': tripEndDate,
    'iconKey': iconKey,
    'colorValue': colorValue,
    'shade': shade,
    'order': order,
    'tasksNewestFirst': tasksNewestFirst,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'archivedAt': archivedAt?.toUtc().toIso8601String(),
  };

  factory Project.fromMap(String id, Map<String, Object?> map) => Project(
    id: id,
    name: map['name'] as String,
    areaId: map['areaId'] as String?,
    kind: ProjectKind.values.byName(map['kind'] as String? ?? 'general'),
    stage: ProjectStage.values.byName(map['stage'] as String? ?? 'planned'),
    dueDate: map['dueDate'] as String?,
    tripDestination: map['tripDestination'] as String?,
    tripStartDate: map['tripStartDate'] as String?,
    tripEndDate: map['tripEndDate'] as String?,
    iconKey: map['iconKey'] as String? ?? 'project',
    colorValue: map['colorValue'] as int? ?? 0xFF3B82F6,
    shade: map['shade'] as int? ?? 3,
    order: map['order'] as int? ?? 0,
    tasksNewestFirst: map['tasksNewestFirst'] as bool? ?? false,
    createdAt: DateTime.parse(map['createdAt'] as String),
    updatedAt: DateTime.parse(map['updatedAt'] as String),
    archivedAt: map['archivedAt'] == null
        ? null
        : DateTime.parse(map['archivedAt'] as String),
  );
}

class OrganizationSnapshot {
  const OrganizationSnapshot({
    required this.areas,
    required this.projects,
    this.folders = const [],
    this.tags = const [],
    this.tasks = const [],
    this.notes = const [],
    this.noteDrafts = const [],
    this.attachments = const [],
    this.links = const [],
    this.events = const [],
    this.occurrences = const [],
    this.relationships = const [],
    this.tripPlaces = const [],
    this.tripItineraryEntries = const [],
  });

  final List<Area> areas;
  final List<Project> projects;
  final List<ProjectFolder> folders;
  final List<ProjectTag> tags;
  final List<ProjectTask> tasks;
  final List<Note> notes;
  final List<NoteDraft> noteDrafts;
  final List<StoredAttachment> attachments;
  final List<SavedLink> links;
  final List<CalendarEvent> events;
  final List<RecurrenceOccurrence> occurrences;
  final List<ItemRelationship> relationships;
  final List<TripPlace> tripPlaces;
  final List<TripItineraryEntry> tripItineraryEntries;
}

class TripPlace {
  const TripPlace({
    required this.id,
    required this.projectId,
    required this.name,
    required this.address,
    required this.mapUrl,
    required this.latitude,
    required this.longitude,
    required this.notes,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String projectId;
  final String name;
  final String? address;
  final String? mapUrl;
  final double? latitude;
  final double? longitude;
  final String notes;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  TripPlace copyWith({
    String? name,
    Object? address = _unchanged,
    Object? mapUrl = _unchanged,
    Object? latitude = _unchanged,
    Object? longitude = _unchanged,
    String? notes,
    int? order,
    DateTime? updatedAt,
  }) => TripPlace(
    id: id,
    projectId: projectId,
    name: name ?? this.name,
    address: identical(address, _unchanged) ? this.address : address as String?,
    mapUrl: identical(mapUrl, _unchanged) ? this.mapUrl : mapUrl as String?,
    latitude: identical(latitude, _unchanged)
        ? this.latitude
        : latitude as double?,
    longitude: identical(longitude, _unchanged)
        ? this.longitude
        : longitude as double?,
    notes: notes ?? this.notes,
    order: order ?? this.order,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'name': name,
    'address': address,
    'mapUrl': mapUrl,
    'latitude': latitude,
    'longitude': longitude,
    'notes': notes,
    'order': order,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory TripPlace.fromMap(String id, Map<String, Object?> map) => TripPlace(
    id: id,
    projectId: map['projectId'] as String,
    name: map['name'] as String,
    address: map['address'] as String?,
    mapUrl: map['mapUrl'] as String?,
    latitude: (map['latitude'] as num?)?.toDouble(),
    longitude: (map['longitude'] as num?)?.toDouble(),
    notes: map['notes'] as String? ?? '',
    order: map['order'] as int? ?? 0,
    createdAt: DateTime.parse(map['createdAt'] as String),
    updatedAt: DateTime.parse(map['updatedAt'] as String),
  );
}

enum TripItineraryContentType { task, event, place, note }

class DeletedContentReferences {
  const DeletedContentReferences({
    this.relationships = const [],
    this.tripItineraryEntries = const [],
  });

  final List<ItemRelationship> relationships;
  final List<TripItineraryEntry> tripItineraryEntries;
}

/// A dated reference to existing project content, never a copied item.
class TripItineraryEntry {
  const TripItineraryEntry({
    required this.id,
    required this.projectId,
    required this.travelDate,
    required this.contentType,
    required this.contentId,
    required this.order,
    required this.createdAt,
  });

  final String id;
  final String projectId;
  final String travelDate;
  final TripItineraryContentType contentType;
  final String contentId;
  final int order;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'travelDate': travelDate,
    'contentType': contentType.name,
    'contentId': contentId,
    'order': order,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  factory TripItineraryEntry.fromMap(String id, Map<String, Object?> map) =>
      TripItineraryEntry(
        id: id,
        projectId: map['projectId'] as String,
        travelDate: map['travelDate'] as String,
        contentType: TripItineraryContentType.values.byName(
          map['contentType'] as String,
        ),
        contentId: map['contentId'] as String,
        order: map['order'] as int? ?? 0,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}

enum ContentReferenceType { task, note, file, link, event }

/// A stable reference to a saved content record, independent of its location.
class ContentReference {
  const ContentReference({required this.type, required this.id});

  final ContentReferenceType type;
  final String id;

  @override
  bool operator ==(Object other) =>
      other is ContentReference && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}

/// A symmetric relationship between two existing records.
class ItemRelationship {
  const ItemRelationship({
    required this.id,
    required this.first,
    required this.second,
    required this.createdAt,
  });

  final String id;
  final ContentReference first;
  final ContentReference second;
  final DateTime createdAt;

  bool connects(ContentReference reference) =>
      first == reference || second == reference;

  ContentReference? other(ContentReference reference) => first == reference
      ? second
      : second == reference
      ? first
      : null;

  static ItemRelationship between(
    ContentReference first,
    ContentReference second, {
    required DateTime createdAt,
  }) {
    if (first == second) {
      throw ArgumentError('An item cannot be related to itself.');
    }
    final firstKey = '${first.type.name}:${first.id}';
    final secondKey = '${second.type.name}:${second.id}';
    final left = firstKey.compareTo(secondKey) <= 0 ? first : second;
    final right = identical(left, first) ? second : first;
    final leftKey = '${left.type.name}:${left.id}';
    final rightKey = '${right.type.name}:${right.id}';
    return ItemRelationship(
      id: '$leftKey|$rightKey',
      first: left,
      second: right,
      createdAt: createdAt.toUtc(),
    );
  }

  Map<String, Object?> toMap() => {
    'firstType': first.type.name,
    'firstId': first.id,
    'secondType': second.type.name,
    'secondId': second.id,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  factory ItemRelationship.fromMap(String id, Map<String, Object?> map) =>
      ItemRelationship(
        id: id,
        first: ContentReference(
          type: ContentReferenceType.values.byName(map['firstType'] as String),
          id: map['firstId'] as String,
        ),
        second: ContentReference(
          type: ContentReferenceType.values.byName(map['secondType'] as String),
          id: map['secondId'] as String,
        ),
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}

enum TaskStatus { toDo, inProgress, done, skipped }

enum TaskPriority { none, low, medium, high }

/// A named, nestable group within one project.
class ProjectFolder {
  const ProjectFolder({
    required this.id,
    required this.projectId,
    required this.parentFolderId,
    required this.name,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String projectId;
  final String? parentFolderId;
  final String name;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProjectFolder copyWith({
    String? name,
    Object? parentFolderId = _unchanged,
    int? order,
    DateTime? updatedAt,
  }) => ProjectFolder(
    id: id,
    projectId: projectId,
    parentFolderId: identical(parentFolderId, _unchanged)
        ? this.parentFolderId
        : parentFolderId as String?,
    name: name ?? this.name,
    order: order ?? this.order,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'parentFolderId': parentFolderId,
    'name': name,
    'order': order,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory ProjectFolder.fromMap(String id, Map<String, Object?> map) =>
      ProjectFolder(
        id: id,
        projectId: map['projectId'] as String,
        parentFolderId: map['parentFolderId'] as String?,
        name: map['name'] as String,
        order: map['order'] as int? ?? 0,
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );
}

/// A project-scoped tag belongs to one project; a global tag has no project ID.
class ProjectTag {
  const ProjectTag({
    required this.id,
    required this.projectId,
    required this.name,
    required this.colorValue,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? projectId;
  final String name;
  final int colorValue;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isGlobal => projectId == null;

  ProjectTag copyWith({
    String? name,
    int? colorValue,
    int? order,
    DateTime? updatedAt,
  }) => ProjectTag(
    id: id,
    projectId: projectId,
    name: name ?? this.name,
    colorValue: colorValue ?? this.colorValue,
    order: order ?? this.order,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'name': name,
    'colorValue': colorValue,
    'order': order,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory ProjectTag.fromMap(String id, Map<String, Object?> map) => ProjectTag(
    id: id,
    projectId: map['projectId'] as String?,
    name: map['name'] as String,
    colorValue: map['colorValue'] as int? ?? 0xFFA855F7,
    order: map['order'] as int? ?? 0,
    createdAt: DateTime.parse(map['createdAt'] as String),
    updatedAt: DateTime.parse(map['updatedAt'] as String),
  );
}

class ProjectFolderDeletion {
  const ProjectFolderDeletion({
    required this.folder,
    required this.children,
    required this.tasks,
    required this.notes,
    required this.noteDrafts,
    required this.attachments,
    required this.links,
    required this.events,
  });

  final ProjectFolder folder;
  final List<ProjectFolder> children;
  final List<ProjectTask> tasks;
  final List<Note> notes;
  final List<NoteDraft> noteDrafts;
  final List<StoredAttachment> attachments;
  final List<SavedLink> links;
  final List<CalendarEvent> events;
}

/// A note belongs to one project or to Inbox when [projectId] is null.
/// [content] remains a plain-text projection for previews and search, while
/// [richContent] holds the editor's Quill Delta document when available.
class Note {
  const Note({
    required this.id,
    required this.projectId,
    this.folderId,
    this.tagIds = const [],
    required this.content,
    this.richContent,
    this.attachmentIds = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? projectId;
  final String? folderId;
  final List<String> tagIds;
  final String content;
  final String? richContent;
  final List<String> attachmentIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get title => content
      .split('\n')
      .map((line) => line.trim())
      .firstWhere((line) => line.isNotEmpty, orElse: () => '');

  String get preview => content.trim();

  Note copyWith({
    Object? projectId = _unchanged,
    Object? folderId = _unchanged,
    List<String>? tagIds,
    String? content,
    Object? richContent = _unchanged,
    List<String>? attachmentIds,
    DateTime? updatedAt,
  }) => Note(
    id: id,
    projectId: identical(projectId, _unchanged)
        ? this.projectId
        : projectId as String?,
    folderId: identical(folderId, _unchanged)
        ? this.folderId
        : folderId as String?,
    tagIds: tagIds ?? this.tagIds,
    content: content ?? this.content,
    richContent: identical(richContent, _unchanged)
        ? this.richContent
        : richContent as String?,
    attachmentIds: attachmentIds ?? this.attachmentIds,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'folderId': folderId,
    'tagIds': tagIds,
    'content': content,
    'richContent': richContent,
    'attachmentIds': attachmentIds,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory Note.fromMap(String id, Map<String, Object?> map) => Note(
    id: id,
    projectId: map['projectId'] as String?,
    folderId: map['folderId'] as String?,
    tagIds: (map['tagIds'] as List<Object?>? ?? const [])
        .whereType<String>()
        .toList(),
    content: map['content'] as String? ?? '',
    richContent: map['richContent'] as String?,
    attachmentIds: (map['attachmentIds'] as List<Object?>? ?? const [])
        .whereType<String>()
        .toList(),
    createdAt: DateTime.parse(map['createdAt'] as String),
    updatedAt: DateTime.parse(map['updatedAt'] as String),
  );
}

/// A separately persisted editor draft, keyed by the future/saved note ID.
class NoteDraft {
  const NoteDraft({
    required this.id,
    required this.projectId,
    this.folderId,
    this.tagIds = const [],
    required this.content,
    this.richContent,
    this.attachmentIds = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? projectId;
  final String? folderId;
  final List<String> tagIds;
  final String content;
  final String? richContent;
  final List<String> attachmentIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteDraft copyWith({
    Object? folderId = _unchanged,
    List<String>? tagIds,
    String? content,
    Object? richContent = _unchanged,
    List<String>? attachmentIds,
    DateTime? updatedAt,
  }) => NoteDraft(
    id: id,
    projectId: projectId,
    folderId: identical(folderId, _unchanged)
        ? this.folderId
        : folderId as String?,
    tagIds: tagIds ?? this.tagIds,
    content: content ?? this.content,
    richContent: identical(richContent, _unchanged)
        ? this.richContent
        : richContent as String?,
    attachmentIds: attachmentIds ?? this.attachmentIds,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'folderId': folderId,
    'tagIds': tagIds,
    'content': content,
    'richContent': richContent,
    'attachmentIds': attachmentIds,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory NoteDraft.fromMap(String id, Map<String, Object?> map) => NoteDraft(
    id: id,
    projectId: map['projectId'] as String?,
    folderId: map['folderId'] as String?,
    tagIds: (map['tagIds'] as List<Object?>? ?? const [])
        .whereType<String>()
        .toList(),
    content: map['content'] as String? ?? '',
    richContent: map['richContent'] as String?,
    attachmentIds: (map['attachmentIds'] as List<Object?>? ?? const [])
        .whereType<String>()
        .toList(),
    createdAt: DateTime.parse(map['createdAt'] as String),
    updatedAt: DateTime.parse(map['updatedAt'] as String),
  );
}

/// A file stored locally and exposed as a reusable attachment.
class StoredAttachment {
  const StoredAttachment({
    required this.id,
    required this.projectId,
    this.folderId,
    this.tagIds = const [],
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? projectId;
  final String? folderId;
  final List<String> tagIds;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final DateTime createdAt;
  final DateTime updatedAt;

  StoredAttachment copyWith({
    Object? projectId = _unchanged,
    Object? folderId = _unchanged,
    List<String>? tagIds,
    String? fileName,
    DateTime? updatedAt,
  }) => StoredAttachment(
    id: id,
    projectId: identical(projectId, _unchanged)
        ? this.projectId
        : projectId as String?,
    folderId: identical(folderId, _unchanged)
        ? this.folderId
        : folderId as String?,
    tagIds: tagIds ?? this.tagIds,
    fileName: fileName ?? this.fileName,
    mimeType: mimeType,
    sizeBytes: sizeBytes,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'folderId': folderId,
    'tagIds': tagIds,
    'fileName': fileName,
    'mimeType': mimeType,
    'sizeBytes': sizeBytes,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory StoredAttachment.fromMap(String id, Map<String, Object?> map) =>
      StoredAttachment(
        id: id,
        projectId: map['projectId'] as String?,
        folderId: map['folderId'] as String?,
        tagIds: (map['tagIds'] as List<Object?>? ?? const [])
            .whereType<String>()
            .toList(),
        fileName: map['fileName'] as String? ?? 'image',
        mimeType: map['mimeType'] as String? ?? 'application/octet-stream',
        sizeBytes: map['sizeBytes'] as int? ?? 0,
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );
}

/// A saved web address belongs to one project or to Inbox when [projectId] is null.
/// User-entered fields are kept separate from best-effort remote preview data.
class SavedLink {
  const SavedLink({
    required this.id,
    required this.projectId,
    this.folderId,
    this.tagIds = const [],
    required this.url,
    this.title,
    this.description,
    this.previewTitle,
    this.previewDescription,
    this.previewImageUrl,
    this.faviconUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? projectId;
  final String? folderId;
  final List<String> tagIds;
  final String url;
  final String? title;
  final String? description;
  final String? previewTitle;
  final String? previewDescription;
  final String? previewImageUrl;
  final String? faviconUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  Uri get uri => Uri.parse(url);
  String get host => uri.host;
  String get displayTitle =>
      _nonEmpty(title) ?? _nonEmpty(previewTitle) ?? host;
  String? get displayDescription =>
      _nonEmpty(description) ?? _nonEmpty(previewDescription);

  SavedLink copyWith({
    Object? projectId = _unchanged,
    Object? folderId = _unchanged,
    List<String>? tagIds,
    String? url,
    Object? title = _unchanged,
    Object? description = _unchanged,
    Object? previewTitle = _unchanged,
    Object? previewDescription = _unchanged,
    Object? previewImageUrl = _unchanged,
    Object? faviconUrl = _unchanged,
    DateTime? updatedAt,
  }) => SavedLink(
    id: id,
    projectId: identical(projectId, _unchanged)
        ? this.projectId
        : projectId as String?,
    folderId: identical(folderId, _unchanged)
        ? this.folderId
        : folderId as String?,
    tagIds: tagIds ?? this.tagIds,
    url: url ?? this.url,
    title: identical(title, _unchanged) ? this.title : title as String?,
    description: identical(description, _unchanged)
        ? this.description
        : description as String?,
    previewTitle: identical(previewTitle, _unchanged)
        ? this.previewTitle
        : previewTitle as String?,
    previewDescription: identical(previewDescription, _unchanged)
        ? this.previewDescription
        : previewDescription as String?,
    previewImageUrl: identical(previewImageUrl, _unchanged)
        ? this.previewImageUrl
        : previewImageUrl as String?,
    faviconUrl: identical(faviconUrl, _unchanged)
        ? this.faviconUrl
        : faviconUrl as String?,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'folderId': folderId,
    'tagIds': tagIds,
    'url': url,
    'title': title,
    'description': description,
    'previewTitle': previewTitle,
    'previewDescription': previewDescription,
    'previewImageUrl': previewImageUrl,
    'faviconUrl': faviconUrl,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory SavedLink.fromMap(String id, Map<String, Object?> map) => SavedLink(
    id: id,
    projectId: map['projectId'] as String?,
    folderId: map['folderId'] as String?,
    tagIds: (map['tagIds'] as List<Object?>? ?? const [])
        .whereType<String>()
        .toList(),
    url: map['url'] as String,
    title: map['title'] as String?,
    description: map['description'] as String?,
    previewTitle: map['previewTitle'] as String?,
    previewDescription: map['previewDescription'] as String?,
    previewImageUrl: map['previewImageUrl'] as String?,
    faviconUrl: map['faviconUrl'] as String?,
    createdAt: DateTime.parse(map['createdAt'] as String),
    updatedAt: DateTime.parse(map['updatedAt'] as String),
  );

  static String? _nonEmpty(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();
}

/// Note and draft records whose embed relationships were removed with a file.
class AttachmentReferences {
  const AttachmentReferences({
    this.notes = const [],
    this.drafts = const [],
    this.relationships = const [],
  });

  final List<Note> notes;
  final List<NoteDraft> drafts;
  final List<ItemRelationship> relationships;
}

/// A task belongs to one project or to Inbox when [projectId] is null.
class ProjectTask {
  const ProjectTask({
    required this.id,
    required this.projectId,
    this.folderId,
    this.tagIds = const [],
    this.parentTaskId,
    required this.title,
    required this.description,
    this.status = TaskStatus.toDo,
    this.priority = TaskPriority.none,
    this.dueDate,
    this.dueTime,
    this.recurrenceRule,
    this.reminderOffsetsMinutes = const [],
    this.order = 0,
    required this.iconKey,
    required this.colorValue,
    required this.shade,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? projectId;
  final String? folderId;
  final List<String> tagIds;
  final String? parentTaskId;
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;

  /// Gregorian calendar date in YYYY-MM-DD form, independent of display locale.
  final String? dueDate;

  /// Local wall-clock time in HH:mm form. Only valid together with [dueDate].
  final String? dueTime;
  final RecurrenceRule? recurrenceRule;

  /// Offsets in minutes before the due time. Zero means at the due time.
  final List<int> reminderOffsetsMinutes;
  final int order;
  final String iconKey;
  final int colorValue;
  final int shade;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isDone => status == TaskStatus.done;

  ProjectTask copyWith({
    Object? projectId = _unchanged,
    Object? folderId = _unchanged,
    List<String>? tagIds,
    Object? parentTaskId = _unchanged,
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    Object? dueDate = _unchanged,
    Object? dueTime = _unchanged,
    Object? recurrenceRule = _unchanged,
    List<int>? reminderOffsetsMinutes,
    int? order,
    String? iconKey,
    int? colorValue,
    int? shade,
    DateTime? updatedAt,
  }) => ProjectTask(
    id: id,
    projectId: identical(projectId, _unchanged)
        ? this.projectId
        : projectId as String?,
    folderId: identical(folderId, _unchanged)
        ? this.folderId
        : folderId as String?,
    tagIds: tagIds ?? this.tagIds,
    parentTaskId: identical(parentTaskId, _unchanged)
        ? this.parentTaskId
        : parentTaskId as String?,
    title: title ?? this.title,
    description: description ?? this.description,
    status: status ?? this.status,
    priority: priority ?? this.priority,
    dueDate: identical(dueDate, _unchanged) ? this.dueDate : dueDate as String?,
    dueTime: identical(dueTime, _unchanged)
        ? (identical(dueDate, _unchanged) || dueDate != null
              ? this.dueTime
              : null)
        : dueTime as String?,
    recurrenceRule: identical(recurrenceRule, _unchanged)
        ? this.recurrenceRule
        : recurrenceRule as RecurrenceRule?,
    reminderOffsetsMinutes:
        reminderOffsetsMinutes ?? this.reminderOffsetsMinutes,
    order: order ?? this.order,
    iconKey: iconKey ?? this.iconKey,
    colorValue: colorValue ?? this.colorValue,
    shade: shade ?? this.shade,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'folderId': folderId,
    'tagIds': tagIds,
    'parentTaskId': parentTaskId,
    'title': title,
    'description': description,
    'status': status.name,
    'priority': priority.name,
    'dueDate': dueDate,
    'dueTime': dueTime,
    'recurrenceRule': recurrenceRule?.toMap(),
    'reminderOffsetsMinutes': reminderOffsetsMinutes,
    'order': order,
    'iconKey': iconKey,
    'colorValue': colorValue,
    'shade': shade,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory ProjectTask.fromMap(String id, Map<String, Object?> map) =>
      ProjectTask(
        id: id,
        projectId: map['projectId'] as String?,
        folderId: map['folderId'] as String?,
        tagIds: (map['tagIds'] as List<Object?>? ?? const [])
            .whereType<String>()
            .toList(),
        parentTaskId: map['parentTaskId'] as String?,
        title: map['title'] as String,
        description: map['description'] as String? ?? '',
        status: TaskStatus.values.firstWhere(
          (value) => value.name == map['status'],
          orElse: () =>
              map['isDone'] == true ? TaskStatus.done : TaskStatus.toDo,
        ),
        priority: TaskPriority.values.firstWhere(
          (value) => value.name == map['priority'],
          orElse: () => TaskPriority.none,
        ),
        dueDate: map['dueDate'] as String?,
        dueTime: map['dueTime'] as String?,
        recurrenceRule: map['recurrenceRule'] is Map
            ? RecurrenceRule.fromMap(
                Map<String, Object?>.from(map['recurrenceRule'] as Map),
              )
            : null,
        reminderOffsetsMinutes:
            (map['reminderOffsetsMinutes'] as List?)
                ?.whereType<int>()
                .toList() ??
            const [],
        order: map['order'] as int? ?? 0,
        iconKey: map['iconKey'] as String? ?? 'project',
        colorValue: map['colorValue'] as int? ?? 0xFF3B82F6,
        shade: map['shade'] as int? ?? 3,
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );
}

/// A calendar event belongs to one project or to Inbox when [projectId] is null.
/// Dates are Gregorian YYYY-MM-DD values; times are local HH:mm wall-clock values.
class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.projectId,
    this.folderId,
    this.tagIds = const [],
    required this.title,
    required this.description,
    required this.allDay,
    required this.startDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    required this.timeZoneOffsetMinutes,
    this.recurrenceRule,
    this.reminderOffsetsMinutes = const [],
    required this.colorValue,
    required this.shade,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? projectId;
  final String? folderId;
  final List<String> tagIds;
  final String title;
  final String description;
  final bool allDay;
  final String startDate;
  final String endDate;
  final String? startTime;
  final String? endTime;
  final int timeZoneOffsetMinutes;
  final RecurrenceRule? recurrenceRule;

  /// Offsets in minutes before the event start. Zero means at the start.
  final List<int> reminderOffsetsMinutes;
  final int colorValue;
  final int shade;
  final DateTime createdAt;
  final DateTime updatedAt;

  CalendarEvent copyWith({
    Object? projectId = _unchanged,
    Object? folderId = _unchanged,
    List<String>? tagIds,
    String? title,
    String? description,
    bool? allDay,
    String? startDate,
    String? endDate,
    Object? startTime = _unchanged,
    Object? endTime = _unchanged,
    Object? recurrenceRule = _unchanged,
    List<int>? reminderOffsetsMinutes,
    int? timeZoneOffsetMinutes,
    int? colorValue,
    int? shade,
    DateTime? updatedAt,
  }) => CalendarEvent(
    id: id,
    projectId: identical(projectId, _unchanged)
        ? this.projectId
        : projectId as String?,
    folderId: identical(folderId, _unchanged)
        ? this.folderId
        : folderId as String?,
    tagIds: tagIds ?? this.tagIds,
    title: title ?? this.title,
    description: description ?? this.description,
    allDay: allDay ?? this.allDay,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    startTime: identical(startTime, _unchanged)
        ? this.startTime
        : startTime as String?,
    endTime: identical(endTime, _unchanged) ? this.endTime : endTime as String?,
    recurrenceRule: identical(recurrenceRule, _unchanged)
        ? this.recurrenceRule
        : recurrenceRule as RecurrenceRule?,
    reminderOffsetsMinutes:
        reminderOffsetsMinutes ?? this.reminderOffsetsMinutes,
    timeZoneOffsetMinutes: timeZoneOffsetMinutes ?? this.timeZoneOffsetMinutes,
    colorValue: colorValue ?? this.colorValue,
    shade: shade ?? this.shade,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'folderId': folderId,
    'tagIds': tagIds,
    'title': title,
    'description': description,
    'allDay': allDay,
    'startDate': startDate,
    'endDate': endDate,
    'startTime': startTime,
    'endTime': endTime,
    'timeZoneOffsetMinutes': timeZoneOffsetMinutes,
    'recurrenceRule': recurrenceRule?.toMap(),
    'reminderOffsetsMinutes': reminderOffsetsMinutes,
    'colorValue': colorValue,
    'shade': shade,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory CalendarEvent.fromMap(String id, Map<String, Object?> map) =>
      CalendarEvent(
        id: id,
        projectId: map['projectId'] as String?,
        folderId: map['folderId'] as String?,
        tagIds: (map['tagIds'] as List<Object?>? ?? const [])
            .whereType<String>()
            .toList(),
        title: map['title'] as String,
        description: map['description'] as String? ?? '',
        allDay: map['allDay'] as bool? ?? false,
        startDate: map['startDate'] as String,
        endDate: map['endDate'] as String,
        startTime: map['startTime'] as String?,
        endTime: map['endTime'] as String?,
        timeZoneOffsetMinutes: map['timeZoneOffsetMinutes'] as int? ?? 0,
        recurrenceRule: map['recurrenceRule'] is Map
            ? RecurrenceRule.fromMap(
                Map<String, Object?>.from(map['recurrenceRule'] as Map),
              )
            : null,
        reminderOffsetsMinutes:
            (map['reminderOffsetsMinutes'] as List?)
                ?.whereType<int>()
                .toList() ??
            const [],
        colorValue: map['colorValue'] as int? ?? 0xFF3B82F6,
        shade: map['shade'] as int? ?? 3,
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );
}

enum RecurrenceItemKind { task, event }

/// A durable exception or completion state for one occurrence in a series.
/// [occurrenceDate] is the original generated date and remains the stable key
/// even if [dateOverride] moves that occurrence to another day.
class RecurrenceOccurrence {
  const RecurrenceOccurrence({
    required this.kind,
    required this.seriesId,
    required this.occurrenceDate,
    this.taskStatus,
    this.dateOverride,
    this.titleOverride,
    this.completedAt,
    this.completionDate,
    this.isDeleted = false,
    required this.updatedAt,
  });

  final RecurrenceItemKind kind;
  final String seriesId;
  final String occurrenceDate;
  final TaskStatus? taskStatus;
  final String? dateOverride;
  final String? titleOverride;
  final DateTime? completedAt;
  final String? completionDate;
  final bool isDeleted;
  final DateTime updatedAt;

  String get id => '${kind.name}__${seriesId}__$occurrenceDate';

  RecurrenceOccurrence copyWith({
    Object? taskStatus = _unchanged,
    Object? dateOverride = _unchanged,
    Object? titleOverride = _unchanged,
    Object? completedAt = _unchanged,
    Object? completionDate = _unchanged,
    bool? isDeleted,
    DateTime? updatedAt,
  }) => RecurrenceOccurrence(
    kind: kind,
    seriesId: seriesId,
    occurrenceDate: occurrenceDate,
    taskStatus: identical(taskStatus, _unchanged)
        ? this.taskStatus
        : taskStatus as TaskStatus?,
    dateOverride: identical(dateOverride, _unchanged)
        ? this.dateOverride
        : dateOverride as String?,
    titleOverride: identical(titleOverride, _unchanged)
        ? this.titleOverride
        : titleOverride as String?,
    completedAt: identical(completedAt, _unchanged)
        ? this.completedAt
        : completedAt as DateTime?,
    completionDate: identical(completionDate, _unchanged)
        ? this.completionDate
        : completionDate as String?,
    isDeleted: isDeleted ?? this.isDeleted,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'kind': kind.name,
    'seriesId': seriesId,
    'occurrenceDate': occurrenceDate,
    'taskStatus': taskStatus?.name,
    'dateOverride': dateOverride,
    'titleOverride': titleOverride,
    'completedAt': completedAt?.toUtc().toIso8601String(),
    'completionDate': completionDate,
    'isDeleted': isDeleted,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory RecurrenceOccurrence.fromMap(Map<String, Object?> map) =>
      RecurrenceOccurrence(
        kind: RecurrenceItemKind.values.byName(map['kind'] as String),
        seriesId: map['seriesId'] as String,
        occurrenceDate: map['occurrenceDate'] as String,
        taskStatus: map['taskStatus'] == null
            ? null
            : TaskStatus.values.byName(map['taskStatus'] as String),
        dateOverride: map['dateOverride'] as String?,
        titleOverride: map['titleOverride'] as String?,
        completedAt: map['completedAt'] == null
            ? null
            : DateTime.parse(map['completedAt'] as String),
        completionDate: map['completionDate'] as String?,
        isDeleted: map['isDeleted'] as bool? ?? false,
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );
}
