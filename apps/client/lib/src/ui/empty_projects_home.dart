import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'design.dart';

/// The Projects tab before any area or project has been created.
class EmptyProjectsHome extends StatelessWidget {
  const EmptyProjectsHome({
    super.key,
    required this.onSettings,
    required this.onLibrary,
    required this.onCreateArea,
    required this.onCreateProject,
  });

  final VoidCallback onSettings;
  final VoidCallback onLibrary;
  final VoidCallback onCreateArea;
  final VoidCallback onCreateProject;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: onSettings,
                  icon: Icon(Icons.settings_outlined),
                  tooltip: strings.settings,
                ),
                IconButton(
                  onPressed: onLibrary,
                  icon: Icon(Icons.library_books_outlined),
                  tooltip: strings.library,
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.add, size: 31),
                  onSelected: (value) {
                    if (value == 'area') {
                      onCreateArea();
                    } else {
                      onCreateProject();
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'project',
                      child: Row(
                        children: [
                          Icon(Icons.crop_portrait_outlined),
                          const SizedBox(width: 14),
                          Text(strings.project),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'area',
                      child: Row(
                        children: [
                          Icon(Icons.dashboard_outlined),
                          const SizedBox(width: 14),
                          Text(strings.area),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 120),
                  const Center(child: _WelcomeIcon()),
                  const SizedBox(height: 22),
                  Text(
                    strings.welcomeTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    strings.welcomeDescription,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: appMutedText(context),
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 17),
                  Container(
                    decoration: BoxDecoration(
                      color: appSurfaceColor(context),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFEDECF0)),
                    ),
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 4),
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.grid_view_outlined,
                          color: const Color(0xFFB34BD5),
                          title: strings.areasInfoTitle,
                          description: strings.areasInfoDescription,
                        ),
                        const Divider(height: 1, color: Color(0xFFEAE9ED)),
                        _InfoRow(
                          icon: Icons.outlined_flag,
                          color: const Color(0xFF087CF2),
                          title: strings.projectsInfoTitle,
                          description: strings.projectsInfoDescription,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 21),
                  SizedBox(
                    height: 45,
                    child: FilledButton.icon(
                      onPressed: onCreateArea,
                      icon: Icon(Icons.add, size: 25),
                      label: Text(strings.createFirstArea),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0A84F7),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                        textStyle: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.startByCreatingArea,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: appMutedText(context),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeIcon extends StatelessWidget {
  const _WelcomeIcon();

  @override
  Widget build(BuildContext context) => Container(
    width: 88,
    height: 88,
    decoration: BoxDecoration(
      color: appSurfaceColor(context),
      borderRadius: BorderRadius.circular(26),
      border: Border.all(color: const Color(0xFFF0EFF3)),
    ),
    child: Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < 2; index++)
            Container(
              width: 17,
              height: 27,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF0887F4), width: 2),
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(index == 0 ? 3 : 1),
                  right: Radius.circular(index == 1 ? 3 : 1),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 16)),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  color: appMutedText(context),
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
