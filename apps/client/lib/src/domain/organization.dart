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

enum TaskStatus { toDo, inProgress, done, skipped }

enum TaskPriority { none, low, medium, high }

/// A task belongs to one project or to Inbox when [projectId] is null.
class ProjectTask {
  const ProjectTask({
    required this.id,
    required this.projectId,
    this.parentTaskId,
    required this.title,
    required this.description,
    this.status = TaskStatus.toDo,
    this.priority = TaskPriority.none,
    this.dueDate,
    this.dueTime,
    required this.iconKey,
    required this.colorValue,
    required this.shade,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? projectId;
  final String? parentTaskId;
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;

  /// Gregorian calendar date in YYYY-MM-DD form, independent of display locale.
  final String? dueDate;

  /// Local wall-clock time in HH:mm form. Only valid together with [dueDate].
  final String? dueTime;
  final String iconKey;
  final int colorValue;
  final int shade;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isDone => status == TaskStatus.done;

  ProjectTask copyWith({
    Object? projectId = _unchanged,
    Object? parentTaskId = _unchanged,
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    Object? dueDate = _unchanged,
    Object? dueTime = _unchanged,
    String? iconKey,
    int? colorValue,
    int? shade,
    DateTime? updatedAt,
  }) => ProjectTask(
    id: id,
    projectId: identical(projectId, _unchanged)
        ? this.projectId
        : projectId as String?,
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
    iconKey: iconKey ?? this.iconKey,
    colorValue: colorValue ?? this.colorValue,
    shade: shade ?? this.shade,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    'projectId': projectId,
    'parentTaskId': parentTaskId,
    'title': title,
    'description': description,
    'status': status.name,
    'priority': priority.name,
    'dueDate': dueDate,
    'dueTime': dueTime,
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
        iconKey: map['iconKey'] as String? ?? 'project',
        colorValue: map['colorValue'] as int? ?? 0xFF3B82F6,
        shade: map['shade'] as int? ?? 3,
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );
}
