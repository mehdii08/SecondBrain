import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import '../domain/recurrence_projection.dart';
import 'design.dart';
import 'date_presentation.dart';
import 'event_editor.dart';
import 'files_page.dart';
import 'notes_page.dart';
import 'links_page.dart';
import 'project_tasks.dart';
import 'recurrence_editor.dart';

enum _InboxCategory { tasks, notes, files, links, events }

enum _InboxNoteAction { move, delete }

class InboxPage extends StatefulWidget {
  const InboxPage({super.key, required this.organization});
  final OrganizationController organization;

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  _InboxCategory? openCategory;

  Future<void> openTaskEditor({
    ProjectTask? task,
    TaskOccurrenceProjection? occurrence,
  }) async {
    TaskOccurrenceProjection? selectedOccurrence;
    if (task?.recurrenceRule != null && occurrence != null) {
      final scope = await showRecurrenceScopePicker(
        context,
        deleting: false,
        canChooseOccurrence: true,
      );
      if (scope == null || !mounted) return;
      if (scope == RecurrenceEditScope.occurrence) {
        selectedOccurrence = occurrence;
      }
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (_) => TaskCaptureSheet(
        projectId: null,
        task: task,
        occurrence: selectedOccurrence,
        organization: widget.organization,
      ),
    );
  }

