import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'design.dart';

class ProjectFolderChoice {
  const ProjectFolderChoice(this.folderId);
  final String? folderId;
}

Future<ProjectFolderChoice?> showProjectFolderPicker(
  BuildContext context,
  OrganizationController organization, {
  required String projectId,
  String? selectedFolderId,
}) => showModalBottomSheet<ProjectFolderChoice>(
  context: context,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  builder: (_) => _FolderPickerSheet(
    organization: organization,
    projectId: projectId,
    selectedFolderId: selectedFolderId,
  ),
);

Future<void> showProjectFolderManager(
  BuildContext context,
  OrganizationController organization, {
  required String projectId,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  builder: (_) =>
      _FolderManagerSheet(organization: organization, projectId: projectId),
);

class _FolderPickerSheet extends StatelessWidget {
  const _FolderPickerSheet({
    required this.organization,
    required this.projectId,
    required this.selectedFolderId,
  });

  final OrganizationController organization;
  final String projectId;
  final String? selectedFolderId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final folders = organization.folders
          .where((folder) => folder.projectId == projectId)
          .toList();
      final height = MediaQuery.sizeOf(context).height * 0.76;
      return SafeArea(
        top: false,
        child: SizedBox(
          height: height,
          child: Column(
            children: [
              const _SheetHandle(),
              SheetHeading(
                title: strings.selectFolder,
                onClose: () => Navigator.pop(context),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.projectRoot,
                        style: TextStyle(
                          color: appMutedText(context),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final name = await _askFolderName(
                          context,
                          title: strings.newFolder,
                          initialName: '',
                        );
                        if (name == null || !context.mounted) return;
                        try {
                          final folder = await organization.saveFolder(
                            projectId: projectId,
                            parentFolderId: null,
                            name: name,
                          );
                          if (context.mounted) {
                            Navigator.pop(
                              context,
                              ProjectFolderChoice(folder.id),
                            );
                          }
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(strings.folderNameConflict),
                              ),
                            );
                          }
                        }
                      },
                      icon: Icon(Icons.folder_outlined, size: 19),
                      label: Text(strings.newFolder),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 20),
                  children: [
                    _FolderChoiceRow(
                      title: strings.unsorted,
                      subtitle: strings.straightIntoProject,
                      selected: selectedFolderId == null,
                      onTap: () => Navigator.pop(
                        context,
                        const ProjectFolderChoice(null),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (folders.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            strings.noProjectFolders,
                            style: TextStyle(color: appMutedText(context)),
                          ),
                        ),
                      )
                    else
                      for (final (folder, depth) in orderedProjectFolders(
                        folders,
                      ))
                        _FolderChoiceRow(
                          title: folder.name,
                          selected: selectedFolderId == folder.id,
                          depth: depth,
                          onTap: () => Navigator.pop(
                            context,
                            ProjectFolderChoice(folder.id),
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _FolderChoiceRow extends StatelessWidget {
  const _FolderChoiceRow({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.depth = 0,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final int depth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: depth * 18.0),
    child: Material(
      color: selected ? const Color(0xFFEAF4FF) : appSurfaceColor(context),
      borderRadius: BorderRadius.circular(18),
      child: ListTile(
        leading: Icon(
          depth == 0 ? Icons.folder_outlined : Icons.subdirectory_arrow_right,
          color: selected ? brandBlue : appMutedText(context),
        ),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: selected ? Icon(Icons.check, color: brandBlue) : null,
        onTap: onTap,
      ),
    ),
  );
}

class _FolderManagerSheet extends StatelessWidget {
  const _FolderManagerSheet({
    required this.organization,
    required this.projectId,
  });

  final OrganizationController organization;
  final String projectId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final folders = organization.folders
          .where((folder) => folder.projectId == projectId)
          .toList();
      return SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.88,
          child: Column(
            children: [
              const _SheetHandle(),
              SheetHeading(
                title: strings.manageFolders,
                onClose: () => Navigator.pop(context),
                onSave: () => _createFolder(context, null),
                saveIcon: Icons.check,
              ),
              Expanded(
                child: folders.isEmpty
                    ? Center(child: Text(strings.noProjectFolders))
                    : ListView(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          6,
                          12,
                          20,
                        ),
                        children: [
                          for (final (folder, depth) in orderedProjectFolders(
                            folders,
                          ))
                            _FolderManagerRow(
                              key: ValueKey(folder.id),
                              folder: folder,
                              depth: depth,
                              organization: organization,
                              onAddChild: () =>
                                  _createFolder(context, folder.id),
                              onRename: () => _renameFolder(context, folder),
                              onMove: () => _moveFolder(context, folder),
                              onDelete: () => _deleteFolder(context, folder),
                              onReorder: (delta) =>
                                  _reorderFolder(folder, delta),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Future<void> _createFolder(
    BuildContext context,
    String? parentFolderId,
  ) async {
    final strings = AppLocalizations.of(context);
    final name = await _askFolderName(
      context,
      title: strings.newFolder,
      initialName: '',
    );
    if (name == null || !context.mounted) return;
    try {
      await organization.saveFolder(
        projectId: projectId,
        parentFolderId: parentFolderId,
        name: name,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.folderNameConflict)));
      }
    }
  }

  Future<void> _renameFolder(BuildContext context, ProjectFolder folder) async {
    final strings = AppLocalizations.of(context);
    final name = await _askFolderName(
      context,
      title: strings.renameFolder,
      initialName: folder.name,
    );
    if (name == null || !context.mounted) return;
    try {
      await organization.saveFolder(
        existing: folder,
        projectId: projectId,
        parentFolderId: folder.parentFolderId,
        name: name,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.folderNameConflict)));
      }
    }
  }

  Future<void> _moveFolder(BuildContext context, ProjectFolder folder) async {
    final descendants = _descendantIds(organization.folders, folder.id);
    final result = await showModalBottomSheet<ProjectFolderChoice>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) {
        final strings = AppLocalizations.of(sheetContext);
        final choices = organization.folders
            .where(
              (candidate) =>
                  candidate.projectId == projectId &&
                  candidate.id != folder.id &&
                  !descendants.contains(candidate.id),
            )
            .toList();
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(12),
            children: [
              SheetHeading(
                title: strings.moveFolder,
                onClose: () => Navigator.pop(sheetContext),
              ),
              _FolderChoiceRow(
                title: strings.projectRoot,
                selected: folder.parentFolderId == null,
                onTap: () => Navigator.pop(
                  sheetContext,
                  const ProjectFolderChoice(null),
                ),
              ),
              for (final (target, depth) in orderedProjectFolders(choices))
                _FolderChoiceRow(
                  title: target.name,
                  depth: depth,
                  selected: folder.parentFolderId == target.id,
                  onTap: () => Navigator.pop(
                    sheetContext,
                    ProjectFolderChoice(target.id),
                  ),
                ),
            ],
          ),
        );
      },
    );
    if (result == null ||
        !context.mounted ||
        result.folderId == folder.parentFolderId) {
      return;
    }
    try {
      await organization.saveFolder(
        existing: folder,
        projectId: projectId,
        parentFolderId: result.folderId,
        name: folder.name,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).folderNameConflict),
          ),
        );
      }
    }
  }

  Future<void> _deleteFolder(BuildContext context, ProjectFolder folder) async {
    final strings = AppLocalizations.of(context);
    final hasParent = folder.parentFolderId != null;
    final destination = await showDialog<String?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.deleteFolder),
        content: Text(strings.deleteFolderMoveContents(folder.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'cancel'),
            child: Text(strings.cancel),
          ),
          if (hasParent)
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'parent'),
              child: Text(strings.moveToParentFolder),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'root'),
            child: Text(strings.moveToProjectRoot),
          ),
        ],
      ),
    );
    if (destination == null || destination == 'cancel' || !context.mounted) {
      return;
    }
    final destinationId = destination == 'parent'
        ? folder.parentFolderId
        : null;
    try {
      final deletion = await organization.deleteFolder(
        folder,
        destinationFolderId: destinationId,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(strings.folderDeleted),
              action: SnackBarAction(
                label: strings.undo,
                onPressed: () => organization.restoreFolderDeletion(deletion),
              ),
            ),
          );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.folderMoveConflict)));
      }
    }
  }

  Future<void> _reorderFolder(ProjectFolder folder, int delta) async {
    final siblings =
        organization.folders
            .where(
              (candidate) =>
                  candidate.projectId == projectId &&
                  candidate.parentFolderId == folder.parentFolderId,
            )
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final index = siblings.indexWhere((candidate) => candidate.id == folder.id);
    final target = index + delta;
    if (index < 0 || target < 0 || target >= siblings.length) return;
    final item = siblings.removeAt(index);
    siblings.insert(target, item);
    await organization.reorderFolders(siblings);
  }
}

