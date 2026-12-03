import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'design.dart';
import 'event_editor.dart';
import 'project_tasks.dart';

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
    backgroundColor: pageColor,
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
                  ? const Icon(Icons.check, color: brandBlue)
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

  Future<void> openTask(ProjectTask task) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: pageColor,
    builder: (_) => TaskCaptureSheet(
      projectId: task.projectId,
      task: task,
      organization: widget.organization,
    ),
  );

  Future<void> addTask() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: pageColor,
    builder: (_) =>
        TaskCaptureSheet(projectId: null, organization: widget.organization),
  );

  Future<void> openEvent(CalendarEvent event) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: pageColor,
    builder: (_) =>
        EventEditorSheet(organization: widget.organization, event: event),
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final today = DateUtils.dateOnly(DateTime.now());
      final todayKey = _dateKey(today);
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
        for (final task in widget.organization.tasks) {
          if (task.parentTaskId != null ||
              task.status == TaskStatus.done ||
              task.status == TaskStatus.skipped ||
              (priorityFilter != null && task.priority != priorityFilter) ||
              !matchesPlacement(task.projectId) ||
              !matchesQuery(task.title, task.description)) {
            continue;
          }
          final item = _UpcomingItem.task(task);
          if (task.dueDate == null) {
            noDateItems.add(item);
          } else {
            addToDate(task.dueDate!, item);
          }
        }
      }

      if (typeFilter != _UpcomingTypeFilter.tasks) {
        for (final event in widget.organization.events) {
          if (event.endDate.compareTo(todayKey) < 0 ||
              !matchesPlacement(event.projectId) ||
              !matchesQuery(event.title, event.description)) {
            continue;
          }
          final visibleDate = event.startDate.compareTo(todayKey) < 0
              ? todayKey
              : event.startDate;
          addToDate(visibleDate, _UpcomingItem.event(event));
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
                    icon: const Icon(Icons.search),
                  ),
                  IconButton(
                    onPressed: addTask,
                    icon: const Icon(Icons.add, size: 29),
                  ),
                  IconButton(
                    tooltip: strings.clearFilters,
                    onPressed: () => setState(() {
                      projectFilter = null;
                      areaFilter = null;
                      priorityFilter = null;
                      typeFilter = _UpcomingTypeFilter.all;
                      query = '';
                    }),
                    icon: const Icon(Icons.tune),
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
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (searching) ...[
                    const SizedBox(height: 12),
                    TextField(
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: strings.search,
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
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
                  if (groups.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 80),
                      child: Center(
                        child: Text(
                          hasFilters
                              ? strings.noMatchingUpcoming
                              : strings.noUpcoming,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: mutedText),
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
                              style: const TextStyle(
                                fontSize: 20,
                                color: Color(0xFF55545B),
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
                    for (final item in items)
                      if (item.task case final task?)
                        _UpcomingTaskTile(
                          task: task,
                          project: widget.organization.projects
                              .where((p) => p.id == task.projectId)
                              .firstOrNull,
                          onOpen: () => openTask(task),
                          onToggle: () async {
                            await widget.organization.setTaskDone(task, true);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(strings.taskStatusDone),
                                  action: SnackBarAction(
                                    label: strings.undo,
                                    onPressed: () => widget.organization
                                        .setTaskDone(task, false),
                                  ),
                                ),
                              );
                          },
                        )
                      else if (item.event case final event?)
                        _UpcomingEventTile(
                          event: event,
                          project: widget.organization.projects
                              .where((p) => p.id == event.projectId)
                              .firstOrNull,
                          onOpen: () => openEvent(event),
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
    required this.task,
    required this.project,
    required this.onOpen,
    required this.onToggle,
  });
  final ProjectTask task;
  final Project? project;
  final VoidCallback onOpen;
  final VoidCallback onToggle;
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: ListTile(
          onTap: onOpen,
          leading: Checkbox(value: task.isDone, onChanged: (_) => onToggle()),
          title: Text(task.title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.dueTime != null) Text(task.dueTime!),
              if (task.priority != TaskPriority.none)
                Text(
                  priorityLabel(strings, task.priority),
                  style: const TextStyle(color: mutedText),
                ),
              Text(
                project?.name ?? strings.inbox,
                style: const TextStyle(color: brandBlue),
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
    required this.event,
    required this.project,
    required this.onOpen,
  });

  final CalendarEvent event;
  final Project? project;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final schedule = event.allDay
        ? strings.allDay
        : '${event.startTime ?? ''} – ${event.endTime ?? ''}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Material(
        color: Colors.white,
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
          title: Text(event.title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(schedule),
              Text(
                project?.name ?? strings.inbox,
                style: const TextStyle(color: brandBlue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingItem {
  const _UpcomingItem.task(ProjectTask value) : task = value, event = null;
  const _UpcomingItem.event(CalendarEvent value) : task = null, event = value;

  final ProjectTask? task;
  final CalendarEvent? event;

  String get title => task?.title ?? event!.title;

  String get sortTime {
    if (task case final value?) return value.dueTime ?? '00:00';
    final value = event!;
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
  return MaterialLocalizations.of(context).formatMediumDate(date);
}
