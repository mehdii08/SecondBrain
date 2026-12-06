import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import '../services/project_export_service.dart';
import 'date_presentation.dart';
import 'design.dart';
import 'folders_page.dart';

class ProjectExportPage extends StatefulWidget {
  const ProjectExportPage({
    super.key,
    required this.project,
    required this.organization,
  });

  final Project project;
  final OrganizationController organization;

  @override
  State<ProjectExportPage> createState() => _ProjectExportPageState();
}

class _ProjectExportPageState extends State<ProjectExportPage> {
  late final List<ProjectFolder> _folders;
  late final Map<String, ProjectFolder> _folderById;
  late Set<String> _selectedFolderIds;
  bool _includeUnfiled = true;
  bool _includeRelated = true;
  bool _includeCompletedTasks = true;
  bool _chooseTasksIndividually = false;
  bool _busy = false;
  final Set<String> _selectedTaskIds = <String>{};
  final Set<ProjectExportContentType> _contentTypes = ProjectExportContentType
      .values
      .toSet();

  @override
  void initState() {
    super.initState();
    _folders = widget.organization.folders
        .where((folder) => folder.projectId == widget.project.id)
        .toList();
    _folderById = {for (final folder in _folders) folder.id: folder};
    _selectedFolderIds = _folderById.keys.toSet();
    _selectedTaskIds.addAll(
      widget.organization.tasks
          .where((task) => task.projectId == widget.project.id)
          .map((task) => task.id),
    );
  }

  List<String> _folderSubtree(String folderId) {
    final result = <String>[];
    final pending = <String>[folderId];
    while (pending.isNotEmpty) {
      final currentId = pending.removeLast();
      if (result.contains(currentId)) continue;
      result.add(currentId);
      pending.addAll(
        _folders
            .where((folder) => folder.parentFolderId == currentId)
            .map((folder) => folder.id),
      );
    }
    return result;
  }

  bool? _folderValue(String folderId) {
    final subtree = _folderSubtree(folderId);
    final selectedCount = subtree.where(_selectedFolderIds.contains).length;
    if (selectedCount == subtree.length) return true;
    if (selectedCount == 0) return false;
    return null;
  }

  void _toggleFolder(String folderId) {
    final subtree = _folderSubtree(folderId);
    final shouldSelect = _folderValue(folderId) != true;
    setState(() {
      if (shouldSelect) {
        _selectedFolderIds.addAll(subtree);
      } else {
        _selectedFolderIds.removeAll(subtree);
      }
    });
  }

  void _setAllFolders(bool selected) => setState(() {
    _selectedFolderIds = selected ? _folderById.keys.toSet() : <String>{};
    _includeUnfiled = selected;
  });

  List<ProjectTask> get _eligibleTasks =>
      widget.organization.tasks.where((task) {
        if (task.projectId != widget.project.id) return false;
        if (!_includeCompletedTasks &&
            (task.status == TaskStatus.done ||
                task.status == TaskStatus.skipped)) {
          return false;
        }
        if (task.folderId == null) return _includeUnfiled;
        return _selectedFolderIds.contains(task.folderId);
      }).toList()..sort((a, b) {
        final order = a.order.compareTo(b.order);
        return order != 0 ? order : a.createdAt.compareTo(b.createdAt);
      });

  String _contentTypeLabel(
    AppLocalizations strings,
    ProjectExportContentType type,
  ) => switch (type) {
    ProjectExportContentType.tasks => strings.tasks,
    ProjectExportContentType.notes => strings.notes,
    ProjectExportContentType.files => strings.files,
    ProjectExportContentType.links => strings.links,
    ProjectExportContentType.events => strings.events,
  };

  IconData _contentTypeIcon(ProjectExportContentType type) => switch (type) {
    ProjectExportContentType.tasks => Icons.check_box_outlined,
    ProjectExportContentType.notes => Icons.sticky_note_2_outlined,
    ProjectExportContentType.files => Icons.attach_file,
    ProjectExportContentType.links => Icons.link,
    ProjectExportContentType.events => Icons.calendar_month_outlined,
  };