class _FolderManagerRow extends StatelessWidget {
  const _FolderManagerRow({
    super.key,
    required this.folder,
    required this.depth,
    required this.organization,
    required this.onAddChild,
    required this.onRename,
    required this.onMove,
    required this.onDelete,
    required this.onReorder,
  });

  final ProjectFolder folder;
  final int depth;
  final OrganizationController organization;
  final VoidCallback onAddChild;
  final VoidCallback onRename;
  final VoidCallback onMove;
  final VoidCallback onDelete;
  final ValueChanged<int> onReorder;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final taskCount = organization.tasks
        .where((task) => task.folderId == folder.id)
        .length;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: depth * 18.0, bottom: 6),
      child: Material(
        color: appSurfaceColor(context),
        borderRadius: BorderRadius.circular(18),
        child: ListTile(
          leading: Icon(Icons.folder_outlined, color: brandBlue),
          title: Text(folder.name),
          subtitle: Text(strings.folderTaskCount(taskCount)),
          trailing: PopupMenuButton<String>(
            tooltip: strings.moreActions,
            onSelected: (choice) {
              switch (choice) {
                case 'add':
                  onAddChild();
                case 'rename':
                  onRename();
                case 'move':
                  onMove();
                case 'up':
                  onReorder(-1);
                case 'down':
                  onReorder(1);
                case 'delete':
                  onDelete();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'add', child: Text(strings.addSubfolder)),
              PopupMenuItem(value: 'rename', child: Text(strings.renameFolder)),
              PopupMenuItem(value: 'move', child: Text(strings.moveFolder)),
              PopupMenuItem(value: 'up', child: Text(strings.moveUp)),
              PopupMenuItem(value: 'down', child: Text(strings.moveDown)),
              PopupMenuItem(value: 'delete', child: Text(strings.deleteFolder)),
            ],
          ),
        ),
      ),
    );
  }
}

