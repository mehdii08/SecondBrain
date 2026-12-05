import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import '../domain/recurrence_projection.dart';
import 'design.dart';
import 'date_presentation.dart';
import 'event_editor.dart';
import 'project_tasks.dart';
import 'recurrence_editor.dart';

enum _CalendarView { day, threeDay, week, month }

enum _CalendarTypeFilter { all, tasks, events }

enum _CalendarTaskStatusFilter { active, all, toDo, inProgress, done, skipped }

class CalendarPage extends StatefulWidget {
  const CalendarPage({
    super.key,
    required this.organization,
    this.projectId,
    this.title,
  });

  final OrganizationController organization;
  final String? projectId;
  final String? title;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  static const _firstHour = 0;
  static const _lastHour = 23;
  static const _hourHeight = 76.0;
  final _timeController = ScrollController();
  late DateTime _selectedDate = _day(DateTime.now());
  _CalendarView _view = _CalendarView.threeDay;
  String _projectFilter = _allFilterValue;
  String _areaFilter = _allFilterValue;
  _CalendarTypeFilter _typeFilter = _CalendarTypeFilter.all;
  _CalendarTaskStatusFilter _taskStatusFilter =
      _CalendarTaskStatusFilter.active;
  Timer? _clock;
  List<TaskOccurrenceProjection> _projectedTasks = const [];
  List<EventOccurrenceProjection> _projectedEvents = const [];

  static const _allFilterValue = '__all__';
  static const _inboxFilterValue = '__inbox__';
  static const _noAreaFilterValue = '__no_area__';

  DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToTime());
  }

  @override
  void dispose() {
    _clock?.cancel();
    _timeController.dispose();
    super.dispose();
  }

  DateTime _weekStart(DateTime date) =>
      AppDatePresentation.weekStart(context, date);

  List<DateTime> get _visibleDates => switch (_view) {
    _CalendarView.day => [_selectedDate],
    _CalendarView.threeDay => List.generate(
      3,
      (index) => _selectedDate.add(Duration(days: index)),
    ),
    _CalendarView.week => List.generate(
      7,
      (index) => _weekStart(_selectedDate).add(Duration(days: index)),
    ),
    _CalendarView.month => const [],
  };

  DateTime get _projectionStart => _view == _CalendarView.month
      ? AppDatePresentation.monthStart(context, _selectedDate)
      : _visibleDates.first;

  DateTime get _projectionEnd => _view == _CalendarView.month
      ? AppDatePresentation.monthStart(context, _selectedDate, offset: 2).add(
          Duration(
            days:
                AppDatePresentation.monthLength(
                  context,
                  AppDatePresentation.monthStart(
                    context,
                    _selectedDate,
                    offset: 2,
                  ),
                ) -
                1,
          ),
        )
      : _visibleDates.last;

  void _shift(int direction) {
    setState(() {
      _selectedDate = switch (_view) {
        _CalendarView.day => _selectedDate.add(Duration(days: direction)),
        _CalendarView.threeDay => _selectedDate.add(
          Duration(days: direction * 3),
        ),
        _CalendarView.week => _selectedDate.add(Duration(days: direction * 7)),
        _CalendarView.month => AppDatePresentation.shiftMonth(
          context,
          _selectedDate,
          direction,
        ),
      };
    });
  }

  void _goToNow() {
    setState(() => _selectedDate = _day(DateTime.now()));
    _scrollToTime();
  }

  void _scrollToTime() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_timeController.hasClients || _view == _CalendarView.month) return;
      final now = DateTime.now();
      final isToday = _day(now) == _selectedDate;
      final minutes = isToday ? now.hour * 60 + now.minute : 10 * 60;
      final target = ((minutes - _firstHour * 60) / 60 - 4.5) * _hourHeight;
      _timeController.jumpTo(
        target.clamp(0, _timeController.position.maxScrollExtent),
      );
    });
  }

  bool get _showsTasks => _typeFilter != _CalendarTypeFilter.events;

  bool get _showsEvents => _typeFilter != _CalendarTypeFilter.tasks;

  bool get _hasActiveFilters =>
      _projectFilter != _allFilterValue ||
      _areaFilter != _allFilterValue ||
      _typeFilter != _CalendarTypeFilter.all ||
      _taskStatusFilter != _CalendarTaskStatusFilter.active;

  bool _matchesPlacement(String? itemProjectId) {
    if (widget.projectId != null) return itemProjectId == widget.projectId;
    if (_projectFilter == _inboxFilterValue && itemProjectId != null) {
      return false;
    }
    if (_projectFilter != _allFilterValue &&
        _projectFilter != _inboxFilterValue &&
        itemProjectId != _projectFilter) {
      return false;
    }
    if (_areaFilter == _allFilterValue) return true;
    if (itemProjectId == null) return false;
    final project = widget.organization.projects
        .where((candidate) => candidate.id == itemProjectId)
        .firstOrNull;
    if (project == null) return false;
    return _areaFilter == _noAreaFilterValue
        ? project.areaId == null
        : project.areaId == _areaFilter;
  }

  bool _matchesTaskStatus(TaskStatus status) => switch (_taskStatusFilter) {
    _CalendarTaskStatusFilter.active =>
      status != TaskStatus.done && status != TaskStatus.skipped,
    _CalendarTaskStatusFilter.all => true,
    _CalendarTaskStatusFilter.toDo => status == TaskStatus.toDo,
    _CalendarTaskStatusFilter.inProgress => status == TaskStatus.inProgress,
    _CalendarTaskStatusFilter.done => status == TaskStatus.done,
    _CalendarTaskStatusFilter.skipped => status == TaskStatus.skipped,
  };

  Iterable<TaskOccurrenceProjection> get _visibleTasks => _showsTasks
      ? _projectedTasks.where(
          (task) =>
              _matchesPlacement(task.series.projectId) &&
              _matchesTaskStatus(task.status),
        )
      : const <TaskOccurrenceProjection>[];

  Iterable<EventOccurrenceProjection> get _visibleEvents => _showsEvents
      ? _projectedEvents.where(
          (event) => _matchesPlacement(event.series.projectId),
        )
      : const <EventOccurrenceProjection>[];

  String _statusFilterLabel(
    AppLocalizations strings,
    _CalendarTaskStatusFilter filter,
  ) => switch (filter) {
    _CalendarTaskStatusFilter.active => strings.activeTasks,
    _CalendarTaskStatusFilter.all => strings.allStatuses,
    _CalendarTaskStatusFilter.toDo => strings.taskStatusToDo,
    _CalendarTaskStatusFilter.inProgress => strings.inProgress,
    _CalendarTaskStatusFilter.done => strings.taskStatusDone,
    _CalendarTaskStatusFilter.skipped => strings.taskStatusSkipped,
  };

  Future<String?> _chooseFilterValue(
    BuildContext sheetContext, {
    required String title,
    required String selected,
    required List<(String, String)> options,
  }) => showModalBottomSheet<String>(
    context: sheetContext,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: appPageColor(context),
    builder: (context) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeading(title: title, onClose: () => Navigator.pop(context)),
          for (final (value, label) in options)
            ListTile(
              title: Text(label),
              trailing: selected == value
                  ? Icon(Icons.check, color: brandBlue)
                  : null,
              onTap: () => Navigator.pop(context, value),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );

  String _projectFilterLabel(AppLocalizations strings, String value) {
    if (value == _allFilterValue) return strings.allProjects;
    if (value == _inboxFilterValue) return strings.inbox;
    return widget.organization.projects
            .where((project) => project.id == value)
            .firstOrNull
            ?.name ??
        strings.allProjects;
  }

  String _areaFilterLabel(AppLocalizations strings, String value) {
    if (value == _allFilterValue) return strings.allAreas;
    if (value == _noAreaFilterValue) return strings.noArea;
    return widget.organization.areas
            .where((area) => area.id == value)
            .firstOrNull
            ?.name ??
        strings.allAreas;
  }

  Future<void> _openFilters(AppLocalizations strings) async {
    var projectFilter = _projectFilter;
    var areaFilter = _areaFilter;
    var typeFilter = _typeFilter;
    var taskStatusFilter = _taskStatusFilter;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          Future<void> pickProject() async {
            final value = await _chooseFilterValue(
              sheetContext,
              title: strings.project,
              selected: projectFilter,
              options: [
                (_allFilterValue, strings.allProjects),
                (_inboxFilterValue, strings.inbox),
                for (final project in widget.organization.projects.where(
                  (project) => !project.isArchived,
                ))
                  (project.id, project.name),
              ],
            );
            if (value != null) setSheetState(() => projectFilter = value);
          }

          Future<void> pickArea() async {
            final value = await _chooseFilterValue(
              sheetContext,
              title: strings.area,
              selected: areaFilter,
              options: [
                (_allFilterValue, strings.allAreas),
                for (final area in widget.organization.areas)
                  (area.id, area.name),
                (_noAreaFilterValue, strings.noArea),
              ],
            );
            if (value != null) setSheetState(() => areaFilter = value);
          }

          Future<void> pickType() async {
            final value = await _chooseFilterValue(
              sheetContext,
              title: strings.allTypes,
              selected: typeFilter.name,
              options: [
                (_CalendarTypeFilter.all.name, strings.allTypes),
                (_CalendarTypeFilter.tasks.name, strings.tasks),
                (_CalendarTypeFilter.events.name, strings.events),
              ],
            );
            if (value != null) {
              setSheetState(
                () => typeFilter = _CalendarTypeFilter.values.byName(value),
              );
            }
          }

          Future<void> pickStatus() async {
            final value = await _chooseFilterValue(
              sheetContext,
              title: strings.status,
              selected: taskStatusFilter.name,
              options: [
                for (final filter in _CalendarTaskStatusFilter.values)
                  (filter.name, _statusFilterLabel(strings, filter)),
              ],
            );
            if (value != null) {
              setSheetState(
                () => taskStatusFilter = _CalendarTaskStatusFilter.values
                    .byName(value),
              );
            }
          }

          Widget filterRow({
            required String title,
            required String value,
            required VoidCallback onTap,
          }) => ListTile(
            title: Text(title),
            subtitle: Text(value),
            trailing: Icon(Icons.chevron_right),
            onTap: onTap,
          );

          return SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SheetHeading(
                  title: strings.calendarFilters,
                  onClose: () => Navigator.pop(sheetContext),
                ),
                if (widget.projectId == null) ...[
                  filterRow(
                    title: strings.project,
                    value: _projectFilterLabel(strings, projectFilter),
                    onTap: pickProject,
                  ),
                  filterRow(
                    title: strings.area,
                    value: _areaFilterLabel(strings, areaFilter),
                    onTap: pickArea,
                  ),
                ],
                filterRow(
                  title: strings.allTypes,
                  value: switch (typeFilter) {
                    _CalendarTypeFilter.all => strings.allTypes,
                    _CalendarTypeFilter.tasks => strings.tasks,
                    _CalendarTypeFilter.events => strings.events,
                  },
                  onTap: pickType,
                ),
                filterRow(
                  title: strings.status,
                  value: _statusFilterLabel(strings, taskStatusFilter),
                  onTap: pickStatus,
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: () => setSheetState(() {
                          projectFilter = _allFilterValue;
                          areaFilter = _allFilterValue;
                          typeFilter = _CalendarTypeFilter.all;
                          taskStatusFilter = _CalendarTaskStatusFilter.active;
                        }),
                        child: Text(strings.clearFilters),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          setState(() {
                            _projectFilter = projectFilter;
                            _areaFilter = areaFilter;
                            _typeFilter = typeFilter;
                            _taskStatusFilter = taskStatusFilter;
                          });
                        },
                        child: Text(strings.apply),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _create(BuildContext context, String type) async {
    if (type == 'task') {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 430),
        backgroundColor: appPageColor(context),
        builder: (_) => TaskCaptureSheet(
          projectId: widget.projectId,
          organization: widget.organization,
        ),
      );
    } else {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 430),
        backgroundColor: appPageColor(context),
        builder: (_) => EventEditorSheet(
          organization: widget.organization,
          initialDate: _selectedDate,
          initialProjectId: widget.projectId,
        ),
      );
    }
  }

  Future<void> _editTask(
    BuildContext context,
    TaskOccurrenceProjection occurrence,
  ) async {
    final task = occurrence.series;
    TaskOccurrenceProjection? selectedOccurrence;
    if (occurrence.isRecurring) {
      final scope = await showRecurrenceScopePicker(
        context,
        deleting: false,
        canChooseOccurrence: true,
      );
      if (scope == null || !context.mounted) return;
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
        organization: widget.organization,
        task: task,
        occurrence: selectedOccurrence,
      ),
    );
  }

  Future<void> _editEvent(
    BuildContext context,
    EventOccurrenceProjection occurrence,
  ) async {
    final event = occurrence.series;
    EventOccurrenceProjection? selectedOccurrence;
    if (occurrence.isRecurring) {
      final scope = await showRecurrenceScopePicker(
        context,
        deleting: false,
        canChooseOccurrence: true,
      );
      if (scope == null || !context.mounted) return;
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

  String _viewLabel(AppLocalizations strings, _CalendarView view) =>
      switch (view) {
        _CalendarView.day => strings.dayView,
        _CalendarView.threeDay => strings.threeDayView,
        _CalendarView.week => strings.weekView,
        _CalendarView.month => strings.monthView,
      };

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final localizations = MaterialLocalizations.of(context);
      _projectedTasks = projectTaskOccurrences(
        tasks: widget.organization.tasks,
        exceptions: widget.organization.occurrences,
        from: _projectionStart,
        through: _projectionEnd,
      );
      _projectedEvents = projectEventOccurrences(
        events: widget.organization.events,
        exceptions: widget.organization.occurrences,
        from: _projectionStart,
        through: _projectionEnd,
      );
      final projectId = widget.projectId;
      final showEmptyEvents =
          projectId != null &&
          _showsEvents &&
          !widget.organization.events.any(
            (event) => event.projectId == projectId,
          );
      return Scaffold(
        appBar: AppBar(
          backgroundColor: appPageColor(context),
          leading: widget.projectId == null
              ? null
              : IconButton(
                  icon: Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                ),
          title: Text(widget.title ?? strings.calendar),
          actions: [
            IconButton(
              tooltip: strings.goToNow,
              icon: Icon(Icons.event_available_outlined),
              onPressed: _goToNow,
            ),
            IconButton(
              tooltip: strings.calendarFilters,
              icon: Icon(
                _hasActiveFilters
                    ? Icons.filter_alt
                    : Icons.filter_alt_outlined,
                color: _hasActiveFilters ? brandBlue : null,
              ),
              onPressed: () => _openFilters(strings),
            ),
            PopupMenuButton<_CalendarView>(
              tooltip: strings.calendarView,
              icon: Icon(switch (_view) {
                _CalendarView.day => Icons.calendar_view_day_outlined,
                _CalendarView.threeDay => Icons.view_week_outlined,
                _CalendarView.week => Icons.calendar_view_week_outlined,
                _CalendarView.month => Icons.calendar_month_outlined,
              }),
              onSelected: (value) {
                setState(() => _view = value);
                _scrollToTime();
              },
              itemBuilder: (_) => [
                for (final view in _CalendarView.values)
                  PopupMenuItem(
                    value: view,
                    child: Row(
                      children: [
                        Expanded(child: Text(_viewLabel(strings, view))),
                        if (_view == view) Icon(Icons.check, size: 18),
                      ],
                    ),
                  ),
              ],
            ),
            PopupMenuButton<String>(
              icon: Icon(Icons.add, size: 31),
              onSelected: (type) => _create(context, type),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'task', child: Text(strings.newTask)),
                PopupMenuItem(value: 'event', child: Text(strings.newEvent)),
              ],
            ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final calendar = GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity;
                if (velocity != null && velocity != 0) {
                  _shift(velocity < 0 ? 1 : -1);
                }
              },
              child: _view == _CalendarView.month
                  ? _buildMonth(context, localizations, constraints.maxWidth)
                  : Column(
                      children: [
                        _buildDateStrip(context, localizations),
                        _buildDayHeaders(context, constraints.maxWidth),
                        _buildAllDayRow(context, strings, constraints.maxWidth),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 12),
                            child: _buildTimeGrid(
                              context,
                              localizations,
                              constraints.maxWidth,
                            ),
                          ),
                        ),
                      ],
                    ),
            );
            return Column(
              children: [
                if (showEmptyEvents)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * .42,
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        12,
                        8,
                        12,
                        8,
                      ),
                      child: ContentEmptyState(
                        message: strings.noEventsInProject,
                        actionLabel: strings.newEvent,
                        onAdd: () => _create(context, 'event'),
                      ),
                    ),
                  ),
                Expanded(key: const ValueKey('calendar-grid'), child: calendar),
              ],
            );
          },
        ),
      );
    },
  );

  Widget _buildDateStrip(
    BuildContext context,
    MaterialLocalizations localizations,
  ) {
    final weekStart = _weekStart(_selectedDate);
    final days = List.generate(7, (i) => weekStart.add(Duration(days: i)));
    final weekdays = localizations.narrowWeekdays;
    final today = _day(DateTime.now());
    final rangeEnd = _selectedDate.add(const Duration(days: 3));
    return SizedBox(
      height: 58,
      child: Row(
        children: [
          for (final date in days)
            Expanded(
              child: Builder(
                builder: (context) {
                  final isInThreeDayRange =
                      _view == _CalendarView.threeDay &&
                      !date.isBefore(_selectedDate) &&
                      date.isBefore(rangeEnd);
                  final isToday = _day(date) == today;
                  final isSelected = _day(date) == _selectedDate;
                  return InkWell(
                    onTap: () => setState(() => _selectedDate = date),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isInThreeDayRange
                            ? const Color(0xFFE2E2E8)
                            : null,
                        borderRadius: BorderRadius.horizontal(
                          left: isInThreeDayRange && isSelected
                              ? const Radius.circular(20)
                              : Radius.zero,
                          right:
                              isInThreeDayRange &&
                                  _day(date) ==
                                      _day(
                                        rangeEnd.subtract(
                                          const Duration(days: 1),
                                        ),
                                      )
                              ? const Radius.circular(20)
                              : Radius.zero,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(weekdays[(date.weekday) % 7]),
                          const SizedBox(height: 3),
                          _DateCircle(
                            label: AppDatePresentation.localizeDigits(
                              context,
                              '${AppDatePresentation.dayNumber(context, date)}',
                            ),
                            selected: isToday || isSelected,
                            selectedColor: isToday ? brandBlue : Colors.black,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayHeaders(BuildContext context, double width) {
    final dates = _visibleDates;
    final gutter = 56.0;
    final columnWidth = (width - gutter) / dates.length;
    final monthYear = AppDatePresentation.formatMonthYear(
      context,
      _selectedDate,
    ).split(' ');
    final shortMonth = monthYear.first.length > 3
        ? monthYear.first.substring(0, 3)
        : monthYear.first;
    return SizedBox(
      height: 58,
      child: Row(
        children: [
          SizedBox(
            width: gutter,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 10),
                child: Text(
                  '$shortMonth\n${monthYear.last}',
                  maxLines: 2,
                  style: TextStyle(fontSize: 10, color: appMutedText(context)),
                ),
              ),
            ),
          ),
          for (final date in dates)
            SizedBox(
              width: columnWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppDatePresentation.weekday(context, date),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      color: _day(date) == _day(DateTime.now())
                          ? brandBlue
                          : null,
                      fontSize: 11,
                    ),
                  ),
                  _DateCircle(
                    label: AppDatePresentation.localizeDigits(
                      context,
                      '${AppDatePresentation.dayNumber(context, date)}',
                    ),
                    selected:
                        _day(date) == _selectedDate ||
                        _day(date) == _day(DateTime.now()),
                    selectedColor: _day(date) == _day(DateTime.now())
                        ? brandBlue
                        : Colors.black,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _allDayItems(DateTime date) {
    final day = _day(date);
    final items = <Widget>[];
    for (final task in _visibleTasks.where(
      (task) => task.date == _dateKey(day) && task.series.dueTime == null,
    )) {
      items.add(
        _CalendarPill(
          title: task.title,
          color: const Color(0xFF71717A),
          onTap: () => _editTask(context, task),
        ),
      );
    }
    for (final event in _visibleEvents.where(
      (event) =>
          event.series.allDay &&
          _dateKey(day).compareTo(event.startDate) >= 0 &&
          _dateKey(day).compareTo(event.endDate) <= 0,
    )) {
      items.add(
        _CalendarPill(
          title: event.title,
          color: Color(event.series.colorValue),
          onTap: () => _editEvent(context, event),
        ),
      );
    }
    return items;
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Widget _buildAllDayRow(
    BuildContext context,
    AppLocalizations strings,
    double width,
  ) {
    final dates = _visibleDates;
    final gutter = 56.0;
    final col = (width - gutter) / dates.length;
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          SizedBox(
            width: gutter,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 10, top: 8),
                child: Text(strings.allDay, style: TextStyle(fontSize: 10)),
              ),
            ),
          ),
          for (final date in dates)
            SizedBox(
              width: col,
              child: Container(
                decoration: BoxDecoration(
                  color: _day(date) == _selectedDate
                      ? const Color(0xFFEAF2FF)
                      : null,
                  border: Border(
                    left: BorderSide(
                      color: Colors.black12.withValues(alpha: .08),
                    ),
                  ),
                ),
                padding: const EdgeInsets.all(2),
                child: SingleChildScrollView(
                  child: Column(children: _allDayItems(date)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeGrid(
    BuildContext context,
    MaterialLocalizations localizations,
    double width,
  ) {
    final dates = _visibleDates;
    final gutter = 56.0;
    final col = (width - gutter) / dates.length;
    final totalHeight = (_lastHour - _firstHour + 1) * _hourHeight;
    final now = DateTime.now();
    final showNow = dates.any((date) => _day(date) == _day(now));
    final nowTop =
        (now.hour * 60 + now.minute - _firstHour * 60) / 60 * _hourHeight;
    return SingleChildScrollView(
      controller: _timeController,
      child: SizedBox(
        height: totalHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: gutter,
              child: Stack(
                children: [
                  for (var hour = _firstHour; hour <= _lastHour; hour++)
                    Positioned(
                      top: (hour - _firstHour) * _hourHeight + 4,
                      left: 8,
                      child: Text(
                        localizations.formatTimeOfDay(
                          TimeOfDay(hour: hour % 24, minute: 0),
                        ),
                        style: TextStyle(
                          fontSize: 11,
                          color: appMutedText(context),
                        ),
                      ),
                    ),
                  if (showNow && nowTop >= 0 && nowTop <= totalHeight)
                    Positioned(
                      top: nowTop - 9,
                      left: 2,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: brandBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Text(
                            localizations.formatTimeOfDay(
                              TimeOfDay.fromDateTime(now),
                            ),
                            style: TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Row(
                    children: [
                      for (final date in dates)
                        SizedBox(
                          width: col,
                          height: totalHeight,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: ColoredBox(
                                  color: _day(date) == _selectedDate
                                      ? const Color(0xFFEAF2FF)
                                      : Colors.transparent,
                                ),
                              ),
                              for (
                                var hour = _firstHour;
                                hour <= _lastHour;
                                hour++
                              )
                                Positioned(
                                  top: (hour - _firstHour) * _hourHeight,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    height: 1,
                                    color: Colors.black12.withValues(
                                      alpha: .08,
                                    ),
                                  ),
                                ),
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border(
                                      left: BorderSide(
                                        color: Colors.black12.withValues(
                                          alpha: .08,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              ..._timedItemWidgets(context, date, totalHeight),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (showNow && nowTop >= 0 && nowTop <= totalHeight)
                    Positioned(
                      top: nowTop,
                      left: 0,
                      right: 0,
                      child: Container(height: 2, color: brandBlue),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _timedItemWidgets(
    BuildContext context,
    DateTime date,
    double height,
  ) {
    final key = _dateKey(date);
    final result = <Widget>[];
    for (final task in _visibleTasks.where(
      (task) => task.date == key && task.series.dueTime != null,
    )) {
      final pieces = task.series.dueTime!.split(':');
      final minutes = int.parse(pieces[0]) * 60 + int.parse(pieces[1]);
      final top = (minutes - _firstHour * 60) / 60 * _hourHeight;
      if (top < 0 || top >= height) continue;
      result.add(
        Positioned(
          top: top,
          left: 4,
          right: 4,
          height: 40,
          child: _CalendarEventBlock(
            title: task.title,
            color: const Color(0xFFE53935),
            onTap: () => _editTask(context, task),
          ),
        ),
      );
    }
    for (final event in _visibleEvents.where(
      (event) =>
          !event.series.allDay &&
          key.compareTo(event.startDate) >= 0 &&
          key.compareTo(event.endDate) <= 0 &&
          event.series.startTime != null &&
          event.series.endTime != null,
    )) {
      final startParts = event.series.startTime!.split(':');
      final endParts = event.series.endTime!.split(':');
      final start = event.startDate == key
          ? int.parse(startParts[0]) * 60 + int.parse(startParts[1])
          : _firstHour * 60;
      final end = event.endDate == key
          ? int.parse(endParts[0]) * 60 + int.parse(endParts[1])
          : 24 * 60;
      final top = (start - _firstHour * 60) / 60 * _hourHeight;
      final blockHeight = ((end - start) / 60 * _hourHeight)
          .clamp(34.0, height)
          .toDouble();
      if (top < 0 || top >= height) continue;
      result.add(
        Positioned(
          top: top,
          left: 4,
          right: 4,
          height: blockHeight,
          child: _CalendarEventBlock(
            title: event.title,
            color: Color(event.series.colorValue),
            onTap: () => _editEvent(context, event),
          ),
        ),
      );
    }
    return result;
  }

  Widget _buildMonth(
    BuildContext context,
    MaterialLocalizations localizations,
    double width,
  ) {
    final month = AppDatePresentation.monthStart(context, _selectedDate);
    final col = width / 7;
    final weekdays = localizations.narrowWeekdays;
    final months = List.generate(
      3,
      (index) => AppDatePresentation.monthStart(context, month, offset: index),
    );
    return ListView(
      key: ValueKey('month-${month.year}-${month.month}'),
      padding: const EdgeInsetsDirectional.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
          child: Row(
            children: [
              IconButton(
                onPressed: () => _shift(-1),
                icon: Icon(Icons.chevron_left),
                tooltip: localizations.previousMonthTooltip,
              ),
              Expanded(
                child: Text(
                  AppDatePresentation.formatMonthYear(context, month),
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w500),
                ),
              ),
              IconButton(
                onPressed: () => _shift(1),
                icon: Icon(Icons.chevron_right),
                tooltip: localizations.nextMonthTooltip,
              ),
            ],
          ),
        ),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              SizedBox(
                width: col,
                child: Center(
                  child: Text(
                    weekdays[(_weekStart(month)
                            .add(Duration(days: i))
                            .weekday) %
                        7],
                    style: TextStyle(
                      fontSize: 10,
                      color: appMutedText(context),
                    ),
                  ),
                ),
              ),
          ],
        ),
        for (final shownMonth in months) ...[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 16, 12, 4),
            child: Text(
              AppDatePresentation.formatMonthYear(context, shownMonth),
              style: TextStyle(fontSize: 20),
            ),
          ),
          _monthGrid(context, shownMonth, col),
        ],
      ],
    );
  }

  Widget _monthGrid(BuildContext context, DateTime month, double col) {
    final first = _weekStart(month);
    final daysBefore = month.difference(first).inDays;
    final rowCount =
        ((daysBefore + AppDatePresentation.monthLength(context, month)) / 7)
            .ceil()
            .clamp(4, 6);
    return Column(
      children: [
        for (var row = 0; row < rowCount; row++)
          SizedBox(
            height: 88,
            child: Row(
              children: [
                for (var column = 0; column < 7; column++)
                  _monthCell(
                    context,
                    first.add(Duration(days: row * 7 + column)),
                    col,
                    month,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _monthCell(
    BuildContext context,
    DateTime date,
    double width,
    DateTime month,
  ) {
    final sameMonth = AppDatePresentation.isSameMonth(context, date, month);
    final isSelected = _day(date) == _selectedDate;
    final isToday = _day(date) == _day(DateTime.now());
    final key = _dateKey(date);
    final labels = <(String, Color)>[];
    for (final event in _visibleEvents.where(
      (item) =>
          key.compareTo(item.startDate) >= 0 &&
          key.compareTo(item.endDate) <= 0,
    )) {
      labels.add((event.title, Color(event.series.colorValue)));
    }
    for (final task in _visibleTasks.where((item) => item.date == key)) {
      labels.add((
        task.title,
        task.series.dueTime == null
            ? const Color(0xFF71717A)
            : const Color(0xFFE53935),
      ));
    }
    return InkWell(
      onTap: () => setState(() {
        _selectedDate = date;
        _view = _CalendarView.day;
      }),
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEAF2FF) : null,
          border: Border.all(color: Colors.black12.withValues(alpha: .08)),
        ),
        padding: const EdgeInsets.all(3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: AlignmentDirectional.topCenter,
              child: _DateCircle(
                label: AppDatePresentation.localizeDigits(
                  context,
                  '${AppDatePresentation.dayNumber(context, date)}',
                ),
                selected: isToday || isSelected,
                selectedColor: isToday ? brandBlue : Colors.black,
                muted: !sameMonth,
                small: true,
              ),
            ),
            for (final item in labels.take(2))
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                decoration: BoxDecoration(
                  color: item.$2.withValues(alpha: .25),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  item.$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 9),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DateCircle extends StatelessWidget {
  const _DateCircle({
    required this.label,
    required this.selected,
    this.muted = false,
    this.small = false,
    this.selectedColor = brandBlue,
  });
  final String label;
  final bool selected;
  final bool muted;
  final bool small;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) => Container(
    width: small ? 28 : 32,
    height: small ? 28 : 32,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: selected ? selectedColor : null,
      shape: BoxShape.circle,
    ),
    child: Text(
      label,
      style: TextStyle(
        color: selected
            ? Colors.white
            : muted
            ? appMutedText(context)
            : null,
      ),
    ),
  );
}

class _CalendarPill extends StatelessWidget {
  const _CalendarPill({
    required this.title,
    required this.color,
    required this.onTap,
  });
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 10),
      ),
    ),
  );
}

class _CalendarEventBlock extends StatelessWidget {
  const _CalendarEventBlock({
    required this.title,
    required this.color,
    required this.onTap,
  });
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color.withValues(alpha: .12),
    borderRadius: BorderRadius.circular(5),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(5),
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: color, width: 3)),
          borderRadius: BorderRadius.circular(5),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        child: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: color, fontSize: 11),
        ),
      ),
    ),
  );
}
