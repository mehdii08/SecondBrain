import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'design.dart';

class AttachmentDestination {
  const AttachmentDestination.inbox() : projectId = null;
  const AttachmentDestination.project(this.projectId);

  final String? projectId;
}

Future<AttachmentDestination?> showAttachmentDestinationPicker(
  BuildContext context,
  OrganizationController organization,
) => showModalBottomSheet<AttachmentDestination>(
  context: context,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: pageColor,
  builder: (context) => _AttachmentDestinationSheet(organization: organization),
);

class _AttachmentDestinationSheet extends StatelessWidget {
  const _AttachmentDestinationSheet({required this.organization});

  final OrganizationController organization;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final projects = [...organization.projects]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final areas = [...organization.areas]
      ..sort((a, b) => a.order.compareTo(b.order));
    final independent = projects.where((project) => project.areaId == null);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD4D2DA),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 10),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
                Expanded(
                  child: Text(
                    strings.moveToLocation,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 18),
              children: [
                _DestinationRow(
                  title: strings.inboxLocation,
                  icon: Icons.inbox_outlined,
                  tint: brandBlue,
                  onTap: () => Navigator.pop(
                    context,
                    const AttachmentDestination.inbox(),
                  ),
                ),
                const SizedBox(height: 10),
                for (final area in areas) ...[
                  _AreaHeading(area: area),
                  for (final project in projects.where(
                    (project) => project.areaId == area.id,
                  ))
                    _DestinationRow(
                      title: project.name,
                      icon: iconFor(project.iconKey),
                      tint: Color(project.colorValue),
                      inset: true,
                      onTap: () => Navigator.pop(
                        context,
                        AttachmentDestination.project(project.id),
                      ),
                    ),
                  const SizedBox(height: 8),
                ],
                if (independent.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      12,
                      10,
                      12,
                      8,
                    ),
                    child: Text(
                      strings.unsortedProjects,
                      style: const TextStyle(color: mutedText, fontSize: 16),
                    ),
                  ),
                  for (final project in independent)
                    _DestinationRow(
                      title: project.name,
                      icon: iconFor(project.iconKey),
                      tint: Color(project.colorValue),
                      onTap: () => Navigator.pop(
                        context,
                        AttachmentDestination.project(project.id),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AreaHeading extends StatelessWidget {
  const _AreaHeading({required this.area});

  final Area area;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 8),
    child: Text(
      area.name,
      style: TextStyle(
        color: Color(area.colorValue),
        fontSize: 17,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

class _DestinationRow extends StatelessWidget {
  const _DestinationRow({
    required this.title,
    required this.icon,
    required this.tint,
    required this.onTap,
    this.inset = false,
  });

  final String title;
  final IconData icon;
  final Color tint;
  final VoidCallback onTap;
  final bool inset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: inset ? 14 : 0),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: ListTile(
        leading: Icon(icon, color: tint),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right, color: mutedText),
        onTap: onTap,
      ),
    ),
  );
}
