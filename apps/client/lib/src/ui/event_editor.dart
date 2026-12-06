import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import '../domain/recurrence.dart';
import '../domain/recurrence_projection.dart';
import 'design.dart';
import 'date_presentation.dart';
import 'recurrence_editor.dart';
import 'reminder_picker.dart';
import 'folders_page.dart';
import 'tags_page.dart';

class EventEditorSheet extends StatefulWidget {
  const EventEditorSheet({
    super.key,
    required this.organization,
    this.event,
    this.occurrence,
    this.initialDate,
    this.initialProjectId,
    this.fixedPlacement = false,
    this.linkTo,
  });

  final OrganizationController organization;
  final CalendarEvent? event;
  final EventOccurrenceProjection? occurrence;
  final DateTime? initialDate;
  final String? initialProjectId;
  final bool fixedPlacement;
  final ContentReference? linkTo;

  @override
  State<EventEditorSheet> createState() => _EventEditorSheetState();
}

class _EventEditorSheetState extends State<EventEditorSheet> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  late bool allDay;
  late DateTime startDate;
  late DateTime endDate;
  late TimeOfDay startTime;
  late TimeOfDay endTime;
  late int colorValue;
  RecurrenceRule? recurrenceRule;
  List<int> reminderOffsetsMinutes = const [];
  String? projectId;
  String? folderId;
  List<String> tagIds = const [];
  bool saving = false;
  bool titleError = false;

  static const colors = <int>[
    0xFFE53935,
    0xFFF97316,
    0xFFEAB308,
    0xFF22C55E,
    0xFF14B8A6,
    0xFF3B82F6,
    0xFFA855F7,
  ];

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    final now = DateTime.now();
    final roundedHour = now.minute == 0 ? now.hour : now.hour + 1;
    final defaultStart = TimeOfDay(hour: roundedHour % 24, minute: 0);
    final defaultDate =
        widget.initialDate ??
        DateTime(now.year, now.month, now.day + roundedHour ~/ 24);
    titleController.text = widget.occurrence?.title ?? event?.title ?? '';
    descriptionController.text = event?.description ?? '';
    projectId = event?.projectId ?? widget.initialProjectId;
    folderId = event?.folderId;
    tagIds = List.of(event?.tagIds ?? const []);
    allDay = event?.allDay ?? false;
    startDate =
        _parseDate(widget.occurrence?.startDate ?? event?.startDate) ??
        defaultDate;
    endDate =
        _parseDate(widget.occurrence?.endDate ?? event?.endDate) ?? startDate;
    startTime = _parseTime(event?.startTime) ?? defaultStart;
    endTime = _parseTime(event?.endTime) ?? _suggestEndTime(startTime);
    colorValue = event?.colorValue ?? colors[5];
    recurrenceRule = event?.recurrenceRule;
    reminderOffsetsMinutes = List.of(event?.reminderOffsetsMinutes ?? const []);
  }

  DateTime? _parseDate(String? value) =>
      value == null ? null : DateTime.tryParse(value);

  TimeOfDay? _parseTime(String? value) {
    if (value == null) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _timeString(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  TimeOfDay _suggestEndTime(TimeOfDay start) {
    final minutes = (start.hour * 60 + start.minute + 60).clamp(
      0,
      23 * 60 + 59,
    );
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> editReminder(int currentOffset) async {
    final value = await showReminderOffsetEditor(
      context,
      currentMinutes: currentOffset,
    );
    if (value == null || !mounted) return;
    final updated =
        reminderOffsetsMinutes
            .where((offset) => offset != currentOffset)
            .toSet()
          ..add(value);
    setState(() => reminderOffsetsMinutes = updated.toList()..sort());
  }

  void removeReminder(int offset) {
    setState(() {
      reminderOffsetsMinutes = reminderOffsetsMinutes
          .where((value) => value != offset)
          .toList();
    });
  }

  Future<void> chooseProject() async {
    final selected = await showModalBottomSheet<String?>(
      context: context,
      backgroundColor: appPageColor(context),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(title: Text(AppLocalizations.of(context).chooseProject)),
            ListTile(
              leading: Icon(Icons.inbox_outlined),
              title: Text(AppLocalizations.of(context).inbox),
              trailing: projectId == null ? Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, ''),
            ),
            for (final area in widget.organization.areas)
              if (widget.organization.projects.any(
                (p) => p.areaId == area.id,
              )) ...[
                ListTile(title: Text(area.name), dense: true),
                for (final project in widget.organization.projects.where(
                  (p) => p.areaId == area.id,
                ))
                  ListTile(
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 32,
                      end: 16,
                    ),
                    title: Text(project.name),
                    trailing: projectId == project.id
                        ? Icon(Icons.check, color: brandBlue)
                        : null,
                    onTap: () => Navigator.pop(context, project.id),
                  ),
              ],
            if (widget.organization.projects.any((p) => p.areaId == null))
              ListTile(
                title: Text(AppLocalizations.of(context).unsortedProjects),
                dense: true,
              ),
            for (final project in widget.organization.projects.where(
              (p) => p.areaId == null,
            ))
              ListTile(
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 32,
                  end: 16,
                ),
                title: Text(project.name),
                trailing: projectId == project.id
                    ? Icon(Icons.check, color: brandBlue)
                    : null,
                onTap: () => Navigator.pop(context, project.id),
              ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      final nextProjectId = selected.isEmpty ? null : selected;
      final currentProjectId = projectId;
      final nextTagIds = currentProjectId == nextProjectId
          ? tagIds
          : await showProjectTagMoveOptions(
              context,
              widget.organization,
              tagIds: tagIds,
              destinationProjectId: nextProjectId,
            );
      if (nextTagIds == null || !mounted) return;
      setState(() {
        projectId = nextProjectId;
        if (nextProjectId != currentProjectId) folderId = null;
        tagIds = nextTagIds;
      });
    }
  }

  Future<void> chooseFolder() async {
    final selectedProjectId = projectId;
    if (selectedProjectId == null) return;
    final choice = await showProjectFolderPicker(
      context,
      widget.organization,
      projectId: selectedProjectId,
      selectedFolderId: folderId,
    );
    if (choice != null && mounted) {
      setState(() => folderId = choice.folderId);
    }
  }

  Future<void> chooseDate({required bool start}) async {
    final current = start ? startDate : endDate;
    final value = await showAppDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      helpText: AppLocalizations.of(context).selectEventDate,
    );
    if (value != null && mounted) {
      setState(() {
        if (widget.occurrence != null) {
          // A date override for a single occurrence retains the series duration.
          final duration = endDate.difference(startDate);
          startDate = value;
          endDate = value.add(duration);
        } else {
          startDate = value;
          endDate = value;
        }
      });
    }
  }

  Future<void> chooseTime({required bool start}) async {
    final value = await showTimePicker(
      context: context,
      initialTime: start ? startTime : endTime,
    );
    if (value != null && mounted) {
      setState(() {
        if (start) {
          startTime = value;
          final startAt = DateTime(
            startDate.year,
            startDate.month,
            startDate.day,
            value.hour,
            value.minute,
          );
          final endAt = DateTime(
            endDate.year,
            endDate.month,
            endDate.day,
            endTime.hour,
            endTime.minute,
          );
          if (!endAt.isAfter(startAt)) {
            endTime = _suggestEndTime(value);
          }
        } else {
          endTime = value;
        }
      });
    }
  }

  Future<void> chooseRepeat() async {
    final selected = await showRepeatRulePicker(
      context,
      current: recurrenceRule,
      allowCompletionDate: false,
    );
    if (selected != null && mounted) {
      setState(() => recurrenceRule = selected.rule);
    }
  }

  Future<void> save() async {
    if (titleController.text.trim().isEmpty) {
      setState(() => titleError = true);
      return;
    }
    if (!allDay) {
      final start = DateTime(
        startDate.year,
        startDate.month,
        startDate.day,
        startTime.hour,
        startTime.minute,
      );
      final end = DateTime(
        endDate.year,
        endDate.month,
        endDate.day,
        endTime.hour,
        endTime.minute,
      );
      if (!end.isAfter(start)) {
        ScaffoldMessenger.of(context).showReplacingSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).eventEndBeforeStart),
          ),
        );
        return;
      }
    } else if (endDate.isBefore(startDate)) {
      ScaffoldMessenger.of(context).showReplacingSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).eventEndBeforeStart),
        ),
      );
      return;
    }

    setState(() => saving = true);
    try {
      final event = widget.event;
      if (event == null) {
        await widget.organization.createEvent(
          projectId: projectId,
          folderId: folderId,
          tagIds: tagIds,
          title: titleController.text,
          description: descriptionController.text,
          allDay: allDay,
          startDate: _dateString(startDate),
          endDate: _dateString(endDate),
          startTime: _timeString(startTime),
          endTime: _timeString(endTime),
          timeZoneOffsetMinutes: allDay
              ? 0
              : DateTime(
                  startDate.year,
                  startDate.month,
                  startDate.day,
                ).timeZoneOffset.inMinutes,
          colorValue: colorValue,
          recurrenceRule: recurrenceRule,
          reminderOffsetsMinutes: reminderOffsetsMinutes,
          linkTo: widget.linkTo,
        );
      } else if (widget.occurrence != null) {
        await widget.organization.saveEventOccurrenceEdits(
          widget.occurrence!,
          title: titleController.text,
          date: _dateString(startDate),
        );
      } else {
        await widget.organization.updateEvent(
          event.copyWith(
            projectId: projectId,
            folderId: folderId,
            tagIds: tagIds,
            title: titleController.text.trim(),
            description: descriptionController.text.trim(),
            allDay: allDay,
            startDate: _dateString(startDate),
            endDate: _dateString(endDate),
            startTime: allDay ? null : _timeString(startTime),
            endTime: allDay ? null : _timeString(endTime),
            timeZoneOffsetMinutes: allDay
                ? 0
                : DateTime(
                    startDate.year,
                    startDate.month,
                    startDate.day,
                  ).timeZoneOffset.inMinutes,
            colorValue: colorValue,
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

  Future<void> deleteCurrentEvent() async {
    final event = widget.event;
    if (event == null || saving) return;
    final strings = AppLocalizations.of(context);
    var scope = RecurrenceEditScope.series;
    if (event.recurrenceRule != null) {
      final selected = await showRecurrenceScopePicker(
        context,
        deleting: true,
        canChooseOccurrence: widget.occurrence != null,
      );
      if (selected == null || !mounted) return;
      scope = selected;
    }
    final message = scope == RecurrenceEditScope.occurrence
        ? strings.deleteOccurrenceConfirmation(event.title)
        : event.recurrenceRule != null
        ? strings.deleteSeriesConfirmation(event.title)
        : strings.deleteItemConfirmation(event.title);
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
        final deleted = await organization.deleteEventOccurrence(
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
        final exceptions = organization.occurrences
            .where(
              (item) =>
                  item.kind == RecurrenceItemKind.event &&
                  item.seriesId == event.id,
            )
            .toList();
        final references = await organization.deleteEventSeries(event);
        if (mounted) Navigator.pop(context);
        messenger.showReplacingSnackBar(
          SnackBar(
            content: Text(strings.itemDeleted),
            action: SnackBarAction(
              label: strings.undo,
              onPressed: () => organization.restoreEventSeries(
                event: event,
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

  String _formatDate(BuildContext context, DateTime value) =>
      AppDatePresentation.formatShortDate(context, value);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final currentProject = projectId == null
        ? null
        : widget.organization.projects
              .where((p) => p.id == projectId)
              .firstOrNull;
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetHeading(
                title: widget.event == null ? strings.newEvent : strings.edit,
                onClose: () => Navigator.pop(context),
                onSave: saving ? null : save,
                onDelete: widget.event == null || saving
                    ? null
                    : deleteCurrentEvent,
              ),
              TextField(
                controller: titleController,
                autofocus: widget.event == null && widget.occurrence == null,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(fontSize: 23),
                decoration: InputDecoration(
                  hintText: strings.eventTitleHint,
                  errorText: titleError ? strings.nameRequired : null,
                  border: InputBorder.none,
                ),
                onChanged: (_) {
                  if (titleError) setState(() => titleError = false);
                },
              ),
              if (widget.occurrence == null)
                TextField(
                  controller: descriptionController,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: strings.eventDescriptionHint,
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
              const SizedBox(height: 12),
              _SectionLabel(strings.schedule),
              Card(
                color: appSurfaceColor(context),
                child: Column(
                  children: [
                    if (widget.occurrence == null) ...[
                      SwitchListTile(
                        secondary: Icon(Icons.event_available_outlined),
                        title: Text(strings.allDay),
                        value: allDay,
                        onChanged: (value) => setState(() => allDay = value),
                      ),
                      const Divider(height: 1),
                    ],
                    _ScheduleRow(
                      icon: Icons.south_west,
                      label: strings.starts,
                      date: _formatDate(context, startDate),
                      time: allDay ? null : startTime.format(context),
                      onDate: () => chooseDate(start: true),
                      onTime: allDay || widget.occurrence != null
                          ? null
                          : () => chooseTime(start: true),
                    ),
                    const Divider(height: 1),
                    _ScheduleRow(
                      icon: Icons.north_east,
                      label: strings.ends,
                      date: _formatDate(context, endDate),
                      time: allDay ? null : endTime.format(context),
                      onDate: widget.occurrence == null
                          ? () => chooseDate(start: false)
                          : null,
                      onTime: allDay || widget.occurrence != null
                          ? null
                          : () => chooseTime(start: false),
                    ),
                    if (widget.occurrence == null) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.repeat),
                        title: Text(strings.repeat),
                        trailing: Text(
                          recurrenceRule == null
                              ? strings.select
                              : repeatRuleLabel(strings, recurrenceRule),
                          style: TextStyle(color: brandBlue),
                        ),
                        onTap: chooseRepeat,
                      ),
                      if (widget.organization.reminders != null) ...[
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(Icons.alarm_outlined),
                          title: Text(strings.reminders),
                          trailing: Text(
                            reminderOffsetsMinutes.isEmpty
                                ? strings.select
                                : strings.reminderCount(
                                    reminderOffsetsMinutes.length,
                                  ),
                            style: TextStyle(color: brandBlue),
                          ),
                          onTap: () async {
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
                        for (final offset in (List<int>.of(
                          reminderOffsetsMinutes,
                        )..sort()))
                          ListTile(
                            dense: true,
                            visualDensity: VisualDensity.compact,
                            contentPadding: EdgeInsetsDirectional.only(
                              start: 72,
                              end: 4,
                            ),
                            leading: Icon(
                              Icons.notifications_none,
                              color: brandBlue,
                              size: 20,
                            ),
                            title: Text(reminderOffsetLabel(strings, offset)),
                            onTap: () => editReminder(offset),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: strings.edit,
                                  onPressed: () => editReminder(offset),
                                  icon: Icon(Icons.edit_outlined),
                                ),
                                IconButton(
                                  tooltip: strings.delete,
                                  onPressed: () => removeReminder(offset),
                                  icon: Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ],
                ),
              ),
              if (widget.occurrence == null) ...[
                const SizedBox(height: 16),
                _SectionLabel(strings.project),
                Card(
                  color: appSurfaceColor(context),
                  child: ListTile(
                    leading: Icon(Icons.inbox_outlined),
                    title: Text(strings.project),
                    trailing: widget.fixedPlacement
                        ? null
                        : TextButton(
                            onPressed: chooseProject,
                            child: Text(currentProject?.name ?? strings.inbox),
                          ),
                    subtitle: widget.fixedPlacement
                        ? Text(currentProject?.name ?? strings.inbox)
                        : null,
                    onTap: widget.fixedPlacement ? null : chooseProject,
                  ),
                ),
                if (projectId != null) ...[
                  const SizedBox(height: 8),
                  Card(
                    color: appSurfaceColor(context),
                    child: ListTile(
                      leading: Icon(Icons.folder_outlined),
                      title: Text(strings.folder),
                      trailing: Text(
                        folderId == null
                            ? strings.projectRoot
                            : widget.organization.folders
                                      .where((folder) => folder.id == folderId)
                                      .firstOrNull
                                      ?.name ??
                                  strings.projectRoot,
                        style: TextStyle(color: brandBlue),
                      ),
                      onTap: chooseFolder,
                    ),
                  ),
                ],
                Card(
                  color: appSurfaceColor(context),
                  child: ListTile(
                    leading: Icon(Icons.sell_outlined),
                    title: Text(strings.tags),
                    trailing: Text(
                      tagIds.isEmpty ? strings.select : '${tagIds.length}',
                      style: TextStyle(color: brandBlue),
                    ),
                    onTap: () async {
                      final selected = await showProjectTagPicker(
                        context,
                        widget.organization,
                        projectId: projectId,
                        selectedTagIds: tagIds,
                      );
                      if (selected != null && mounted) {
                        setState(() => tagIds = selected);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 16),
                _SectionLabel(strings.appearance),
                Card(
                  color: appSurfaceColor(context),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final color in colors)
                          InkWell(
                            onTap: () => setState(() => colorValue = color),
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Color(color),
                                shape: BoxShape.circle,
                                border: colorValue == color
                                    ? Border.all(color: Colors.white, width: 3)
                                    : null,
                                boxShadow: colorValue == color
                                    ? [
                                        BoxShadow(
                                          color: Color(color),
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: colorValue == color
                                  ? Icon(Icons.check, color: Colors.white)
                                  : null,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 10, bottom: 8),
    child: Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        color: appMutedText(context),
        letterSpacing: 1,
      ),
    ),
  );
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.icon,
    required this.label,
    required this.date,
    required this.time,
    this.onDate,
    required this.onTime,
  });
  final IconData icon;
  final String label;
  final String date;
  final String? time;
  final VoidCallback? onDate;
  final VoidCallback? onTime;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 5, 12, 5),
    child: Row(
      children: [
        Icon(icon, size: 20, color: Colors.black54),
        const SizedBox(width: 14),
        Expanded(child: Text(label)),
        TextButton(onPressed: onDate, child: Text(date)),
        if (time != null) ...[
          const SizedBox(width: 4),
          TextButton(onPressed: onTime, child: Text(time!)),
        ],
      ],
    ),
  );
}
