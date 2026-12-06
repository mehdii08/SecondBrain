import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../controllers/settings_controller.dart';
import '../domain/organization.dart';
import '../domain/recurrence_projection.dart';
import '../services/reminder_service.dart';
import 'design.dart';
import 'calendar_page.dart';
import 'event_editor.dart';
import 'inbox_page.dart';
import 'projects_page.dart';
import 'project_tasks.dart';
import 'upcoming_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.organization,
    required this.settings,
    required this.reminders,
    this.initialReminderPayload,
  });
  final OrganizationController organization;
  final SettingsController settings;
  final ReminderService reminders;
  final String? initialReminderPayload;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selectedTab = 0;

  @override
  void initState() {
    super.initState();
    widget.reminders.onNotificationTap = _openReminderPayload;
    widget.reminders.onInAppReminder = (notice) {
      if (!mounted) return;
      final strings = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showReplacingSnackBar(
        SnackBar(
          content: Text(strings.reminderDue(notice.title)),
          action: SnackBarAction(
            label: strings.open,
            onPressed: () => _openReminderPayload(notice.payload),
          ),
        ),
      );
    };
    final payload = widget.initialReminderPayload;
    if (payload != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _openReminderPayload(payload),
      );
    }
  }

  Future<void> _openReminderPayload(String payload) async {
    final parts = payload.split('|');
    if (parts.length < 4 || parts[0] != 'SBREMINDER' || !mounted) return;
    final kind = parts[1];
    final id = parts[2];
    final occurrenceDate = parts[3];
    if (kind == 'task') {
      final matches = widget.organization.tasks.where((task) => task.id == id);
      if (matches.isEmpty) return;
      final task = matches.first;
      final exception = widget.organization.occurrences
          .where(
            (value) =>
                value.kind == RecurrenceItemKind.task &&
                value.seriesId == task.id &&
                value.occurrenceDate == occurrenceDate,
          )
          .firstOrNull;
      final recurring = task.recurrenceRule == null
          ? null
          : TaskOccurrenceProjection(
              series: task,
              occurrenceDate: occurrenceDate,
              date: exception?.dateOverride ?? occurrenceDate,
              title: exception?.titleOverride ?? task.title,
              status:
                  exception?.taskStatus ??
                  (occurrenceDate == task.dueDate
                      ? task.status
                      : TaskStatus.toDo),
              exception: exception,
            );
      setState(
        () => selectedTab = task.dueDate != null
            ? 1
            : task.projectId == null
            ? 2
            : 0,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          constraints: const BoxConstraints(maxWidth: 430),
          backgroundColor: appPageColor(context),
          builder: (_) => TaskCaptureSheet(
            projectId: task.projectId,
            organization: widget.organization,
            task: task,
            occurrence: recurring,
          ),
        );
      });
    } else if (kind == 'event') {
      final matches = widget.organization.events.where(
        (event) => event.id == id,
      );
      if (matches.isEmpty) return;
      final event = matches.first;
      final exception = widget.organization.occurrences
          .where(
            (value) =>
                value.kind == RecurrenceItemKind.event &&
                value.seriesId == event.id &&
                value.occurrenceDate == occurrenceDate,
          )
          .firstOrNull;
      final recurring = event.recurrenceRule == null
          ? null
          : _eventOccurrence(event, exception, occurrenceDate);
      setState(() => selectedTab = 3);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          constraints: const BoxConstraints(maxWidth: 430),
          backgroundColor: appPageColor(context),
          builder: (_) => EventEditorSheet(
            organization: widget.organization,
            event: event,
            occurrence: recurring,
          ),
        );
      });
    }
  }

  EventOccurrenceProjection _eventOccurrence(
    CalendarEvent event,
    RecurrenceOccurrence? exception,
    String occurrenceDate,
  ) {
    final start = DateTime.parse(event.startDate);
    final end = DateTime.parse(event.endDate);
    final duration = end.difference(start);
    final shownStart = DateTime.parse(
      exception?.dateOverride ?? occurrenceDate,
    );
    final shownEnd = shownStart.add(duration);
    String dateKey(DateTime date) =>
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    return EventOccurrenceProjection(
      series: event,
      occurrenceDate: occurrenceDate,
      startDate: dateKey(shownStart),
      endDate: dateKey(shownEnd),
      title: exception?.titleOverride ?? event.title,
      exception: exception,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final labels = [
      strings.projects,
      strings.upcoming,
      strings.inbox,
      strings.calendar,
    ];
    final icons = [
      Icons.grid_view_outlined,
      Icons.schedule_outlined,
      Icons.inbox_outlined,
      Icons.calendar_today_outlined,
    ];
    return Scaffold(
      body: IndexedStack(
        index: selectedTab,
        children: [
          ProjectsPage(
            organization: widget.organization,
            settings: widget.settings,
          ),
          UpcomingPage(organization: widget.organization),
          InboxPage(organization: widget.organization),
          CalendarPage(organization: widget.organization),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: appPageColor(context),
          padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 5),
          child: Row(
            children: [
              for (var index = 0; index < labels.length; index++)
                Expanded(
                  child: Semantics(
                    container: true,
                    label: labels[index],
                    button: true,
                    selected: index == selectedTab,
                    onTap: () => setState(() => selectedTab = index),
                    child: ExcludeSemantics(
                      child: InkWell(
                        onTap: () => setState(() => selectedTab = index),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 66,
                              height: 39,
                              decoration: BoxDecoration(
                                color: index == selectedTab
                                    ? const Color(0xFFE0F0FF)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Icon(
                                icons[index],
                                size: 26,
                                color: index == selectedTab
                                    ? brandBlue
                                    : appMutedText(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              labels[index],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: index == selectedTab
                                    ? brandBlue
                                    : appMutedText(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
