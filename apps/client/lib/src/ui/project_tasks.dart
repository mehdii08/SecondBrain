import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import '../domain/recurrence.dart';
import '../domain/recurrence_projection.dart';
import 'design.dart';
import 'date_presentation.dart';
import 'event_editor.dart';
import 'files_page.dart' show openAttachmentPreview;
import 'folders_page.dart';
import 'links_page.dart' show showLinkEditor;
import 'notes_page.dart' show showNoteEditor;
import 'recurrence_editor.dart';
import 'reminder_picker.dart';
import 'related_content_page.dart';
import 'tags_page.dart';

class ProjectTasksView extends StatelessWidget {
  const ProjectTasksView({
    super.key,
    required this.tasks,
    required this.recurringOccurrences,
    required this.newestFirst,
    required this.onAdd,
    required this.onToggle,
    required this.onOpen,
    this.folders = const [],
    this.tags = const [],
    this.header,
    this.collapsedFolderIds = const {},
    this.onToggleFolder,
    this.onReorderTasks,
  });

  final List<ProjectTask> tasks;
  final Map<String, TaskOccurrenceProjection> recurringOccurrences;
  final bool newestFirst;
  final ValueChanged<String?> onAdd;
  final ValueChanged<ProjectTaskRow> onToggle;
  final ValueChanged<ProjectTaskRow> onOpen;
  final List<ProjectFolder> folders;
  final List<ProjectTag> tags;
  final Widget? header;
  final Set<String> collapsedFolderIds;
  final ValueChanged<String>? onToggleFolder;
  final ValueChanged<List<ProjectTask>>? onReorderTasks;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final sorted =
        tasks
            .map(
              (task) => ProjectTaskRow(
                task: task,
                occurrence: recurringOccurrences[task.id],
              ),
            )
            .toList()
          ..sort(
            (a, b) => newestFirst
                ? b.task.createdAt.compareTo(a.task.createdAt)
                : a.task.order != b.task.order
                ? a.task.order.compareTo(b.task.order)
                : a.task.createdAt.compareTo(b.task.createdAt),
          );
    final orderedFolders = orderedProjectFolders(folders);
    final folderIds = {for (final (folder, _) in orderedFolders) folder.id};
    final rowsByFolder = <String?, List<ProjectTaskRow>>{};
    for (final row in sorted) {
      final folderId = row.task.folderId;
      final groupId = folderIds.contains(folderId) ? folderId : null;
      rowsByFolder.putIfAbsent(groupId, () => []).add(row);
    }
    return SafeArea(
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 22, 10, 24),
        children: [
          ?header,
          _taskGroup(
            context,
            strings,
            rows: rowsByFolder[null] ?? const [],
            hasFolders: orderedFolders.isNotEmpty,
          ),
          for (final (folder, depth) in orderedFolders)
            Padding(
              key: ValueKey(folder.id),
              padding: EdgeInsetsDirectional.only(
                top: 12,
                start: 12.0 * depth.clamp(0, 4),
              ),
              child: _taskGroup(
                context,
                strings,
                rows: rowsByFolder[folder.id] ?? const [],
                folder: folder,
                hasFolders: true,
              ),
            ),
        ],
      ),
    );
  }

  Widget _taskGroup(
    BuildContext context,
    AppLocalizations strings, {
    required List<ProjectTaskRow> rows,
    required bool hasFolders,
    ProjectFolder? folder,
  }) {
    final title = folder?.name ?? strings.tasks;
    final headingIcon = folder == null ? null : Icons.folder_outlined;
    final expanded = folder == null || !collapsedFolderIds.contains(folder.id);
    void toggleFolder() {
      if (folder != null) onToggleFolder?.call(folder.id);
    }

    void addTask() => onAdd(folder?.id);

    if (rows.isEmpty) {
      return ContentEmptyState(
        kind: ContentKind.task,
        title: hasFolders ? title : null,
        headingIcon: headingIcon,
        message: folder != null
            ? strings.noTasksInFolder
            : hasFolders
            ? strings.noUnsortedTasks
            : strings.noTasksInProject,
        actionLabel: strings.newTask,
        onAdd: addTask,
        expanded: expanded,
        onToggle: folder == null ? null : toggleFolder,
      );
    }

    return ContentGroup(
      kind: ContentKind.task,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContentGroupHeading(
            kind: ContentKind.task,
            title: title,
            count: rows.length,
            addLabel: strings.newTask,
            onAdd: addTask,
            icon: headingIcon,
            expanded: expanded,
            onToggle: folder == null ? null : toggleFolder,
          ),
          if (expanded)
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: rows.length,
              onReorderItem: onReorderTasks == null
                  ? (_, _) {}
                  : (oldIndex, newIndex) {
                      final reordered = rows.map((row) => row.task).toList();
                      final task = reordered.removeAt(oldIndex);
                      reordered.insert(newIndex, task);
                      onReorderTasks!(reordered);
                    },
              itemBuilder: (context, index) {
                final row = rows[index];
                return Padding(
                  key: ValueKey(row.task.id),
                  padding: EdgeInsets.only(top: index == 0 ? 0 : 7),
                  child: Material(
                    color: appSurfaceColor(context),
                    borderRadius: BorderRadius.circular(22),
                    child: ListTile(
                      onTap: () => onOpen(row),
                      leading: Checkbox(
                        value: row.displayTask.isDone,
                        onChanged: (_) => onToggle(row),
                      ),
                      trailing: onReorderTasks == null
                          ? null
                          : ReorderableDragStartListener(
                              index: index,
                              child: Icon(
                                Icons.drag_handle,
                                color: appMutedText(context),
                              ),
                            ),
                      title: Text(
                        row.displayTask.title,
                        softWrap: true,
                        style: TextStyle(
                          decoration: row.displayTask.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: row.task.description.isEmpty
                          ? _TaskMetadata(
                              task: row.displayTask,
                              folderName: _folderName(row.task.folderId),
                              tagNames: _tagNames(row.task.tagIds),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  row.task.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                _TaskMetadata(
                                  task: row.displayTask,
                                  folderName: _folderName(row.task.folderId),
                                  tagNames: _tagNames(row.task.tagIds),
                                ),
                              ],
                            ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  String? _folderName(String? folderId) =>
      folders.where((folder) => folder.id == folderId).firstOrNull?.name;

  List<String> _tagNames(List<String> tagIds) => [
    for (final tag in tags)
      if (tagIds.contains(tag.id)) tag.name,
  ];
}

class ProjectTaskRow {
  const ProjectTaskRow({required this.task, this.occurrence});

  final ProjectTask task;
  final TaskOccurrenceProjection? occurrence;

  ProjectTask get displayTask {
    final current = occurrence;
    if (current == null) return task;
    return task.copyWith(
      title: current.title,
      dueDate: current.date,
      status: current.status,
    );
  }
}

class TaskCaptureSheet extends StatefulWidget {
  const TaskCaptureSheet({
    super.key,
    required this.projectId,
    required this.organization,
    this.task,
    this.occurrence,
    this.parentTaskId,
    this.initialFolderId,
  });

  final String? projectId;
  final OrganizationController organization;
  final ProjectTask? task;
  final TaskOccurrenceProjection? occurrence;
  final String? parentTaskId;
  final String? initialFolderId;

  @override
  State<TaskCaptureSheet> createState() => _TaskCaptureSheetState();
}

class _TaskCaptureSheetState extends State<TaskCaptureSheet> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  ProjectTask? createdTask;
  bool saving = false;
  bool showTitleError = false;
  late TaskStatus status;
  late TaskPriority priority;
  String? dueDate;
  String? dueTime;
  String? folderId;
  List<String> tagIds = const [];
  RecurrenceRule? recurrenceRule;
  List<int> reminderOffsetsMinutes = const [];

  ProjectTask? get currentTask => createdTask ?? widget.task;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    titleController.text = widget.occurrence?.title ?? task?.title ?? '';
    descriptionController.text = task?.description ?? '';
    status = widget.occurrence?.status ?? task?.status ?? TaskStatus.toDo;
    priority = task?.priority ?? TaskPriority.none;
    dueDate = widget.occurrence?.date ?? task?.dueDate;
    dueTime = task?.dueTime;
    folderId = task?.folderId ?? widget.initialFolderId;
    tagIds = List.of(task?.tagIds ?? const []);
    recurrenceRule = task?.recurrenceRule;
    reminderOffsetsMinutes = List.of(task?.reminderOffsetsMinutes ?? const []);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> save({bool continueEditing = false}) async {
    if (titleController.text.trim().isEmpty) {
      setState(() => showTitleError = true);
      return;
    }
    setState(() => saving = true);
    try {
      final current = currentTask;
      if (current == null) {
        final created = await widget.organization.createTask(
          projectId: widget.projectId,
          folderId: folderId,
          tagIds: tagIds,
          title: titleController.text,
          description: descriptionController.text,
          status: status,
          priority: priority,
          dueDate: dueDate,
          dueTime: dueTime,
          parentTaskId: widget.parentTaskId,
          recurrenceRule: recurrenceRule,
          reminderOffsetsMinutes: reminderOffsetsMinutes,
        );
        if (continueEditing && mounted) {
          setState(() {
            createdTask = created;
            saving = false;
          });
          return;
        }
      } else if (widget.occurrence != null) {
        await widget.organization.saveTaskOccurrenceEdits(
          widget.occurrence!,
          title: titleController.text,
          date: dueDate!,
        );
      } else {
        await widget.organization.updateTask(
          current.copyWith(
            title: titleController.text.trim(),
            description: descriptionController.text.trim(),
            status: status,
            priority: priority,
            folderId: folderId,
            tagIds: tagIds,
            dueDate: dueDate,
            dueTime: dueTime,
            recurrenceRule: recurrenceRule,
            reminderOffsetsMinutes: reminderOffsetsMinutes,
          ),
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showReplacingSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
        );
      }
    }
  }

  Future<void> openRelatedItem(ContentReference reference) async {
    switch (reference.type) {
      case ContentReferenceType.task:
        final task = widget.organization.tasks
            .where((item) => item.id == reference.id)
            .firstOrNull;
        if (task == null || !mounted) return;
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          constraints: const BoxConstraints(maxWidth: 430),
          backgroundColor: appPageColor(context),
          builder: (_) => TaskCaptureSheet(
            projectId: task.projectId,
            task: task,
            organization: widget.organization,
          ),
        );
      case ContentReferenceType.note:
        final note = widget.organization.notes
            .where((item) => item.id == reference.id)
            .firstOrNull;
        if (note != null) {
          await showNoteEditor(context, widget.organization, note: note);
        }
      case ContentReferenceType.file:
        final file = widget.organization.attachments
            .where((item) => item.id == reference.id)
            .firstOrNull;
        if (file != null) {
          await openAttachmentPreview(context, file, widget.organization);
        }
      case ContentReferenceType.link:
        final link = widget.organization.links
            .where((item) => item.id == reference.id)
            .firstOrNull;
        if (link != null) {
          await showLinkEditor(context, widget.organization, link: link);
        }
      case ContentReferenceType.event:
        final event = widget.organization.events
            .where((item) => item.id == reference.id)
            .firstOrNull;
        if (event != null) {
          await showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            constraints: const BoxConstraints(maxWidth: 430),
            backgroundColor: appPageColor(context),
            builder: (_) => EventEditorSheet(
              organization: widget.organization,
              event: event,
            ),
          );
        }
    }
  }

  Future<void> _chooseFolder(String projectId) async {
    final choice = await showProjectFolderPicker(
      context,
      widget.organization,
      projectId: projectId,
      selectedFolderId: folderId,
    );
    if (choice != null && mounted) {
      setState(() => folderId = choice.folderId);
    }
  }

  Widget? _folderRow(AppLocalizations strings) {
    final task = currentTask;
    final projectId = task == null ? widget.projectId : task.projectId;
    if (projectId == null && task == null) return null;

    final parentTaskId = widget.parentTaskId ?? task?.parentTaskId;
    final canChoose =
        projectId != null && parentTaskId == null && widget.occurrence == null;
    final String detail;
    if (projectId == null) {
      detail = strings.taskFolderInboxHint;
    } else {
      final parent = widget.organization.tasks
          .where((item) => item.id == parentTaskId)
          .firstOrNull;
      final currentFolderId = parent == null ? folderId : parent.folderId;
      final folderName =
          widget.organization.folders
              .where(
                (folder) =>
                    folder.id == currentFolderId &&
                    folder.projectId == projectId,
              )
              .firstOrNull
              ?.name ??
          strings.unsorted;
      detail = parentTaskId != null
          ? strings.taskFolderInherited(folderName)
          : widget.occurrence != null
          ? strings.taskFolderSeries(folderName)
          : folderName;
    }
    return Card(
      margin: const EdgeInsetsDirectional.only(top: 12, bottom: 4),
      color: appSurfaceColor(context),
      child: ListTile(
        leading: const Icon(Icons.folder_outlined),
        title: Text(strings.folder),
        subtitle: Text(detail),
        trailing: canChoose ? const Icon(Icons.chevron_right) : null,
        onTap: canChoose && !saving ? () => _chooseFolder(projectId) : null,
      ),
    );
  }

  Future<void> deleteCurrentTask() async {
    final task = currentTask;
    if (task == null || saving) return;
    final strings = AppLocalizations.of(context);
    var scope = RecurrenceEditScope.series;
    if (task.recurrenceRule != null) {
      final selected = await showRecurrenceScopePicker(
        context,
        deleting: true,
        canChooseOccurrence: widget.occurrence != null,
      );
      if (selected == null || !mounted) return;
      scope = selected;
    }
    final message = scope == RecurrenceEditScope.occurrence
        ? strings.deleteOccurrenceConfirmation(task.title)
        : task.recurrenceRule != null
        ? strings.deleteSeriesConfirmation(task.title)
        : strings.deleteItemConfirmation(task.title);
    if (!await showDeleteConfirmation(context, message: message) || !mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final organization = widget.organization;
    final previousOccurrence = widget.occurrence?.exception;
    setState(() => saving = true);
    try {
      if (scope == RecurrenceEditScope.occurrence &&
          widget.occurrence != null) {
        final deleted = await organization.deleteTaskOccurrence(
          widget.occurrence!,
        );
        if (mounted) Navigator.pop(context);
        messenger.showReplacingSnackBar(
          SnackBar(
            content: Text(strings.itemDeleted),
            action: SnackBarAction(
              label: strings.undo,
              onPressed: () => organization.restoreOccurrence(
                deleted: deleted,
                previous: previousOccurrence,
              ),
            ),
          ),
        );
      } else {
        final subtasks = organization.tasks
            .where((item) => item.parentTaskId == task.id)
            .toList();
        final exceptions = organization.occurrences
            .where(
              (item) =>
                  item.kind == RecurrenceItemKind.task &&
                  item.seriesId == task.id,
            )
            .toList();
        final references = await organization.deleteTaskSeries(task);
        if (mounted) Navigator.pop(context);
        messenger.showReplacingSnackBar(
          SnackBar(
            content: Text(strings.itemDeleted),
            action: SnackBarAction(
              label: strings.undo,
              onPressed: () => organization.restoreTaskSeries(
                task: task,
                subtasks: subtasks,
                exceptions: exceptions,
                references: references,
              ),
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context)
            .showReplacingSnackBar(SnackBar(content: Text(strings.saveFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final task = currentTask;
    final canRepeat = widget.parentTaskId == null && task?.parentTaskId == null;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          16,
          12,
          16,
          18 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeading(
                title: task == null ? strings.newTask : strings.edit,
                onClose: () => Navigator.pop(context),
                onSave: saving ? null : save,
                onDelete: task == null || saving ? null : deleteCurrentTask,
              ),
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD4D4D9),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: titleController,
                autofocus:
                    widget.task == null &&
                    widget.occurrence == null &&
                    createdTask == null,
                minLines: 1,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(fontSize: 23),
                decoration: InputDecoration(
                  hintText: strings.taskTitleHint,
                  errorText: showTitleError ? strings.nameRequired : null,
                  border: InputBorder.none,
                ),
                onChanged: (_) {
                  if (showTitleError) setState(() => showTitleError = false);
                },
                onSubmitted: (_) => save(),
              ),
              if (widget.occurrence == null)
                TextField(
                  controller: descriptionController,
                  maxLines: 2,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: strings.taskDescriptionHint,
                    border: InputBorder.none,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 10),
                  child: Text(
                    strings.occurrenceDateTitleOnly,
                    style: TextStyle(color: appMutedText(context)),
                  ),
                ),
              ?_folderRow(strings),
              if (task != null && task.parentTaskId == null) ...[
                if (widget.occurrence == null) ...[
                  const SizedBox(height: 18),
                  _SubtasksSection(
                    parent: task,
                    organization: widget.organization,
                  ),
                ],
              ],
              if (task != null && widget.occurrence == null)
                RelatedContentSection(
                  organization: widget.organization,
                  projectId: task.projectId,
                  source: ContentReference(
                    type: ContentReferenceType.task,
                    id: task.id,
                  ),
                  onOpen: openRelatedItem,
                ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    ActionChip(
                      avatar: Icon(Icons.sell_outlined, size: 18),
                      label: Text(
                        tagIds.isEmpty
                            ? strings.tags
                            : '${strings.tags} · ${tagIds.length}',
                      ),
                      onPressed: () async {
                        final selected = await showProjectTagPicker(
                          context,
                          widget.organization,
                          projectId: widget.projectId ?? widget.task?.projectId,
                          selectedTagIds: tagIds,
                        );
                        if (selected != null && mounted) {
                          setState(() => tagIds = selected);
                        }
                      },
                    ),
                    if (widget.occurrence == null) ...[
                      ActionChip(
                        avatar: Icon(Icons.circle_outlined, size: 18),
                        label: Text(statusLabel(strings, status)),
                        onPressed: () async {
                          final value = await showModalBottomSheet<TaskStatus>(
                            context: context,
                            builder: (ctx) => Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final item in TaskStatus.values)
                                  ListTile(
                                    title: Text(statusLabel(strings, item)),
                                    onTap: () => Navigator.pop(ctx, item),
                                  ),
                              ],
                            ),
                          );
                          if (value != null && mounted) {
                            setState(() => status = value);
                          }
                        },
                      ),
                      ActionChip(
                        avatar: Icon(Icons.flag_outlined, size: 18),
                        label: Text(priorityLabel(strings, priority)),
                        onPressed: () async {
                          final value =
                              await showModalBottomSheet<TaskPriority>(
                                context: context,
                                builder: (ctx) => Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (final item in TaskPriority.values)
                                      ListTile(
                                        title: Text(
                                          priorityLabel(strings, item),
                                        ),
                                        onTap: () => Navigator.pop(ctx, item),
                                      ),
                                  ],
                                ),
                              );
                          if (value != null && mounted) {
                            setState(() => priority = value);
                          }
                        },
                      ),
                    ],
                    ActionChip(
                      avatar: Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text(
                        dueDate == null
                            ? strings.taskDate
                            : AppDatePresentation.formatShortDate(
                                context,
                                DateTime.parse(dueDate!),
                              ),
                      ),
                      onPressed: () async {
                        final now = DateTime.now();
                        final initial = dueDate == null
                            ? now
                            : DateTime.parse(dueDate!);
                        final value = await showAppDatePicker(
                          context: context,
                          initialDate: initial,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (value != null && mounted) {
                          setState(() {
                            dueDate =
                                '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
                          });
                        }
                      },
                    ),
                    if (widget.occurrence == null &&
                        dueDate != null &&
                        canRepeat)
                      ActionChip(
                        avatar: Icon(Icons.repeat, size: 18),
                        label: Text(repeatRuleLabel(strings, recurrenceRule)),
                        onPressed: () async {
                          final selected = await showRepeatRulePicker(
                            context,
                            current: recurrenceRule,
                            allowCompletionDate: true,
                          );
                          if (selected != null && mounted) {
                            setState(() => recurrenceRule = selected.rule);
                          }
                        },
                      ),
                    if (widget.occurrence == null && dueDate != null)
                      ActionChip(
                        avatar: Icon(Icons.schedule, size: 18),
                        label: Text(dueTime ?? strings.taskTime),
                        onPressed: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: dueTime == null
                                ? TimeOfDay.now()
                                : TimeOfDay(
                                    hour: int.parse(dueTime!.substring(0, 2)),
                                    minute: int.parse(dueTime!.substring(3, 5)),
                                  ),
                          );
                          if (time != null && mounted) {
                            setState(
                              () => dueTime =
                                  '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                            );
                          }
                        },
                      ),
                    if (widget.occurrence == null &&
                        dueDate != null &&
                        widget.organization.reminders != null)
                      ActionChip(
                        avatar: Icon(Icons.alarm_outlined, size: 18),
                        label: Text(
                          reminderOffsetsMinutes.isEmpty
                              ? strings.reminders
                              : strings.reminderCount(
                                  reminderOffsetsMinutes.length,
                                ),
                        ),
                        onPressed: () async {
                          final value = await showReminderPicker(
                            context,
                            current: reminderOffsetsMinutes,
                            service: widget.organization.reminders!,
                          );
                          if (value != null && mounted) {
                            setState(() => reminderOffsetsMinutes = value);
                          }
                        },
                      ),
                    if (widget.occurrence == null && dueDate != null)
                      ActionChip(
                        label: Text(strings.clearDate),
                        onPressed: () => setState(() {
                          dueDate = null;
                          dueTime = null;
                          recurrenceRule = null;
                          reminderOffsetsMinutes = const [];
                        }),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  children: [
                    if (task == null && widget.parentTaskId == null)
                      TextButton.icon(
                        onPressed: saving
                            ? null
                            : () => save(continueEditing: true),
                        icon: const Icon(Icons.tune),
                        label: Text(strings.createAndAddDetails),
                      ),
                    IconButton.filled(
                      onPressed: saving ? null : save,
                      icon: const Icon(Icons.arrow_upward),
                      style: IconButton.styleFrom(backgroundColor: brandBlue),
                      tooltip: strings.save,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubtasksSection extends StatelessWidget {
  const _SubtasksSection({required this.parent, required this.organization});
  final ProjectTask parent;
  final OrganizationController organization;

  Future<void> openEditor(BuildContext context, {ProjectTask? task}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 430),
        backgroundColor: appPageColor(context),
        builder: (_) => TaskCaptureSheet(
          projectId: parent.projectId,
          parentTaskId: task == null ? parent.id : null,
          task: task,
          organization: organization,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final children = organization.tasks
        .where((task) => task.parentTaskId == parent.id)
        .toList();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ContentKind.task.backdrop(context),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                ContentKind.task.icon,
                color: ContentKind.task.accent(context),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.subtasks,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
                ),
              ),
              Text(
                '${children.where((task) => task.isDone).length}/${children.length}',
                style: TextStyle(color: appMutedText(context)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (children.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                strings.noSubtasks,
                style: TextStyle(color: appMutedText(context)),
              ),
            ),
          for (final child in children)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Checkbox(
                value: child.isDone,
                onChanged: (_) =>
                    organization.setTaskDone(child, !child.isDone),
              ),
              title: Text(
                child.title,
                style: TextStyle(
                  decoration: child.isDone ? TextDecoration.lineThrough : null,
                ),
              ),
              onTap: () => openEditor(context, task: child),
            ),
          OutlinedButton.icon(
            onPressed: () => openEditor(context),
            icon: Icon(ContentKind.task.icon),
            style: OutlinedButton.styleFrom(
              foregroundColor: ContentKind.task.accent(context),
            ),
            label: Text(strings.addSubtask),
          ),
        ],
      ),
    );
  }
}

String statusLabel(AppLocalizations strings, TaskStatus status) =>
    switch (status) {
      TaskStatus.toDo => strings.taskStatusToDo,
      TaskStatus.inProgress => strings.inProgress,
      TaskStatus.done => strings.taskStatusDone,
      TaskStatus.skipped => strings.taskStatusSkipped,
    };

String priorityLabel(AppLocalizations strings, TaskPriority priority) =>
    switch (priority) {
      TaskPriority.none => strings.priorityNone,
      TaskPriority.low => strings.priorityLow,
      TaskPriority.medium => strings.priorityMedium,
      TaskPriority.high => strings.priorityHigh,
    };

class _TaskMetadata extends StatelessWidget {
  const _TaskMetadata({
    required this.task,
    this.folderName,
    this.tagNames = const [],
  });
  final ProjectTask task;
  final String? folderName;
  final List<String> tagNames;
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final values = <String>[
      if (task.dueDate != null)
        '${AppDatePresentation.formatShortDate(context, DateTime.parse(task.dueDate!))}${task.dueTime == null ? '' : ' ${task.dueTime}'}',
      if (task.priority != TaskPriority.none)
        priorityLabel(strings, task.priority),
      statusLabel(strings, task.status),
      ?folderName,
      ...tagNames,
    ];
    if (values.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        values.join('  ·  '),
        style: TextStyle(color: appMutedText(context), fontSize: 12),
      ),
    );
  }
}
