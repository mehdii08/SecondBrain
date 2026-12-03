import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'design.dart';
import 'project_tasks.dart';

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

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final today = DateUtils.dateOnly(DateTime.now());
      final allTasks = widget.organization.tasks.where((task) {
        if (task.parentTaskId != null) return false;
        if (task.status == TaskStatus.done ||
            task.status == TaskStatus.skipped) {
          return false;
        }
        if (projectFilter != null && task.projectId != projectFilter) {
          return false;
        }
        if (areaFilter != null) {
          final project = widget.organization.projects
              .where((p) => p.id == task.projectId)
              .firstOrNull;
          if (areaFilter == 'none'
              ? project?.areaId != null
              : project?.areaId != areaFilter) {
            return false;
          }
        }
        if (priorityFilter != null && task.priority != priorityFilter) {
          return false;
        }
        if (query.trim().isNotEmpty &&
            !task.title.toLowerCase().contains(query.trim().toLowerCase()) &&
            !task.description.toLowerCase().contains(
              query.trim().toLowerCase(),
            )) {
          return false;
        }
        return true;
      }).toList();

      final overdue = allTasks
          .where(
            (task) =>
                task.dueDate != null &&
                DateTime.parse(task.dueDate!).isBefore(today),
          )
          .toList();
      final todayTasks = allTasks
          .where(
            (task) =>
                task.dueDate != null &&
                DateUtils.isSameDay(DateTime.parse(task.dueDate!), today),
          )
          .toList();
      final futureDates =
          allTasks
              .where(
                (task) =>
                    task.dueDate != null &&
                    DateTime.parse(task.dueDate!).isAfter(today),
              )
              .map((task) => task.dueDate!)
              .toSet()
              .toList()
            ..sort();
      final noDate = allTasks.where((task) => task.dueDate == null).toList();
      void sortTasks(List<ProjectTask> tasks) => tasks.sort((a, b) {
        final timeCompare = (a.dueTime ?? '99:99').compareTo(
          b.dueTime ?? '99:99',
        );
        return timeCompare == 0
            ? a.title.toLowerCase().compareTo(b.title.toLowerCase())
            : timeCompare;
      });
      sortTasks(overdue);
      sortTasks(todayTasks);
      for (final date in futureDates) {
        sortTasks(allTasks.where((t) => t.dueDate == date).toList());
      }
      sortTasks(noDate);

      final groups = <(String, List<ProjectTask>)>[
        if (overdue.isNotEmpty) (strings.overdue, overdue),
        if (todayTasks.isNotEmpty) (strings.today, todayTasks),
        for (final date in futureDates)
          (
            upcomingDateLabel(context, strings, date),
            allTasks.where((t) => t.dueDate == date).toList()..sort(
              (a, b) => (a.dueTime ?? '99:99').compareTo(b.dueTime ?? '99:99'),
            ),
          ),
        if (noDate.isNotEmpty) (strings.noDate, noDate),
      ];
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
                        hintText: strings.searchTasks,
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
                        _FilterChip(label: strings.allTypes, onTap: () {}),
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
                          allTasks.isEmpty
                              ? strings.noUpcoming
                              : strings.noMatchingTasks,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: mutedText),
                        ),
                      ),
                    ),
                  for (final (heading, tasks) in groups) ...[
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
                            child: Text('${tasks.length}'),
                          ),
                        ],
                      ),
                    ),
                    for (final task in tasks)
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
