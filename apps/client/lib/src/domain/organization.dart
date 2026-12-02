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
    required this.iconKey,
    required this.colorValue,
    required this.shade,
    required this.order,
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
  final String iconKey;
  final int colorValue;
  final int shade;
  final int order;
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
    String? iconKey,
    int? colorValue,
    int? shade,
    int? order,
    DateTime? updatedAt,
    Object? archivedAt = _unchanged,
  }) => Project(
    id: id,
    name: name ?? this.name,
    areaId: identical(areaId, _unchanged) ? this.areaId : areaId as String?,
    kind: kind ?? this.kind,
    stage: stage ?? this.stage,
    dueDate: identical(dueDate, _unchanged) ? this.dueDate : dueDate as String?,
    iconKey: iconKey ?? this.iconKey,
    colorValue: colorValue ?? this.colorValue,
    shade: shade ?? this.shade,
    order: order ?? this.order,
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
    'iconKey': iconKey,
    'colorValue': colorValue,
    'shade': shade,
    'order': order,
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
    iconKey: map['iconKey'] as String? ?? 'project',
    colorValue: map['colorValue'] as int? ?? 0xFF3B82F6,
    shade: map['shade'] as int? ?? 3,
    order: map['order'] as int? ?? 0,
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
    this.tasks = const [],
  });

  final List<Area> areas;
  final List<Project> projects;
  final List<ProjectTask> tasks;
}

/// A locally stored task. Further scheduling and organization fields are added
/// with the task milestone.
class ProjectTask {
  const ProjectTask({
    required this.id,
    required this.projectId,
    required this.title,
    required this.description,
    required this.isDone,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String projectId;
  final String title;
  final String description;
  final bool isDone;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProjectTask copyWith({bool? isDone, DateTime? updatedAt}) => ProjectTask(
    id: id,
    projectId: projectId,
    title: title,
    description: description,
    isDone: isDone ?? this.isDone,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'title': title,
    'description': description,
    'isDone': isDone,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory ProjectTask.fromMap(String id, Map<String, Object?> map) =>
      ProjectTask(
        id: id,
        projectId: map['projectId'] as String,
        title: map['title'] as String,
        description: map['description'] as String? ?? '',
        isDone: map['isDone'] as bool? ?? false,
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );
}