  Future<void> _export() async {
    final strings = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final localizations = MaterialLocalizations.of(context);
      final now = DateTime.now();
      final date = AppDatePresentation.formatMediumDate(context, now);
      final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(now));
      final archive = await ProjectExportService(widget.organization)
          .createArchive(
            project: widget.project,
            options: ProjectExportOptions(
              folderIds: _selectedFolderIds,
              includeUnfiled: _includeUnfiled,
              contentTypes: _contentTypes,
              includeLinkedContent: _includeRelated,
              includeCompletedTasks: _includeCompletedTasks,
              selectedTaskIds: _chooseTasksIndividually
                  ? _selectedTaskIds
                  : null,
            ),
            strings: strings,
            languageCode: Localizations.localeOf(context).languageCode,
            rightToLeft: Directionality.of(context) == TextDirection.rtl,
            exportedAt: '$date · $time',
            formatDate: (key) => AppDatePresentation.formatMediumDate(
              context,
              DateTime.parse(key),
            ),
            formatTime: (key) {
              final parts = key.split(':');
              return localizations.formatTimeOfDay(
                TimeOfDay(
                  hour: int.parse(parts[0]),
                  minute: int.parse(parts[1]),
                ),
              );
            },
          );
      if (!mounted) return;
      final uri = await FilePicker.saveFile(
        fileName: _fileName(),
        bytes: archive.bytes,
        mimeType: 'application/zip',
        dialogTitle: strings.saveProjectExport,
      );
      if (uri != null && mounted) _showMessage(strings.projectExported);
    } on ProjectExportMissingFilesException {
      if (mounted) _showMessage(strings.projectExportMissingFiles);
    } catch (_) {
      if (mounted) _showMessage(strings.projectExportFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _fileName() {
    final slug = widget.project.name
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    return '${slug.isEmpty ? 'project' : slug}-export.zip';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showReplacingSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final allSelected =
        _selectedFolderIds.length == _folderById.length && _includeUnfiled;
    return Scaffold(
      backgroundColor: appPageColor(context),
      appBar: AppBar(
        backgroundColor: appPageColor(context),
        title: Text(strings.exportProject),
      ),
      body: Column(
        children: [
          if (_busy) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
              children: [
                _introCard(context, strings),
                const SizedBox(height: 18),
                _sectionHeading(
                  context,
                  strings.exportFolderSelection,
                  trailing: Wrap(
                    spacing: 2,
                    children: [
                      TextButton(
                        onPressed: _busy || allSelected
                            ? null
                            : () => _setAllFolders(true),
                        child: Text(strings.exportSelectAll),
                      ),
                      TextButton(
                        onPressed:
                            _busy ||
                                (_selectedFolderIds.isEmpty && !_includeUnfiled)
                            ? null
                            : () => _setAllFolders(false),
                        child: Text(strings.exportClearSelection),
                      ),
                    ],
                  ),
                ),
                _surfaceCard(
                  context,
                  children: [
                    if (_folders.isEmpty)
                      ListTile(
                        leading: const Icon(Icons.folder_open_outlined),
                        title: Text(strings.projectExportNoFolders),
                      )
                    else
                      for (final (folder, depth) in orderedProjectFolders(
                        _folders,
                      ))
                        _folderTile(context, folder, depth),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      enabled: !_busy,
                      title: Text(strings.exportUnfiledItems),
                      leading: Icon(
                        _includeUnfiled
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: _includeUnfiled
                            ? brandBlue
                            : appMutedText(context),
                      ),
                      onTap: _busy
                          ? null
                          : () => setState(
                              () => _includeUnfiled = !_includeUnfiled,
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (_contentTypes.contains(ProjectExportContentType.tasks)) ...[
                  _sectionHeading(
                    context,
                    strings.exportTasksToInclude,
                    trailing: Wrap(
                      spacing: 2,
                      children: [
                        TextButton(
                          onPressed:
                              _busy ||
                                  _selectedTaskIds.length ==
                                      _eligibleTasks.length
                              ? null
                              : () => setState(
                                  () => _selectedTaskIds.addAll(
                                    _eligibleTasks.map((task) => task.id),
                                  ),
                                ),
                          child: Text(strings.exportSelectAll),
                        ),
                        TextButton(
                          onPressed: _busy || _selectedTaskIds.isEmpty
                              ? null
                              : () => setState(_selectedTaskIds.clear),
                          child: Text(strings.exportClearSelection),
                        ),
                      ],
                    ),
                  ),
                  _surfaceCard(
                    context,
                    children: [
                      SwitchListTile(
                        value: _chooseTasksIndividually,
                        onChanged: _busy
                            ? null
                            : (value) => setState(
                                () => _chooseTasksIndividually = value,
                              ),
                        title: Text(strings.exportChooseTasksIndividually),
                      ),
                      if (_chooseTasksIndividually) ...[
                        if (_eligibleTasks.isEmpty)
                          ListTile(title: Text(strings.noTasksInProject))
                        else
                          for (final task in _eligibleTasks)
                            ListTile(
                              dense: true,
                              enabled: !_busy,
                              title: Text(task.title),
                              subtitle: task.folderId == null
                                  ? Text(strings.unsorted)
                                  : Text(
                                      _folderById[task.folderId]?.name ??
                                          strings.unsorted,
                                    ),
                              trailing: Checkbox(
                                value: _selectedTaskIds.contains(task.id),
                                onChanged: _busy
                                    ? null
                                    : (selected) => setState(() {
                                        if (selected == true) {
                                          _selectedTaskIds.add(task.id);
                                        } else {
                                          _selectedTaskIds.remove(task.id);
                                        }
                                      }),
                              ),
                              onTap: _busy
                                  ? null
                                  : () => setState(() {
                                      if (!_selectedTaskIds.add(task.id)) {
                                        _selectedTaskIds.remove(task.id);
                                      }
                                    }),
                            ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                ],
                _sectionHeading(context, strings.exportContentTypes),
                _surfaceCard(
                  context,
                  children: [
                    for (final type in ProjectExportContentType.values)
                      ListTile(
                        enabled: !_busy,
                        leading: Icon(
                          _contentTypeIcon(type),
                          color: _contentTypes.contains(type)
                              ? brandBlue
                              : appMutedText(context),
                        ),
                        title: Text(_contentTypeLabel(strings, type)),
                        trailing: Checkbox(
                          value: _contentTypes.contains(type),
                          onChanged: _busy
                              ? null
                              : (selected) => setState(() {
                                  if (selected == true) {
                                    _contentTypes.add(type);
                                  } else {
                                    _contentTypes.remove(type);
                                  }
                                }),
                        ),
                        onTap: _busy
                            ? null
                            : () => setState(() {
                                if (!_contentTypes.add(type)) {
                                  _contentTypes.remove(type);
                                }
                              }),
                      ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile(
                      value: _includeRelated,
                      onChanged: _busy
                          ? null
                          : (value) => setState(() => _includeRelated = value),
                      title: Text(strings.exportIncludeRelated),
                      subtitle: Text(strings.exportIncludeRelatedDescription),
                    ),
                    SwitchListTile(
                      value: _includeCompletedTasks,
                      onChanged: _busy
                          ? null
                          : (value) =>
                                setState(() => _includeCompletedTasks = value),
                      title: Text(strings.exportIncludeCompleted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _export,
                  icon: _busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.file_download_outlined),
                  label: Text(
                    _busy
                        ? strings.exportProjectBusy
                        : strings.exportProjectAction,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _introCard(BuildContext context, AppLocalizations strings) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: appSurfaceColor(context),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.archive_outlined, color: brandBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                strings.exportProjectDescription,
                style: TextStyle(color: appMutedText(context)),
              ),
            ),
          ],
        ),
      );

  Widget _sectionHeading(
    BuildContext context,
    String title, {
    Widget? trailing,
  }) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 0, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        ?trailing,
      ],
    ),
  );

  Widget _surfaceCard(BuildContext context, {required List<Widget> children}) =>
      Container(
        decoration: BoxDecoration(
          color: appSurfaceColor(context),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      );

  Widget _folderTile(BuildContext context, ProjectFolder folder, int depth) {
    final value = _folderValue(folder.id);
    return ListTile(
      enabled: !_busy,
      contentPadding: EdgeInsetsDirectional.only(
        start: 16 + (depth * 22),
        end: 12,
      ),
      leading: Checkbox(
        value: value,
        tristate: true,
        onChanged: _busy ? null : (_) => _toggleFolder(folder.id),
      ),
      title: Text(folder.name),
      onTap: _busy ? null : () => _toggleFolder(folder.id),
    );
  }
}