Future<String?> _askFolderName(
  BuildContext context, {
  required String title,
  required String initialName,
}) async {
  final strings = AppLocalizations.of(context);
  final controller = TextEditingController(text: initialName);
  final name = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: strings.folderName),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(strings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
          child: Text(strings.save),
        ),
      ],
    ),
  );
  controller.dispose();
  return name == null || name.trim().isEmpty ? null : name.trim();
}

List<(ProjectFolder, int)> orderedProjectFolders(List<ProjectFolder> folders) {
  final children = <String?, List<ProjectFolder>>{};
  for (final folder in folders) {
    children.putIfAbsent(folder.parentFolderId, () => []).add(folder);
  }
  for (final group in children.values) {
    group.sort((a, b) => a.order.compareTo(b.order));
  }
  final result = <(ProjectFolder, int)>[];
  final visited = <String>{};
  void visit(String? parentId, int depth) {
    for (final folder in children[parentId] ?? const <ProjectFolder>[]) {
      if (!visited.add(folder.id)) continue;
      result.add((folder, depth));
      visit(folder.id, depth + 1);
    }
  }

  visit(null, 0);
  return result;
}

Set<String> _descendantIds(List<ProjectFolder> folders, String folderId) {
  final descendants = <String>{};
  void visit(String parentId) {
    for (final child in folders.where(
      (item) => item.parentFolderId == parentId,
    )) {
      if (descendants.add(child.id)) visit(child.id);
    }
  }

  visit(folderId);
  return descendants;
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Container(
      width: 42,
      height: 4,
      decoration: BoxDecoration(
        color: const Color(0xFFD4D2DA),
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}
