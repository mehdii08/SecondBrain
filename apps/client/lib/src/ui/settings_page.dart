import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../controllers/settings_controller.dart';
import '../domain/organization.dart';
import 'backup_page.dart';
import 'design.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.organization,
    required this.settings,
  });

  final OrganizationController organization;
  final SettingsController settings;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _busyProjectIds = <String>{};

  Future<void> _openBackup() => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => BackupPage(
        organization: widget.organization,
        settings: widget.settings,
      ),
    ),
  );

  Future<void> _chooseSetting<T>({
    required String title,
    required Map<T, String> options,
    required T current,
    required Future<void> Function(T) save,
  }) async {
    final choice = await showDialog<MapEntry<T, String>>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(title),
        children: [
          for (final option in options.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, option),
              child: Semantics(
                selected: option.key == current,
                child: Row(
                  children: [
                    Expanded(child: Text(option.value)),
                    if (option.key == current)
                      const Icon(Icons.check, color: brandBlue),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    if (!mounted || choice == null || choice.key == current) return;
    try {
      await save(choice.key);
    } catch (_) {
      if (mounted) _showMessage(AppLocalizations.of(context).saveFailed);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showReplacingSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _changeArchivedProject(
    Project project,
    Future<void> Function() change,
  ) async {
    if (_busyProjectIds.contains(project.id)) return;
    setState(() => _busyProjectIds.add(project.id));
    try {
      await change();
    } on ArchivedProjectFileCleanupException {
      if (mounted) {
        _showMessage(
          AppLocalizations.of(context).projectDeletedFileCleanupFailed,
        );
      }
    } catch (_) {
      if (mounted) _showMessage(AppLocalizations.of(context).saveFailed);
    } finally {
      if (mounted) setState(() => _busyProjectIds.remove(project.id));
    }
  }

  Future<void> _confirmPermanentProjectDeletion(Project project) async {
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
        scrollable: true,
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
      await _openBackup();
    } else if (choice == 'delete') {
      await _changeArchivedProject(
        project,
        () => widget.organization.deleteArchivedProject(project),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([widget.settings, widget.organization]),
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final settings = widget.settings;
      final languages = <String?, String>{
        if (SettingsController.showSystemLanguage) null: strings.systemLanguage,
        'en': strings.english,
        'fa': strings.persian,
      };
      final calendars = {
        'gregorian': strings.gregorianCalendar,
        'jalali': strings.jalaliCalendar,
      };
      final themes = {
        'system': strings.systemTheme,
        'light': strings.lightTheme,
        'dark': strings.darkTheme,
      };
      final textSizes = {
        1.0: strings.standardTextSize,
        1.15: strings.largeTextSize,
        1.3: strings.largestTextSize,
      };
      final archived = widget.organization.projects.where(
        (project) => project.isArchived,
      );

      return Scaffold(
        appBar: AppBar(
          leading: const BackButton(),
          backgroundColor: appPageColor(context),
          scrolledUnderElevation: 0,
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 10, 28),
            children: [
              Semantics(
                header: true,
                child: Text(
                  strings.settings,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _SettingsGroup(
                title: strings.general,
                icon: Icons.settings_outlined,
                accent: const Color(0xFF168D95),
                rows: [
                  _preferenceRow(
                    title: strings.language,
                    icon: Icons.language,
                    options: languages,
                    current: settings.displayLanguageCode,
                    save: settings.setLanguageCode,
                  ),
                  _preferenceRow(
                    title: strings.calendarDisplay,
                    icon: Icons.calendar_month_outlined,
                    options: calendars,
                    current: settings.calendarSystem,
                    save: settings.setCalendarSystem,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsGroup(
                title: strings.appearanceAccessibility,
                icon: Icons.palette_outlined,
                accent: const Color(0xFFA04AC5),
                rows: [
                  if (SettingsController.showThemeSettings)
                    _preferenceRow(
                      title: strings.theme,
                      icon: Icons.palette_outlined,
                      options: themes,
                      current: settings.themeMode,
                      save: settings.setThemeMode,
                    ),
                  _preferenceRow(
                    title: strings.textSize,
                    icon: Icons.text_fields,
                    options: textSizes,
                    current: settings.textScale,
                    save: settings.setTextScale,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsGroup(
                title: strings.localData,
                icon: Icons.storage_outlined,
                accent: const Color(0xFF297BD4),
                rows: [
                  _SettingRow(
                    title: strings.backupAndRestore,
                    subtitle: strings.backupRestoreDescription,
                    icon: Icons.backup_outlined,
                    onTap: _openBackup,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsGroup(
                title: strings.archivedProjects,
                icon: Icons.archive_outlined,
                accent: const Color(0xFFAA701F),
                rows: [
                  if (archived.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        strings.noArchivedProjects,
                        style: TextStyle(color: appMutedText(context)),
                      ),
                    ),
                  for (final project in archived) _archivedProjectRow(project),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _preferenceRow<T>({
    required String title,
    required IconData icon,
    required Map<T, String> options,
    required T current,
    required Future<void> Function(T) save,
  }) => _SettingRow(
    title: title,
    icon: icon,
    value: options[current],
    onTap: () => _chooseSetting(
      title: title,
      options: options,
      current: current,
      save: save,
    ),
  );

  Widget _archivedProjectRow(Project project) {
    final strings = AppLocalizations.of(context);
    final busy = _busyProjectIds.contains(project.id);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
      child: Row(
        children: [
          IconTile(
            iconKey: project.iconKey,
            colorValue: project.colorValue,
            shade: project.shade,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(project.name)),
          TextButton(
            onPressed: busy
                ? null
                : () => _changeArchivedProject(
                    project,
                    () => widget.organization.setArchived(project, false),
                  ),
            child: Text(strings.restore),
          ),
          IconButton(
            tooltip: strings.projectDeletePermanently,
            color: Theme.of(context).colorScheme.error,
            onPressed: busy
                ? null
                : () => _confirmPermanentProjectDeletion(project),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({
    required this.title,
    required this.icon,
    required this.accent,
    required this.rows,
  });

  final String title;
  final IconData icon;
  final Color accent;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final page = appPageColor(context);
    final headingColor = Color.lerp(accent, theme.colorScheme.onSurface, .52)!;
    final iconColor = dark ? Color.lerp(accent, Colors.white, .3)! : accent;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: accent.withValues(alpha: .18)),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            Color.alphaBlend(accent.withValues(alpha: dark ? .26 : .16), page),
            Color.alphaBlend(accent.withValues(alpha: dark ? .13 : .05), page),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 13, 14, 12),
              child: Row(
                children: [
                  Icon(icon, size: 22, color: iconColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: TextStyle(
                          color: headingColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Material(
              color: appSurfaceColor(context),
              borderRadius: BorderRadius.circular(23),
              clipBehavior: Clip.antiAlias,
              child: IconTheme.merge(
                data: IconThemeData(color: iconColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < rows.length; index++) ...[
                      if (index > 0)
                        const Divider(height: 1, indent: 58, endIndent: 12),
                      rows[index],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.value,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final String? subtitle;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final muted = appMutedText(context);
    final secondaryStyle = TextStyle(color: muted, fontSize: 13);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              children: [
                Icon(icon, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 17)),
                      if (subtitle != null)
                        Text(subtitle!, style: secondaryStyle),
                    ],
                  ),
                ),
                if (value case final currentValue?) ...[
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * .4,
                    ),
                    child: Text(
                      currentValue,
                      textAlign: TextAlign.end,
                      style: secondaryStyle,
                    ),
                  ),
                ],
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, color: muted, size: 19),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
