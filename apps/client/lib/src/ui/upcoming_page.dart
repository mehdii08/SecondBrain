import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import '../domain/recurrence_projection.dart';
import 'design.dart';
import 'content_add_menu.dart';
import 'date_presentation.dart';
import 'event_editor.dart';
import 'project_tasks.dart';
import 'recurrence_editor.dart';

enum _UpcomingTypeFilter { all, tasks, events }

class UpcomingPage extends StatefulWidget {
  const UpcomingPage({super.key, required this.organization});
  final OrganizationController organization;

  @override
  State<UpcomingPage> createState() => _UpcomingPageState();
}

class _UpcomingPageState extends State<UpcomingPage> {
  String? projectFilter;
  String? areaFilter;
  TaskPriority? priorityFilter;
  _UpcomingTypeFilter typeFilter = _UpcomingTypeFilter.all;
  bool searching = false;
  String query = '';

  Future<String?> chooseValue({
    required String title,
    required List<(String?, String)> options,
    String? selected,
  }) => showModalBottomSheet<String?>(
    context: context,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: appPageColor(context),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeading(
            title: title,
            onClose: () => Navigator.pop(sheetContext),
          ),
          for (final (value, label) in options)
            ListTile(
              title: Text(label),
              trailing: selected == value
                  ? Icon(Icons.check, color: brandBlue)
                  : null,
              onTap: () => Navigator.pop(sheetContext, value ?? '__all__'),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );

  Future<void> filterProject(AppLocalizations strings) async {
    final selected = await chooseValue(
      title: strings.allProjects,
      selected: projectFilter,
      options: [
        (null, strings.allProjects),
        for (final project in widget.organization.projects.where(
          (p) => !p.isArchived,
        ))
          (project.id, project.name),
      ],
    );
    if (selected != null && mounted) {
      setState(() => projectFilter = selected == '__all__' ? null : selected);
    }
  }

  Future<void> filterArea(AppLocalizations strings) async {
    final selected = await chooseValue(
      title: strings.allAreas,
      selected: areaFilter,
      options: [
        (null, strings.allAreas),
        for (final area in widget.organization.areas) (area.id, area.name),
        ('none', strings.noArea),
      ],
    );
    if (selected != null && mounted) {
      setState(() => areaFilter = selected == '__all__' ? null : selected);
    }
  }

  Future<void> filterPriority(AppLocalizations strings) async {
    final selected = await chooseValue(
      title: strings.priority,
      selected: priorityFilter?.name,
      options: [
        (null, strings.anyPriority),
        for (final value in TaskPriority.values)
          (value.name, priorityLabel(strings, value)),
      ],
    );
    if (selected != null && mounted) {
      setState(
        () => priorityFilter = selected == '__all__'
            ? null
            : TaskPriority.values.byName(selected),
      );
    }
  }

  Future<void> filterType(AppLocalizations strings) async {
    final selected = await chooseValue(
      title: strings.allTypes,
      selected: typeFilter.name,
      options: [
        (_UpcomingTypeFilter.all.name, strings.allTypes),
        (_UpcomingTypeFilter.tasks.name, strings.tasks),
        (_UpcomingTypeFilter.events.name, strings.events),
      ],
    );
    if (selected != null && mounted) {
      setState(() => typeFilter = _UpcomingTypeFilter.values.byName(selected));
    }
  }

  Future<void> openTask(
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
        projectId: task.projectId,
        task: task,
        occurrence: selectedOccurrence,
        organization: widget.organization,
      ),
    );
  }

  Future<void> openEvent(
    CalendarEvent event, {
    EventOccurrenceProjection? occurrence,
  }) async {
    EventOccurrenceProjection? selectedOccurrence;
    if (event.recurrenceRule != null && occurrence != null) {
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
      builder: (_) => EventEditorSheet(
        organization: widget.organization,
        event: event,
        occurrence: selectedOccurrence,
      ),
    );
  }

  Future<void> _setOccurrenceStatus(
    TaskOccurrenceProjection occurrence,
    TaskStatus status,
  ) async {
    if (occurrence.isRecurring) {
      await widget.organization.setTaskOccurrenceStatus(occurrence, status);
    } else {
      await widget.organization.updateTask(
        occurrence.series.copyWith(status: status),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final today = DateUtils.dateOnly(DateTime.now());
      final todayKey = _dateKey(today);
      final upcomingThrough = DateTime(9999, 12, 31);
      final groupedItems = <String, List<_UpcomingItem>>{};
      final noDateItems = <_UpcomingItem>[];
      bool matchesPlacement(String? itemProjectId) {
        if (projectFilter != null && itemProjectId != projectFilter) {
          return false;
        }
        if (areaFilter == null) return true;
        final project = widget.organization.projects
            .where((candidate) => candidate.id == itemProjectId)
            .firstOrNull;
        return areaFilter == 'none'
            ? project?.areaId == null
            : project?.areaId == areaFilter;
      }

      bool matchesQuery(String title, String description) {
        final normalized = query.trim().toLowerCase();
        return normalized.isEmpty ||
            title.toLowerCase().contains(normalized) ||
            description.toLowerCase().contains(normalized);
      }

      void addToDate(String date, _UpcomingItem item) =>
          groupedItems.putIfAbsent(date, () => []).add(item);

      if (typeFilter != _UpcomingTypeFilter.events) {
        for (final occurrence in projectTaskOccurrences(
          tasks: widget.organization.tasks,
          exceptions: widget.organization.occurrences,
          from: today,
          through: upcomingThrough,
          includeOverdue: true,
        )) {
          final task = occurrence.series;
          if (occurrence.status == TaskStatus.done ||
              occurrence.status == TaskStatus.skipped ||
              (priorityFilter != null && task.priority != priorityFilter) ||
              !matchesPlacement(task.projectId) ||
              !matchesQuery(occurrence.title, task.description)) {
            continue;
          }
          addToDate(occurrence.date, _UpcomingItem.task(occurrence));
        }
        for (final task in widget.organization.tasks.where(
          (task) => task.parentTaskId == null && task.dueDate == null,
        )) {
          if (task.status == TaskStatus.done ||
              task.status == TaskStatus.skipped ||
              (priorityFilter != null && task.priority != priorityFilter) ||
              !matchesPlacement(task.projectId) ||
              !matchesQuery(task.title, task.description)) {
            continue;
          }
          noDateItems.add(
            _UpcomingItem.task(
              TaskOccurrenceProjection(
                series: task,
                occurrenceDate: '',
                date: '',
                title: task.title,
                status: task.status,
                exception: null,
              ),
            ),
          );
        }
      }

      if (typeFilter != _UpcomingTypeFilter.tasks) {
        final recurringEvents = widget.organization.events.where(
          (event) => event.recurrenceRule != null,
        );
        final standaloneEvents = widget.organization.events.where(
          (event) => event.recurrenceRule == null,
        );
        final eventOccurrences = [
          ...projectEventOccurrences(
            events: recurringEvents,
            exceptions: widget.organization.occurrences,
            from: today.subtract(const Duration(days: 366)),
            through: upcomingThrough,
          ),
          ...projectEventOccurrences(
            events: standaloneEvents,
            exceptions: widget.organization.occurrences,
            from: DateTime(1900),
            through: upcomingThrough,
          ),
        ];
        for (final occurrence in eventOccurrences) {
          final event = occurrence.series;
          if (occurrence.endDate.compareTo(todayKey) < 0 ||
              !matchesPlacement(event.projectId) ||
              !matchesQuery(occurrence.title, event.description)) {
            continue;
          }
          final visibleDate = occurrence.startDate.compareTo(todayKey) < 0
              ? todayKey
              : occurrence.startDate;
          addToDate(visibleDate, _UpcomingItem.event(occurrence));
        }
      }

      int compareItems(_UpcomingItem a, _UpcomingItem b) {
        final timeCompare = a.sortTime.compareTo(b.sortTime);
        return timeCompare == 0
            ? a.title.toLowerCase().compareTo(b.title.toLowerCase())
            : timeCompare;
      }

      final dates = groupedItems.keys.toList()..sort();
      final groups = <(String, List<_UpcomingItem>)>[
        for (final date in dates)
          (
            date.compareTo(todayKey) < 0
                ? strings.overdue
                : date == todayKey
                ? strings.today
                : upcomingDateLabel(context, strings, date),
            groupedItems[date]!..sort(compareItems),
          ),
        if (noDateItems.isNotEmpty)
          (strings.noDate, noDateItems..sort(compareItems)),
      ];
      final hasFilters =
          projectFilter != null ||
          areaFilter != null ||
          priorityFilter != null ||
          typeFilter != _UpcomingTypeFilter.all ||
          query.trim().isNotEmpty;
      final emptyKind = switch (typeFilter) {
        _UpcomingTypeFilter.tasks => ContentKind.task,
        _UpcomingTypeFilter.events => ContentKind.event,
        _UpcomingTypeFilter.all => null,
      };
      return SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 0),
              child: Row(
                children: [
                  const Spacer(),
                  IconButton(
                    onPressed: () => setState(() => searching = !searching),
                    icon: Icon(Icons.search),
                    tooltip: strings.search,
                  ),
                  ContentAddMenu(organization: widget.organization),
                  IconButton(
                    tooltip: strings.clearFilters,
                    onPressed: () => setState(() {
                      projectFilter = null;
                      areaFilter = null;
                      priorityFilter = null;
                      typeFilter = _UpcomingTypeFilter.all;
                      query = '';
                    }),
                    icon: Icon(Icons.tune),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 20),
                children: [
                  Text(
                    strings.upcoming,
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.w500),
                  ),
                  if (searching) ...[
                    const SizedBox(height: 12),
                    TextField(
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: strings.search,
                        prefixIcon: Icon(Icons.search),
                        filled: true,
                        fillColor: appSurfaceColor(context),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (value) => setState(() => query = value),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: projectFilter == null
                              ? strings.allProjects
                              : widget.organization.projects
                                        .where((p) => p.id == projectFilter)
                                        .firstOrNull
                                        ?.name ??
                                    strings.allProjects,
                          onTap: () => filterProject(strings),
                        ),
                        _FilterChip(
                          label: areaFilter == null
                              ? strings.allAreas
                              : widget.organization.areas
                                        .where((a) => a.id == areaFilter)
                                        .firstOrNull
                                        ?.name ??
                                    strings.allAreas,
                          onTap: () => filterArea(strings),
                        ),
                        _FilterChip(
                          label: switch (typeFilter) {
                            _UpcomingTypeFilter.all => strings.allTypes,
                            _UpcomingTypeFilter.tasks => strings.tasks,
                            _UpcomingTypeFilter.events => strings.events,
                          },
                          onTap: () => filterType(strings),
                        ),
                        _FilterChip(
                          label: priorityFilter == null
                              ? strings.anyPriority
                              : priorityLabel(strings, priorityFilter!),
                          onTap: () => filterPriority(strings),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (groups.isEmpty && emptyKind != null)
                    ContentEmptyState.message(
                      kind: emptyKind,
                      message: strings.noMatchingUpcoming,
                    )
                  else if (groups.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 80),
                      child: Center(
                        child: Text(
                          hasFilters
                              ? strings.noMatchingUpcoming
                              : strings.noUpcoming,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: appMutedText(context)),
                        ),
                      ),
                    ),
                  for (final (heading, items) in groups) ...[
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        10,
                        4,
                        8,
                        10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              heading,
                              style: TextStyle(
                                fontSize: 20,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE9E9ED),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text('${items.length}'),
                          ),
                        ],
                      ),
                    ),
                    for (final sameKind in _consecutiveKinds(items))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: ContentGroup(
                          kind: sameKind.first.kind,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (index, item) in sameKind.indexed)
                                if (item.task case final task?)
                                  _UpcomingTaskTile(
                                    hasPrecedingItem: index > 0,
                                    occurrence: task,
                                    project: widget.organization.projects
                                        .where(
                                          (p) => p.id == task.series.projectId,
                                        )
                                        .firstOrNull,
                                    onOpen: () =>
                                        openTask(task.series, occurrence: task),
                                    onToggle: () async {
                                      await _setOccurrenceStatus(
                                        task,
                                        TaskStatus.done,
                                      );
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showReplacingSnackBar(
                                          SnackBar(
                                            content: Text(
                                              strings.taskStatusDone,
                                            ),
                                            action: SnackBarAction(
                                              label: strings.undo,
                                              onPressed: () =>
                                                  _setOccurrenceStatus(
                                                    task,
                                                    task.status,
                                                  ),
                                            ),
                                          ),
                                        );
                                    },
                                  )
                                else if (item.event case final event?)
                                  _UpcomingEventTile(
                                    hasPrecedingItem: index > 0,
                                    occurrence: event,
                                    project: widget.organization.projects
                                        .where(
                                          (p) => p.id == event.series.projectId,
                                        )
                                        .firstOrNull,
                                    onOpen: () => openEvent(
                                      event.series,
                                      occurrence: event,
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: const Color(0xFFE9E8ED),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

class _UpcomingTaskTile extends StatelessWidget {
  const _UpcomingTaskTile({
    required this.occurrence,
    required this.hasPrecedingItem,
    required this.project,
    required this.onOpen,
    required this.onToggle,
  });
  final TaskOccurrenceProjection occurrence;
  final Project? project;
  final bool hasPrecedingItem;
  final VoidCallback onOpen;
  final VoidCallback onToggle;
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final task = occurrence.series;
    return Padding(
      padding: EdgeInsets.only(top: hasPrecedingItem ? 7 : 0),
      child: Material(
        color: appSurfaceColor(context),
        borderRadius: BorderRadius.circular(22),
        child: ListTile(
          onTap: onOpen,
          leading: Checkbox(
            value: occurrence.status == TaskStatus.done,
            onChanged: (_) => onToggle(),
          ),
          title: Text(occurrence.title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(statusLabel(strings, occurrence.status)),
              if (task.dueTime != null) Text(task.dueTime!),
              if (task.priority != TaskPriority.none)
                Text(
                  priorityLabel(strings, task.priority),
                  style: TextStyle(color: appMutedText(context)),
                ),
              Text(
                project?.name ?? strings.inbox,
                style: TextStyle(color: brandBlue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingEventTile extends StatelessWidget {
  const _UpcomingEventTile({
    required this.occurrence,
    required this.hasPrecedingItem,
    required this.project,
    required this.onOpen,
  });

  final EventOccurrenceProjection occurrence;
  final Project? project;
  final bool hasPrecedingItem;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final event = occurrence.series;
    final schedule = event.allDay
        ? strings.allDay
        : '${event.startTime ?? ''} – ${event.endTime ?? ''}';
    return Padding(
      padding: EdgeInsets.only(top: hasPrecedingItem ? 7 : 0),
      child: Material(
        color: appSurfaceColor(context),
        borderRadius: BorderRadius.circular(22),
        child: ListTile(
          onTap: onOpen,
          leading: Container(
            width: 4,
            height: 58,
            decoration: BoxDecoration(
              color: Color(event.colorValue),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          title: Text(occurrence.title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(schedule),
              Text(
                project?.name ?? strings.inbox,
                style: TextStyle(color: brandBlue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Keep the day's chronological order when neighboring items share a tint.
List<List<_UpcomingItem>> _consecutiveKinds(List<_UpcomingItem> items) {
  final groups = <List<_UpcomingItem>>[];
  for (final item in items) {
    final current = groups.lastOrNull;
    if (current != null && current.first.kind == item.kind) {
      current.add(item);
    } else {
      groups.add([item]);
    }
  }
  return groups;
}

class _UpcomingItem {
  const _UpcomingItem.task(TaskOccurrenceProjection value)
    : task = value,
      event = null;
  const _UpcomingItem.event(EventOccurrenceProjection value)
    : task = null,
      event = value;

  final TaskOccurrenceProjection? task;
  final EventOccurrenceProjection? event;

  ContentKind get kind => task == null ? ContentKind.event : ContentKind.task;

  String get title => task?.title ?? event!.title;

  String get sortTime {
    if (task case final value?) return value.series.dueTime ?? '00:00';
    final value = event!.series;
    return value.allDay ? '00:00' : value.startTime ?? '99:99';
  }
}

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

String upcomingDateLabel(
  BuildContext context,
  AppLocalizations strings,
  String rawDate,
) {
  final date = DateTime.parse(rawDate);
  final tomorrow = DateUtils.dateOnly(DateTime.now())
      .add(const Duration(days: 1));
  if (DateUtils.isSameDay(date, tomorrow)) return strings.tomorrow;
  return AppDatePresentation.formatMediumDate(context, date);
}
