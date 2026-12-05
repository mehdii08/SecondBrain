import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../controllers/settings_controller.dart';
import '../domain/organization.dart';
import 'design.dart';
import 'empty_projects_home.dart';
import 'backup_page.dart';
import 'library_page.dart';
import 'organization_forms.dart';
import 'project_detail.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({
    super.key,
    required this.organization,
    required this.settings,
  });
  final OrganizationController organization;
  final SettingsController settings;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  final collapsedAreas = <String>{};
  bool unsortedExpanded = true;

  Future<void> runMutation(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
        );
      }
    }
  }

  Future<void> deleteArea(Area area) async {
    final strings = AppLocalizations.of(context);
    final count = widget.organization.projects
        .where((project) => project.areaId == area.id)
        .length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.deleteArea),
        content: Text(
          '${area.name} · ${strings.projectCount(count)}\n'
          '${strings.deleteAreaMessage}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await runMutation(() => widget.organization.deleteArea(area));
    }
  }

  Future<void> confirmPermanentProjectDeletion(
    Project project,
    BuildContext sheetContext,
  ) async {
    final strings = AppLocalizations.of(context);
    final taskCount = widget.organization.tasks
        .where((item) => item.projectId == project.id)
        .length;
    final noteCount = {
      for (final item in widget.organization.notes)
        if (item.projectId == project.id) item.id,
      for (final item in widget.organization.noteDrafts)
        if (item.projectId == project.id) item.id,
    }.length;
    final fileCount = widget.organization.attachments
        .where((item) => item.projectId == project.id)
        .length;
    final linkCount = widget.organization.links
        .where((item) => item.projectId == project.id)
        .length;
    final eventCount = widget.organization.events
        .where((item) => item.projectId == project.id)
        .length;
    final placeCount = widget.organization.tripPlaces
        .where((item) => item.projectId == project.id)
        .length;
    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.projectDeleteConfirmTitle),
        content: Text(
          strings.projectDeleteConfirmMessage(
            project.name,
            taskCount,
            noteCount,
            fileCount,
            linkCount,
            eventCount,
            placeCount,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'backup'),
            child: Text(strings.projectDeleteBackupFirst),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'delete'),
            child: Text(
              strings.projectDeletePermanently,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'backup') {
      if (sheetContext.mounted) Navigator.pop(sheetContext);
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => BackupPage(
            organization: widget.organization,
            settings: widget.settings,
          ),
        ),
      );
      return;
    }

    try {
      await widget.organization.deleteArchivedProject(project);
      if (sheetContext.mounted) Navigator.pop(sheetContext);
    } on ArchivedProjectFileCleanupException {
      if (sheetContext.mounted) Navigator.pop(sheetContext);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.projectDeletedFileCleanupFailed)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.saveFailed)));
      }
    }
  }

  Future<void> moveProject(Project project) async {
    final strings = AppLocalizations.of(context);
    final destination = await showModalBottomSheet<String>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeading(
              title: strings.moveToArea,
              onClose: () => Navigator.pop(sheetContext),
            ),
            ListTile(
              title: Text(strings.noArea),
              leading: Icon(Icons.folder_outlined),
              trailing: project.areaId == null
                  ? Icon(Icons.check, color: brandBlue)
                  : null,
              onTap: () => Navigator.pop(sheetContext, 'none'),
            ),
            for (final area in widget.organization.areas)
              ListTile(
                title: Text(area.name),
                leading: IconTile(
                  iconKey: area.iconKey,
                  colorValue: area.colorValue,
                  shade: area.shade,
                ),
                trailing: project.areaId == area.id
                    ? Icon(Icons.check, color: brandBlue)
                    : null,
                onTap: () => Navigator.pop(sheetContext, area.id),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (destination != null && mounted) {
      await runMutation(
        () => widget.organization.updateProject(
          project.copyWith(areaId: destination == 'none' ? null : destination),
        ),
      );
    }
  }

  Future<void> areaAction(Area area, String action) async {
    if (action == 'edit') {
      await showAreaEditor(context, widget.organization, area: area);
    } else if (action == 'delete') {
      await deleteArea(area);
    } else {
      final reordered = List<Area>.of(widget.organization.areas);
      final oldIndex = reordered.indexWhere((item) => item.id == area.id);
      final newIndex = oldIndex + (action == 'up' ? -1 : 1);
      if (newIndex < 0 || newIndex >= reordered.length) return;
      final item = reordered.removeAt(oldIndex);
      reordered.insert(newIndex, item);
      await runMutation(() => widget.organization.reorderAreas(reordered));
    }
  }

  Future<void> projectAction(Project project, String action) async {
    if (action == 'edit') {
      await showProjectEditor(context, widget.organization, project: project);
    } else if (action == 'move') {
      await moveProject(project);
    } else if (action == 'archive') {
      await runMutation(() => widget.organization.setArchived(project, true));
    } else {
      final reordered = widget.organization.projects
          .where((item) => item.areaId == project.areaId && !item.isArchived)
          .toList();
      final oldIndex = reordered.indexWhere((item) => item.id == project.id);
      final newIndex = oldIndex + (action == 'up' ? -1 : 1);
      if (newIndex < 0 || newIndex >= reordered.length) return;
      final item = reordered.removeAt(oldIndex);
      reordered.insert(newIndex, item);
      await runMutation(() => widget.organization.reorderProjects(reordered));
    }
  }

  Future<void> openSettings() async {
    final strings = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * .86,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SheetHeading(
                    title: strings.settings,
                    onClose: () => Navigator.pop(sheetContext),
                  ),
                  SectionLabel(strings.language),
                  for (final choice in <String?>[null, 'en', 'fa'])
                    ListTile(
                      tileColor: appSurfaceColor(context),
                      title: Text(switch (choice) {
                        null => strings.systemLanguage,
                        'en' => strings.english,
                        _ => strings.persian,
                      }),
                      trailing: widget.settings.languageCode == choice
                          ? Icon(Icons.check, color: brandBlue)
                          : null,
                      onTap: () async {
                        await widget.settings.setLanguageCode(choice);
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                    ),
                  SectionLabel(strings.calendarDisplay),
                  for (final choice in const ['gregorian', 'jalali'])
                    ListTile(
                      tileColor: appSurfaceColor(context),
                      title: Text(
                        choice == 'gregorian'
                            ? strings.gregorianCalendar
                            : strings.jalaliCalendar,
                      ),
                      trailing: widget.settings.calendarSystem == choice
                          ? Icon(Icons.check, color: brandBlue)
                          : null,
                      onTap: () async {
                        await widget.settings.setCalendarSystem(choice);
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                    ),
                  SectionLabel(strings.appearanceAccessibility),
                  SectionLabel(strings.theme),
                  for (final choice in const ['system', 'light', 'dark'])
                    ListTile(
                      tileColor: appSurfaceColor(context),
                      title: Text(switch (choice) {
                        'light' => strings.lightTheme,
                        'dark' => strings.darkTheme,
                        _ => strings.systemTheme,
                      }),
                      trailing: widget.settings.themeMode == choice
                          ? Icon(Icons.check, color: brandBlue)
                          : null,
                      onTap: () async {
                        await widget.settings.setThemeMode(choice);
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                    ),
                  SectionLabel(strings.textSize),
                  for (final choice in const [1.0, 1.15, 1.3])
                    ListTile(
                      tileColor: appSurfaceColor(context),
                      title: Text(switch (choice) {
                        1.15 => strings.largeTextSize,
                        1.3 => strings.largestTextSize,
                        _ => strings.standardTextSize,
                      }),
                      trailing: widget.settings.textScale == choice
                          ? Icon(Icons.check, color: brandBlue)
                          : null,
                      onTap: () async {
                        await widget.settings.setTextScale(choice);
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                    ),
                  SectionLabel(strings.localData),
                  ListTile(
                    tileColor: appSurfaceColor(context),
                    leading: Icon(Icons.backup_outlined, color: brandBlue),
                    title: Text(strings.backupAndRestore),
                    subtitle: Text(strings.backupRestoreDescription),
                    trailing: Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => BackupPage(
                            organization: widget.organization,
                            settings: widget.settings,
                          ),
                        ),
                      );
                    },
                  ),
                  SectionLabel(strings.archivedProjects),
                  if (widget.organization.projects.every(
                    (project) => !project.isArchived,
                  ))
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(strings.noArchivedProjects),
                    ),
                  for (final project in widget.organization.projects.where(
                    (item) => item.isArchived,
                  ))
                    ListTile(
                      tileColor: appSurfaceColor(context),
                      title: Text(project.name),
                      leading: IconTile(
                        iconKey: project.iconKey,
                        colorValue: project.colorValue,
                        shade: project.shade,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () async {
                              await runMutation(
                                () => widget.organization.setArchived(
                                  project,
                                  false,
                                ),
                              );
                              if (sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              }
                            },
                            child: Text(strings.restore),
                          ),
                          IconButton(
                            tooltip: strings.projectDeletePermanently,
                            color: Colors.red,
                            onPressed: () => confirmPermanentProjectDeletion(
                              project,
                              sheetContext,
                            ),
                            icon: Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      if (!widget.organization.loading &&
          widget.organization.error == null &&
          widget.organization.areas.isEmpty &&
          widget.organization.projects.isEmpty) {
        return EmptyProjectsHome(
          onSettings: openSettings,
          onLibrary: openLibrary,
          onCreateArea: () => showAreaEditor(context, widget.organization),
          onCreateProject: () => showNewProject(context, widget.organization),
        );
      }
      final active = widget.organization.projects
          .where((item) => !item.isArchived)
          .toList();
      final unsorted = active.where((item) => item.areaId == null).toList();
      return SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 20, 10, 28),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: openSettings,
                  icon: Icon(Icons.settings_outlined),
                  tooltip: strings.settings,
                ),
                IconButton(
                  onPressed: openLibrary,
                  icon: Icon(Icons.library_books_outlined),
                  tooltip: strings.library,
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.add, size: 31),
                  onSelected: (value) {
                    if (value == 'area') {
                      showAreaEditor(context, widget.organization);
                    } else {
                      showNewProject(context, widget.organization);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'project',
                      child: Text(strings.project),
                    ),
                    PopupMenuItem(value: 'area', child: Text(strings.area)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 23),
            Text(
              strings.projectsByArea,
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 38),
            if (widget.organization.loading)
              const Center(child: CircularProgressIndicator())
            else if (widget.organization.error != null)
              Center(child: Text(strings.loadFailed))
            else ...[
              if (unsorted.isNotEmpty) ...[
                _GroupHeader(
                  title: strings.unsortedProjects,
                  count: unsorted.length,
                  expanded: unsortedExpanded,
                  onToggle: () =>
                      setState(() => unsortedExpanded = !unsortedExpanded),
                ),
                if (unsortedExpanded)
                  for (final project in unsorted)
                    _ProjectTile(
                      project: project,
                      onOpen: () => openProject(project),
                      onAction: (action) => projectAction(project, action),
                    ),
              ],
              if (unsorted.isEmpty && widget.organization.areas.isEmpty)
                _EmptyProjects(
                  onAdd: () => showNewProject(context, widget.organization),
                ),
              if (unsorted.isNotEmpty) const SizedBox(height: 12),
              for (final area in widget.organization.areas) ...[
                _AreaGroup(
                  area: area,
                  projects: active
                      .where((item) => item.areaId == area.id)
                      .toList(),
                  expanded: !collapsedAreas.contains(area.id),
                  onToggle: () => setState(() {
                    if (!collapsedAreas.add(area.id)) {
                      collapsedAreas.remove(area.id);
                    }
                  }),
                  onAction: (action) => areaAction(area, action),
                  onAdd: () => showNewProject(
                    context,
                    widget.organization,
                    initialAreaId: area.id,
                  ),
                  onOpenProject: openProject,
                  onProjectAction: projectAction,
                ),
                const SizedBox(height: 16),
              ],
            ],
          ],
        ),
      );
    },
  );

  void openProject(Project project) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ProjectDetail(
        projectId: project.id,
        organization: widget.organization,
      ),
    ),
  );

  Future<void> openLibrary() => Navigator.push<void>(
    context,
    MaterialPageRoute<void>(
      builder: (_) => LibraryPage(organization: widget.organization),
    ),
  );
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.title,
    required this.count,
    required this.expanded,
    required this.onToggle,
  });
  final String title;
  final int count;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onToggle,
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 20,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          _CountBadge(count: count),
          Icon(
            expanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_right,
            color: Colors.black54,
          ),
        ],
      ),
    ),
  );
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});
  final int count;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    decoration: BoxDecoration(
      color: const Color(0xFFE9E9ED),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text('$count', style: TextStyle(fontSize: 13)),
  );
}

