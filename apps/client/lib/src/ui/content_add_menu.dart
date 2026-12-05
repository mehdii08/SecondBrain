import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import 'design.dart';
import 'event_editor.dart';
import 'files_page.dart' show showFileCaptureSheet;
import 'links_page.dart' show showLinkEditor;
import 'notes_page.dart' show showNoteEditor;
import 'project_tasks.dart' show TaskCaptureSheet;

class ContentAddMenu extends StatelessWidget {
  const ContentAddMenu({
    super.key,
    required this.organization,
    this.projectId,
    this.eventDate,
    this.iconSize,
  });

  final OrganizationController organization;
  final String? projectId;
  final DateTime? eventDate;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final options = [
      (ContentKind.task, strings.addMenuTask),
      (ContentKind.note, strings.addMenuNote),
      (ContentKind.file, strings.addMenuFile),
      (ContentKind.link, strings.addMenuLink),
      (ContentKind.event, strings.addMenuEvent),
    ];
    return PopupMenuButton<ContentKind>(
      tooltip: strings.add,
      icon: Icon(Icons.add, size: iconSize),
      onSelected: (kind) => showContentCapture(
        context,
        organization,
        kind,
        projectId: projectId,
        eventDate: eventDate,
      ),
      itemBuilder: (_) => [
        for (final (kind, label) in options)
          PopupMenuItem(
            value: kind,
            child: Row(
              children: [
                Icon(kind.icon, size: 20),
                const SizedBox(width: 12),
                Flexible(child: Text(label)),
              ],
            ),
          ),
      ],
    );
  }
}

Future<void> showContentCapture(
  BuildContext context,
  OrganizationController organization,
  ContentKind kind, {
  required String? projectId,
  DateTime? eventDate,
}) => switch (kind) {
  ContentKind.task => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: appPageColor(context),
    builder: (_) =>
        TaskCaptureSheet(projectId: projectId, organization: organization),
  ),
  ContentKind.note => showNoteEditor(
    context,
    organization,
    projectId: projectId,
  ),
  ContentKind.file => showFileCaptureSheet(
    context,
    organization,
    projectId: projectId,
  ),
  ContentKind.link => showLinkEditor(
    context,
    organization,
    projectId: projectId,
  ),
  ContentKind.event => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: appPageColor(context),
    builder: (_) => EventEditorSheet(
      organization: organization,
      initialProjectId: projectId,
      initialDate: eventDate,
      fixedPlacement: true,
    ),
  ),
};
