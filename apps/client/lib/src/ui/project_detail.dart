import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import '../domain/recurrence_projection.dart';
import 'calendar_page.dart';
import 'date_presentation.dart';
import 'design.dart';
import 'event_editor.dart';
import 'files_page.dart';
import 'folders_page.dart';
import 'notes_page.dart';
import 'links_page.dart';
import 'organization_forms.dart';
import 'project_tasks.dart';
import 'recurrence_editor.dart';
import 'trip_places.dart';
import 'trip_itinerary.dart';

class ProjectDetail extends StatefulWidget {
  const ProjectDetail({
    super.key,
    required this.projectId,
    required this.organization,
  });

  final String projectId;
  final OrganizationController organization;

  @override
  State<ProjectDetail> createState() => _ProjectDetailState();
}

class _ProjectDetailState extends State<ProjectDetail> {
  int selectedTab = 0;
  bool newestTasksFirst = false;

  Future<void> showTaskCapture() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: appPageColor(context),
    builder: (_) => TaskCaptureSheet(
      projectId: widget.projectId,
      organization: widget.organization,
    ),
  );

  Future<void> showNoteCapture({Note? note, NoteDraft? draft}) =>
      showNoteEditor(
        context,
        widget.organization,
        note: note,
        draft: draft,
        projectId: widget.projectId,
      );

  Future<void> showProjectNoteActions(Note note) async {
    final strings = AppLocalizations.of(context);
    final delete = await showModalBottomSheet<bool>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: ListTile(
          leading: Icon(Icons.delete_outline, color: Colors.red),
          title: Text(strings.delete, style: TextStyle(color: Colors.red)),
          onTap: () => Navigator.pop(sheetContext, true),
        ),
      ),
    );
    if (delete != true || !mounted) return;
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
    if (confirmed != true) return;
    final references = await widget.organization.deleteNote(note);
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(strings.itemDeleted),
            action: SnackBarAction(
              label: strings.undo,
              onPressed: () =>
                  widget.organization.restoreNote(note, references: references),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final matches = widget.organization.projects.where(
        (p) => p.id == widget.projectId,
      );
      if (matches.isEmpty) {
        return Scaffold(
          body: SafeArea(child: Center(child: Text(strings.loadFailed))),
        );
      }
      final project = matches.first;
      final projectTasks = widget.organization.tasks
          .where(
            (task) => task.projectId == project.id && task.parentTaskId == null,
          )
          .toList();
      final today = DateUtils.dateOnly(DateTime.now());
      final nextRecurringOccurrences = <String, TaskOccurrenceProjection>{};
      for (final occurrence in projectTaskOccurrences(
        tasks: projectTasks.where((task) => task.recurrenceRule != null),
        exceptions: widget.organization.occurrences,
        from: today.subtract(const Duration(days: 366)),
        through: DateTime(9999, 12, 31),
        includeOverdue: true,
      )) {
        if (occurrence.status == TaskStatus.done ||
            occurrence.status == TaskStatus.skipped) {
          continue;
        }
        final previous = nextRecurringOccurrences[occurrence.series.id];
        if (previous == null || occurrence.date.compareTo(previous.date) < 0) {
          nextRecurringOccurrences[occurrence.series.id] = occurrence;
        }
      }
      final labels = [
        strings.tasks,
        strings.notes,
        strings.files,
        strings.links,
        strings.calendar,
      ];
      final icons = [
        Icons.task_alt,
        Icons.sticky_note_2_outlined,
        Icons.attach_file,
        Icons.link,
        Icons.calendar_today_outlined,
      ];
      final messages = [
        strings.noTasks,
        strings.noNotes,
        strings.noFiles,
        strings.noLinks,
        strings.noCalendarItems,
      ];
      return Scaffold(
        appBar: selectedTab == 4
            ? null
            : AppBar(
                backgroundColor: appPageColor(context),
                title: Text(project.name),
                leading: IconButton(
                  icon: Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  if (selectedTab == 0)
                    IconButton(
                      icon: Icon(Icons.swap_vert),
                      tooltip: strings.sortTasks,
                      onPressed: () =>
                          setState(() => newestTasksFirst = !newestTasksFirst),
                    ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_horiz),
                    tooltip: strings.moreActions,
                    onSelected: (action) {
                      if (action == 'edit') {
                        showProjectEditor(
                          context,
                          widget.organization,
                          project: project,
                        );
                      } else {
                        showProjectFolderManager(
                          context,
                          widget.organization,
                          projectId: project.id,
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'folders',
                        child: Text(strings.manageFolders),
                      ),
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(strings.editProject),
                      ),
                    ],
                  ),
                  if (selectedTab == 0 ||
                      selectedTab == 1 ||
                      selectedTab == 2 ||
                      selectedTab == 3)
                    IconButton(
                      icon: Icon(Icons.add, size: 29),
                      tooltip: selectedTab == 0
                          ? strings.newTask
                          : selectedTab == 1
                          ? strings.newNote
                          : selectedTab == 2
                          ? strings.newFile
                          : strings.addLink,
                      onPressed: selectedTab == 0
                          ? showTaskCapture
                          : selectedTab == 1
                          ? showNoteCapture
                          : selectedTab == 2
                          ? () => showFileCaptureSheet(
                              context,
                              widget.organization,
                              projectId: project.id,
                            )
                          : () => showLinkEditor(
                              context,
                              widget.organization,
                              projectId: project.id,
                            ),
                    ),
                ],
              ),
        body: selectedTab == 4
            ? CalendarPage(
                organization: widget.organization,
                projectId: project.id,
                title: project.name,
              )
            : selectedTab == 0
            ? Column(
                children: [
                  if (project.kind == ProjectKind.trip)
                    _TripSummaryCard(project: project),
                  Expanded(
                    child: ProjectTasksView(
                      header: project.kind == ProjectKind.trip
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TripPlacesSection(
                                  organization: widget.organization,
                                  projectId: project.id,
                                  places: widget.organization.tripPlaces
                                      .where(
                                        (place) =>
                                            place.projectId == project.id,
                                      )
                                      .toList(),
                                ),
                                TripItinerarySection(
                                  organization: widget.organization,
                                  project: project,
                                  entries: widget
                                      .organization
                                      .tripItineraryEntries
                                      .where(
                                        (entry) =>
                                            entry.projectId == project.id,
                                      )
                                      .toList(),
                                  onOpenTask: (task) => showTaskEditor(task),
                                  onOpenEvent: showProjectEvent,
                                  onOpenPlace: (place) => showTripPlaceEditor(
                                    context,
                                    widget.organization,
                                    projectId: project.id,
                                    place: place,
                                  ),
                                  onOpenNote: (note) =>
                                      showNoteCapture(note: note),
                                ),
                              ],
                            )
                          : null,
                      tasks: projectTasks,
                      folders: widget.organization.folders
                          .where((folder) => folder.projectId == project.id)
                          .toList(),
                      tags: widget.organization.tags
                          .where(
                            (tag) =>
                                tag.projectId == null ||
                                tag.projectId == project.id,
                          )
                          .toList(),
                      recurringOccurrences: nextRecurringOccurrences,
                      newestFirst: newestTasksFirst,
                      onAdd: showTaskCapture,
                      onOpen: (row) =>
                          showTaskEditor(row.task, occurrence: row.occurrence),
                      onToggle: (row) async {
                        try {
                          final occurrence = row.occurrence;
                          final currentDone =
                              occurrence?.status == TaskStatus.done ||
                              (occurrence == null && row.task.isDone);
                          final nextDone = !currentDone;
                          final nextStatus = nextDone
                              ? TaskStatus.done
                              : TaskStatus.toDo;
                          if (occurrence != null) {
                            await widget.organization.setTaskOccurrenceStatus(
                              occurrence,
                              nextStatus,
                            );
                          } else {
                            await widget.organization.setTaskDone(
                              row.task,
                              nextDone,
                            );
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    nextDone
                                        ? strings.taskStatusDone
                                        : strings.taskStatusToDo,
                                  ),
                                  action: SnackBarAction(
                                    label: strings.undo,
                                    onPressed: () {
                                      if (occurrence != null) {
                                        widget.organization
                                            .setTaskOccurrenceStatus(
                                              occurrence,
                                              occurrence.status,
                                            );
                                      } else {
                                        widget.organization.setTaskDone(
                                          row.task,
                                          row.task.isDone,
                                        );
                                      }
                                    },
                                  ),
                                ),
                              );
                          }
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(strings.saveFailed)),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ],
              )
            : selectedTab == 1
            ? NotesListView(
                heading: strings.notes,
                emptyMessage: strings.noNotesInProject,
                notes: widget.organization.notes
                    .where((note) => note.projectId == project.id)
                    .toList(),
                drafts: widget.organization.noteDrafts
                    .where((draft) => draft.projectId == project.id)
                    .toList(),
                folders: widget.organization.folders
                    .where((folder) => folder.projectId == project.id)
                    .toList(),
                tags: widget.organization.tags
                    .where(
                      (tag) =>
                          tag.projectId == null || tag.projectId == project.id,
                    )
                    .toList(),
                onCreate: showNoteCapture,
                onOpenNote: (note) => showNoteCapture(note: note),
                onOpenDraft: (draft) => showNoteCapture(draft: draft),
                onLongPressNote: showProjectNoteActions,
              )
            : selectedTab == 2
            ? FilesListView(
                organization: widget.organization,
                attachments: widget.organization.attachments
                    .where((file) => file.projectId == project.id)
                    .toList(),
                heading: strings.files,
                emptyMessage: strings.noFiles,
                onAdd: () => showFileCaptureSheet(
                  context,
                  widget.organization,
                  projectId: project.id,
                ),
              )
            : selectedTab == 3
            ? LinksListView(
                organization: widget.organization,
                links: widget.organization.links
                    .where((link) => link.projectId == project.id)
                    .toList(),
                heading: strings.links,
                emptyMessage: strings.noLinks,
                projectId: project.id,
                onAdd: () => showLinkEditor(
                  context,
                  widget.organization,
                  projectId: project.id,
                ),
              )
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 38, 12, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            labels[selectedTab],
                            style: TextStyle(
                              fontSize: 21,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Expanded(
                        child: Center(
                          child: Text(
                            messages[selectedTab],
                            style: TextStyle(color: appMutedText(context)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            color: appPageColor(context),
            padding: const EdgeInsetsDirectional.fromSTEB(3, 8, 3, 5),
            child: Row(
              children: [
                for (var index = 0; index < labels.length; index++)
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => selectedTab = index),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 62,
                            height: 38,
                            decoration: BoxDecoration(
                              color: selectedTab == index
                                  ? const Color(0xFFE0F0FF)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Icon(
                              icons[index],
                              size: 25,
                              color: selectedTab == index
                                  ? brandBlue
                                  : Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            labels[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: selectedTab == index
                                  ? brandBlue
                                  : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Future<void> showTaskEditor(
    ProjectTask task, {
    TaskOccurrenceProjection? occurrence,
  }) async {
    TaskOccurrenceProjection? selectedOccurrence;
    if (task.recurrenceRule != null && occurrence != null) {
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
        projectId: widget.projectId,
        organization: widget.organization,
        task: task,
        occurrence: selectedOccurrence,
      ),
    );
  }

  Future<void> showProjectEvent(CalendarEvent event) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 430),
        backgroundColor: appPageColor(context),
        builder: (_) =>
            EventEditorSheet(organization: widget.organization, event: event),
      );
}

class _TripSummaryCard extends StatelessWidget {
  const _TripSummaryCard({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final start = project.tripStartDate == null
        ? null
        : DateTime.parse(project.tripStartDate!);
    final end = project.tripEndDate == null
        ? null
        : DateTime.parse(project.tripEndDate!);
    final dates = switch ((start, end)) {
      (final DateTime start, final DateTime end) =>
        '${AppDatePresentation.formatMediumDate(context, start)} – '
            '${AppDatePresentation.formatMediumDate(context, end)}',
      (final DateTime start, null) =>
        '${strings.startDate} · ${AppDatePresentation.formatMediumDate(context, start)}',
      (null, final DateTime end) =>
        '${strings.endDate} · ${AppDatePresentation.formatMediumDate(context, end)}',
      _ => strings.tripDatesNotSet,
    };

    String? countdown;
    if (start != null) {
      final today = DateUtils.dateOnly(DateTime.now());
      final daysUntilStart = DateUtils.dateOnly(start).difference(today).inDays;
      if (daysUntilStart > 0) {
        countdown = strings.tripStartsIn(daysUntilStart);
      } else if (daysUntilStart == 0) {
        countdown = strings.tripStartsToday;
      } else if (end != null) {
        countdown = DateUtils.dateOnly(end).isBefore(today)
            ? strings.tripEnded
            : strings.tripInProgress;
      } else {
        countdown = strings.tripInProgress;
      }
    }

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 0),
      child: Material(
        color: appSurfaceColor(context),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.flight_outlined, color: brandBlue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.tripDestination?.isNotEmpty == true
                          ? project.tripDestination!
                          : strings.trip,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(dates, style: TextStyle(color: appMutedText(context))),
                    if (countdown != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        countdown,
                        style: TextStyle(
                          color: brandBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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