class _AreaGroup extends StatelessWidget {
  const _AreaGroup({
    required this.area,
    required this.projects,
    required this.expanded,
    required this.onToggle,
    required this.onAction,
    required this.onAdd,
    required this.onOpenProject,
    required this.onProjectAction,
  });
  final Area area;
  final List<Project> projects;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<String> onAction;
  final VoidCallback onAdd;
  final ValueChanged<Project> onOpenProject;
  final Future<void> Function(Project, String) onProjectAction;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: softColor(shadedColor(area.colorValue, area.shade).toARGB32()),
        border: Border.all(
          color: Color(area.colorValue).withValues(alpha: 0.13),
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          GestureDetector(
            onLongPress: () async {
              final action = await showModalBottomSheet<String>(
                context: context,
                backgroundColor: appPageColor(context),
                builder: (sheetContext) => SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (value, label) in [
                        ('edit', strings.edit),
                        ('up', strings.moveUp),
                        ('down', strings.moveDown),
                        ('delete', strings.deleteArea),
                      ])
                        ListTile(
                          title: Text(label),
                          onTap: () => Navigator.pop(sheetContext, value),
                        ),
                    ],
                  ),
                ),
              );
              if (action != null) onAction(action);
            },
            child: Row(
              children: [
                IconButton(
                  onPressed: onToggle,
                  icon: Icon(
                    iconFor(area.iconKey),
                    color: shadedColor(area.colorValue, area.shade),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: onToggle,
                    child: Text(
                      area.name,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                        color: Color.lerp(
                          shadedColor(area.colorValue, area.shade),
                          Colors.black,
                          0.55,
                        )!,
                      ),
                    ),
                  ),
                ),
                _CountBadge(count: projects.length),
                if (projects.isNotEmpty)
                  IconButton(
                    onPressed: onAdd,
                    icon: Icon(Icons.add),
                    tooltip: strings.addProject,
                  ),
                IconButton(
                  onPressed: onToggle,
                  icon: Icon(
                    expanded
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_right,
                  ),
                ),
              ],
            ),
          ),
          if (expanded) ...[
            for (final project in projects)
              _ProjectTile(
                project: project,
                onOpen: () => onOpenProject(project),
                onAction: (action) => onProjectAction(project, action),
              ),
            if (projects.isEmpty)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: appSurfaceColor(context),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: DashedAction(
                  label: strings.newProjectInArea(area.name),
                  onPressed: onAdd,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({
    required this.project,
    required this.onOpen,
    required this.onAction,
  });
  final Project project;
  final VoidCallback onOpen;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: appSurfaceColor(context),
        borderRadius: BorderRadius.circular(24),
      ),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 4, 8),
          child: Row(
            children: [
              IconTile(
                iconKey: project.iconKey,
                colorValue: project.colorValue,
                shade: project.shade,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(project.name, style: TextStyle(fontSize: 17)),
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_horiz, color: appMutedText(context)),
                onSelected: onAction,
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text(strings.edit)),
                  PopupMenuItem(value: 'move', child: Text(strings.moveToArea)),
                  PopupMenuItem(value: 'up', child: Text(strings.moveUp)),
                  PopupMenuItem(value: 'down', child: Text(strings.moveDown)),
                  PopupMenuItem(value: 'archive', child: Text(strings.archive)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyProjects extends StatelessWidget {
  const _EmptyProjects({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(
            Icons.grid_view_outlined,
            size: 48,
            color: appMutedText(context),
          ),
          const SizedBox(height: 12),
          Text(strings.noProjects, style: TextStyle(fontSize: 18)),
          const SizedBox(height: 6),
          Text(
            strings.createFirstProject,
            style: TextStyle(color: appMutedText(context)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onAdd, child: Text(strings.addProject)),
        ],
      ),
    );
  }
}