  Future<void> openEventEditor({CalendarEvent? event}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 430),
        backgroundColor: appPageColor(context),
        builder: (_) =>
            EventEditorSheet(organization: widget.organization, event: event),
      );

  Future<void> openNoteEditor({Note? note, NoteDraft? draft}) =>
      showNoteEditor(context, widget.organization, note: note, draft: draft);

  Future<void> moveTask(ProjectTask task) async {
    final strings = AppLocalizations.of(context);
    final project = await showModalBottomSheet<Project>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) => _ProjectPicker(
        organization: widget.organization,
        onClose: () => Navigator.pop(sheetContext),
      ),
    );
    if (project == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.confirm),
        content: Text(strings.moveItemConfirm(1, project.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.moveToProject),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.organization.updateTask(
        task.copyWith(projectId: project.id),
      );
      final subtasks = widget.organization.tasks.where(
        (item) => item.parentTaskId == task.id,
      );
      for (final subtask in subtasks) {
        await widget.organization.updateTask(
          subtask.copyWith(projectId: project.id),
        );
      }
    }
  }

  Future<void> showTaskActions(ProjectTask task) async {
    final strings = AppLocalizations.of(context);
    final move = await showModalBottomSheet<bool>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.drive_file_move_outline),
              title: Text(strings.moveToProject),
              onTap: () => Navigator.pop(sheetContext, true),
            ),
          ],
        ),
      ),
    );
    if (move == true && mounted) await moveTask(task);
  }

  Future<void> moveEvent(CalendarEvent event) async {
    final strings = AppLocalizations.of(context);
    final project = await showModalBottomSheet<Project>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) => _ProjectPicker(
        organization: widget.organization,
        onClose: () => Navigator.pop(sheetContext),
      ),
    );
    if (project == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.confirm),
        content: Text(strings.moveItemConfirm(1, project.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.moveToProject),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.organization.updateEvent(
        event.copyWith(projectId: project.id),
      );
    }
  }

  Future<void> showEventActions(CalendarEvent event) async {
    final strings = AppLocalizations.of(context);
    final move = await showModalBottomSheet<bool>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.drive_file_move_outline),
              title: Text(strings.moveToProject),
              onTap: () => Navigator.pop(sheetContext, true),
            ),
          ],
        ),
      ),
    );
    if (move == true && mounted) await moveEvent(event);
  }

  Future<void> moveNote(Note note) async {
    final strings = AppLocalizations.of(context);
    final project = await showModalBottomSheet<Project>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) => _ProjectPicker(
        organization: widget.organization,
        onClose: () => Navigator.pop(sheetContext),
      ),
    );
    if (project == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.confirm),
        content: Text(strings.moveItemConfirm(1, project.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.moveToProject),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.organization.updateNote(
        note.copyWith(projectId: project.id),
      );
    }
  }

  Future<void> showNoteActions(Note note) async {
    final strings = AppLocalizations.of(context);
    final action = await showModalBottomSheet<_InboxNoteAction>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.drive_file_move_outline),
              title: Text(strings.moveToProject),
              onTap: () => Navigator.pop(sheetContext, _InboxNoteAction.move),
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: Colors.red),
              title: Text(strings.delete, style: TextStyle(color: Colors.red)),
              onTap: () => Navigator.pop(sheetContext, _InboxNoteAction.delete),
            ),
          ],
        ),
      ),
    );
    if (action == _InboxNoteAction.move && mounted) {
      await moveNote(note);
    } else if (action == _InboxNoteAction.delete && mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(strings.delete),
          content: Text(
            strings.deleteItemConfirmation(
              note.title.isEmpty ? strings.photoNote : note.title,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(strings.delete),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        final references = await widget.organization.deleteNote(note);
        if (mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(strings.itemDeleted),
                action: SnackBarAction(
                  label: strings.undo,
                  onPressed: () => widget.organization.restoreNote(
                    note,
                    references: references,
                  ),
                ),
              ),
            );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final tasks = widget.organization.tasks
          .where((task) => task.projectId == null && task.parentTaskId == null)
          .toList();
      final today = DateUtils.dateOnly(DateTime.now());
      final activeInboxOccurrences = <String, TaskOccurrenceProjection>{};
      for (final occurrence in projectTaskOccurrences(
        tasks: tasks.where((task) => task.recurrenceRule != null),
        exceptions: widget.organization.occurrences,
        from: today.subtract(const Duration(days: 366)),
        through: DateTime(9999, 12, 31),
        includeOverdue: true,
      )) {
        if (occurrence.status == TaskStatus.done ||
            occurrence.status == TaskStatus.skipped) {
          continue;
        }
        final previous = activeInboxOccurrences[occurrence.series.id];
        if (previous == null || occurrence.date.compareTo(previous.date) < 0) {
          activeInboxOccurrences[occurrence.series.id] = occurrence;
        }
      }
      final inboxEvents =
          widget.organization.events
              .where((event) => event.projectId == null)
              .toList()
            ..sort((a, b) {
              final dateCompare = a.startDate.compareTo(b.startDate);
              if (dateCompare != 0) return dateCompare;
              return (a.startTime ?? '').compareTo(b.startTime ?? '');
            });
      final inboxNotes = widget.organization.notes
          .where((note) => note.projectId == null)
          .toList();
      final inboxFiles = widget.organization.attachments
          .where((file) => file.projectId == null)
          .toList();
      final inboxLinks = widget.organization.links
          .where((link) => link.projectId == null)
          .toList();
      final inboxNoteDrafts = widget.organization.noteDrafts
          .where((draft) => draft.projectId == null)
          .toList();
      if (openCategory == _InboxCategory.tasks) {
        return SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 58,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() => openCategory = null),
                      icon: Icon(Icons.arrow_back),
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                    ),
                    Icon(Icons.check_box_outlined),
                    const SizedBox(width: 10),
                    Text(strings.inboxTasks, style: TextStyle(fontSize: 18)),
                    const Spacer(),
                    IconButton(
                      onPressed: () => openTaskEditor(),
                      icon: Icon(Icons.add),
                      tooltip: strings.newTask,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 20),
                  children: [
                    Text(
                      strings.inboxTasks,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (tasks.isEmpty)
                      ContentEmptyState(
                        message: strings.noInboxTasks,
                        actionLabel: strings.newTask,
                        onAdd: () => openTaskEditor(),
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5F6EA),
                          borderRadius: BorderRadius.circular(26),
                        ),
                        padding: const EdgeInsets.all(7),
                        child: Column(
                          children: [
                            for (final task in tasks)
                              Builder(
                                builder: (context) {
                                  final occurrence =
                                      activeInboxOccurrences[task.id];
                                  final row = ProjectTaskRow(
                                    task: task,
                                    occurrence: occurrence,
                                  );
                                  final displayTask = row.displayTask;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: GestureDetector(
                                      onLongPress: () => showTaskActions(task),
                                      child: Material(
                                        color: appSurfaceColor(context),
                                        borderRadius: BorderRadius.circular(20),
                                        child: ListTile(
                                          onTap: () => openTaskEditor(
                                            task: task,
                                            occurrence: occurrence,
                                          ),
                                          leading: Checkbox(
                                            value: displayTask.isDone,
                                            onChanged: (_) async {
                                              if (occurrence != null) {
                                                await widget.organization
                                                    .setTaskOccurrenceStatus(
                                                      occurrence,
                                                      TaskStatus.done,
                                                    );
                                              } else {
                                                await widget.organization
                                                    .setTaskDone(
                                                      task,
                                                      !task.isDone,
                                                    );
                                              }
                                            },
                                          ),
                                          title: Text(
                                            displayTask.title,
                                            style: TextStyle(
                                              decoration: displayTask.isDone
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                          subtitle: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (displayTask.dueDate != null)
                                                Text(
                                                  '${AppDatePresentation.formatShortDate(context, DateTime.parse(displayTask.dueDate!))}${displayTask.dueTime == null ? '' : ' · ${displayTask.dueTime}'}',
                                                ),
                                              Text(
                                                statusLabel(
                                                  strings,
                                                  displayTask.status,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            DashedAction(
                              label: strings.newTask,
                              onPressed: () => openTaskEditor(),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }
      if (openCategory == _InboxCategory.events) {
        return SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 58,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() => openCategory = null),
                      icon: Icon(Icons.arrow_back),
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                    ),
                    Icon(Icons.calendar_month_outlined),
                    const SizedBox(width: 10),
                    Text(strings.events, style: TextStyle(fontSize: 18)),
                    const Spacer(),
                    Text('${inboxEvents.length}'),
                    IconButton(
                      onPressed: () => openEventEditor(),
                      icon: Icon(Icons.add),
                      tooltip: strings.newEvent,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 20),
                  children: [
                    Text(
                      strings.events,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (inboxEvents.isEmpty)
                      ContentEmptyState(
                        message: strings.noInboxEvents,
                        actionLabel: strings.newEvent,
                        onAdd: () => openEventEditor(),
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEF2),
                          borderRadius: BorderRadius.circular(26),
                        ),
                        padding: const EdgeInsets.all(7),
                        child: Column(
                          children: [
                            for (final event in inboxEvents)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: GestureDetector(
                                  onLongPress: () => showEventActions(event),
                                  child: Material(
                                    color: appSurfaceColor(context),
                                    borderRadius: BorderRadius.circular(20),
                                    child: ListTile(
                                      onTap: () =>
                                          openEventEditor(event: event),
                                      leading: Icon(
                                        Icons.calendar_month_outlined,
                                        color: Color(event.colorValue),
                                      ),
                                      title: Text(event.title),
                                      subtitle: Text(
                                        _eventScheduleLabel(
                                          context,
                                          strings,
                                          event,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            DashedAction(
                              label: strings.newEvent,
                              onPressed: () => openEventEditor(),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }
      if (openCategory == _InboxCategory.files) {
        return SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 58,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() => openCategory = null),
                      icon: Icon(Icons.arrow_back),
                    ),
                    Icon(Icons.attach_file),
                    const SizedBox(width: 10),
                    Text(strings.files, style: TextStyle(fontSize: 18)),
                    const Spacer(),
                    Text('${inboxFiles.length}'),
                    IconButton(
                      onPressed: () => showFileCaptureSheet(
                        context,
                        widget.organization,
                        projectId: null,
                      ),
                      icon: Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FilesListView(
                  organization: widget.organization,
                  attachments: inboxFiles,
                  heading: strings.files,
                  emptyMessage: strings.noInboxFiles,
                  onAdd: () => showFileCaptureSheet(
                    context,
                    widget.organization,
                    projectId: null,
                  ),
                ),
              ),
            ],
          ),
        );
      }
      if (openCategory == _InboxCategory.links) {
        return SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 58,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() => openCategory = null),
                      icon: Icon(Icons.arrow_back),
                    ),
                    Icon(Icons.link_outlined),
                    const SizedBox(width: 10),
                    Text(strings.links, style: TextStyle(fontSize: 18)),
                  ],
                ),
              ),
              Expanded(
                child: LinksListView(
                  organization: widget.organization,
                  links: inboxLinks,
                  heading: strings.links,
                  emptyMessage: strings.noInboxLinks,
                  projectId: null,
                  onAdd: () => showLinkEditor(
                    context,
                    widget.organization,
                    projectId: null,
                  ),
                ),
              ),
            ],
          ),
        );
      }
      if (openCategory == _InboxCategory.notes) {
        return SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 58,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() => openCategory = null),
                      icon: Icon(Icons.arrow_back),
                    ),
                    Icon(Icons.sticky_note_2_outlined),
                    const SizedBox(width: 10),
                    Text(strings.inbox, style: TextStyle(fontSize: 18)),
                  ],
                ),
              ),
              Expanded(
                child: NotesListView(
                  heading: strings.notes,
                  emptyMessage: strings.noInboxNotes,
                  notes: inboxNotes,
                  drafts: inboxNoteDrafts,
                  tags: widget.organization.tags
                      .where((tag) => tag.isGlobal)
                      .toList(),
                  onCreate: () => openNoteEditor(),
                  onOpenNote: (note) => openNoteEditor(note: note),
                  onOpenDraft: (draft) => openNoteEditor(draft: draft),
                  onLongPressNote: showNoteActions,
                ),
              ),
            ],
          ),
        );
      }
      return SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 12, 0),
              child: Row(
                children: [
                  const Spacer(),
                  IconButton(
                    onPressed: () => openTaskEditor(),
                    icon: Icon(Icons.add, size: 30),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 22),
                children: [
                  Text(
                    strings.inbox,
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    strings.captureFirst,
                    style: TextStyle(
                      color: appMutedText(context),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.94,
                    children: [
                      _InboxCard(
                        title: strings.tasks,
                        subtitle: strings.inboxTaskDescription,
                        icon: Icons.check_box_outlined,
                        color: const Color(0xFFB8D0FA),
                        ink: const Color(0xFF3775CC),
                        onTap: () =>
                            setState(() => openCategory = _InboxCategory.tasks),
                      ),
                      _InboxCard(
                        title: strings.notes,
                        subtitle: strings.inboxNoteDescription,
                        icon: Icons.sticky_note_2_outlined,
                        color: const Color(0xFFF4DDAE),
                        ink: const Color(0xFFA37832),
                        onTap: () =>
                            setState(() => openCategory = _InboxCategory.notes),
                      ),
                      _InboxCard(
                        title: strings.files,
                        subtitle: strings.inboxFileDescription,
                        icon: Icons.attach_file,
                        color: const Color(0xFFB3DDCC),
                        ink: const Color(0xFF398A69),
                        onTap: () =>
                            setState(() => openCategory = _InboxCategory.files),
                      ),
                      _InboxCard(
                        title: strings.links,
                        subtitle: strings.inboxLinkDescription,
                        icon: Icons.link,
                        color: const Color(0xFFD0C2ED),
                        ink: const Color(0xFF7556A9),
                        onTap: () =>
                            setState(() => openCategory = _InboxCategory.links),
                      ),
                      _InboxCard(
                        title: strings.events,
                        subtitle: strings.inboxEventDescription,
                        icon: Icons.calendar_month_outlined,
                        color: const Color(0xFFF3C8D1),
                        ink: const Color(0xFFAD526A),
                        onTap: () => setState(
                          () => openCategory = _InboxCategory.events,
                        ),
                      ),
                    ],
                  ),
                  if (tasks.isEmpty &&
                      inboxEvents.isEmpty &&
                      inboxNotes.isEmpty &&
                      inboxNoteDrafts.isEmpty &&
                      inboxFiles.isEmpty &&
                      inboxLinks.isEmpty) ...[
                    const SizedBox(height: 55),
                    Icon(
                      Icons.inbox_outlined,
                      size: 50,
                      color: Color(0xFF9999A0),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      strings.inboxEmptyMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: appMutedText(context),
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _InboxCard extends StatelessWidget {
  const _InboxCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.ink,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(28),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: appSurfaceColor(context).withValues(alpha: 0.27),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: ink, size: 27),
            ),
            const Spacer(),
            Text(
              title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 14, color: ink.withValues(alpha: 0.8)),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ProjectPicker extends StatelessWidget {
  const _ProjectPicker({required this.organization, required this.onClose});
  final OrganizationController organization;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final projects = organization.projects.where((p) => !p.isArchived).toList();
    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Column(
          children: [
            SheetHeading(title: strings.moveToProject, onClose: onClose),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  ListTile(
                    tileColor: const Color(0xFFEAF4FF),
                    leading: Icon(Icons.inbox_outlined, color: brandBlue),
                    title: Text(strings.inbox),
                    trailing: Icon(Icons.check, color: brandBlue),
                  ),
                  for (final area in organization.areas) ...[
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        8,
                        12,
                        8,
                        6,
                      ),
                      child: Text(
                        area.name,
                        style: TextStyle(
                          color: appMutedText(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    for (final project in projects.where(
                      (p) => p.areaId == area.id,
                    ))
                      ListTile(
                        tileColor: appSurfaceColor(context),
                        leading: IconTile(
                          iconKey: project.iconKey,
                          colorValue: project.colorValue,
                          shade: project.shade,
                        ),
                        title: Text(project.name),
                        onTap: () => Navigator.pop(context, project),
                      ),
                  ],
                  if (projects.any((p) => p.areaId == null)) ...[
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        8,
                        16,
                        8,
                        6,
                      ),
                      child: Text(
                        strings.unsortedProjects,
                        style: TextStyle(
                          color: appMutedText(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    for (final project in projects.where(
                      (p) => p.areaId == null,
                    ))
                      ListTile(
                        tileColor: appSurfaceColor(context),
                        leading: IconTile(
                          iconKey: project.iconKey,
                          colorValue: project.colorValue,
                          shade: project.shade,
                        ),
                        title: Text(project.name),
                        onTap: () => Navigator.pop(context, project),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _eventScheduleLabel(
  BuildContext context,
  AppLocalizations strings,
  CalendarEvent event,
) {
  final start = AppDatePresentation.formatShortDate(
    context,
    DateTime.parse(event.startDate),
  );
  final end = AppDatePresentation.formatShortDate(
    context,
    DateTime.parse(event.endDate),
  );
  final dateLabel = start == end ? start : '$start – $end';
  final timeLabel = event.allDay
      ? strings.allDay
      : '${event.startTime ?? ''}–${event.endTime ?? ''}';
  return '$dateLabel · $timeLabel';
}
