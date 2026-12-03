import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'design.dart';
import 'event_editor.dart';
import 'project_tasks.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key, required this.organization});

  final OrganizationController organization;

  Future<void> _create(BuildContext context, String type) async {
    if (type == 'task') {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 430),
        backgroundColor: pageColor,
        builder: (_) =>
            TaskCaptureSheet(projectId: null, organization: organization),
      );
    } else {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 430),
        backgroundColor: pageColor,
        builder: (_) => EventEditorSheet(organization: organization),
      );
    }
  }

  Future<void> _chooseCreate(BuildContext context) async {
    final strings = AppLocalizations.of(context);
    final type = await showModalBottomSheet<String>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: pageColor,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeading(
                title: strings.addToCalendar,
                onClose: () => Navigator.pop(sheetContext),
              ),
              Card(
                color: Colors.white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.task_alt_outlined),
                      title: Text(strings.newTask),
                      onTap: () => Navigator.pop(sheetContext, 'task'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.event_outlined),
                      title: Text(strings.newEvent),
                      onTap: () => Navigator.pop(sheetContext, 'event'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (type != null && context.mounted) await _create(context, type);
  }

  Future<void> _edit(BuildContext context, CalendarEvent event) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 430),
        backgroundColor: pageColor,
        builder: (_) =>
            EventEditorSheet(organization: organization, event: event),
      );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final events = [...organization.events]
        ..sort((a, b) {
          final dateOrder = a.startDate.compareTo(b.startDate);
          if (dateOrder != 0) return dateOrder;
          return (a.startTime ?? '').compareTo(b.startTime ?? '');
        });
      return Scaffold(
        appBar: AppBar(
          backgroundColor: pageColor,
          title: Text(strings.calendar),
          actions: [
            IconButton(
              tooltip: strings.addToCalendar,
              icon: const Icon(Icons.add, size: 29),
              onPressed: () => _chooseCreate(context),
            ),
          ],
        ),
        body: events.isEmpty
            ? Center(child: Text(strings.noCalendarItems))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: events.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final event = events[index];
                  final project = event.projectId == null
                      ? null
                      : organization.projects
                            .where((p) => p.id == event.projectId)
                            .firstOrNull;
                  final location = project?.name ?? strings.inbox;
                  final localizations = MaterialLocalizations.of(context);
                  final startDate = DateTime.parse(event.startDate);
                  final endDate = DateTime.parse(event.endDate);
                  final formattedStart = localizations.formatShortDate(
                    startDate,
                  );
                  final formattedEnd = localizations.formatShortDate(endDate);
                  final schedule = event.allDay
                      ? '${formattedStart == formattedEnd ? formattedStart : '$formattedStart – $formattedEnd'} · ${strings.allDay}'
                      : '$formattedStart · ${event.startTime}–${event.endTime}${event.endDate == event.startDate ? '' : ' · $formattedEnd'}';
                  return Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: Container(
                        width: 4,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Color(event.colorValue),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      title: Text(event.title),
                      subtitle: Text('$schedule\n$location'),
                      isThreeLine: true,
                      onTap: () => _edit(context, event),
                    ),
                  );
                },
              ),
      );
    },
  );
}
