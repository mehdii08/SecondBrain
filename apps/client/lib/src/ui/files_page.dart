import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../data/attachment_storage_contract.dart';
import '../domain/organization.dart';
import 'project_destination_picker.dart';
import 'design.dart';
import 'folders_page.dart';
import 'tags_page.dart';

Future<void> showFileCaptureSheet(
  BuildContext context,
  OrganizationController organization, {
  required String? projectId,
  ContentReference? linkTo,
}) async {
  final strings = AppLocalizations.of(context);
  String? selectedFolderId;
  List<String> selectedTagIds = const [];
  final option = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: appPageColor(context),
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => FractionallySizedBox(
        heightFactor: 0.84,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const _SheetHandle(),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 10),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: Icon(Icons.close),
                      tooltip: MaterialLocalizations.of(sheetContext)
                          .closeButtonTooltip,
                    ),
                    Expanded(
                      child: Text(
                        strings.uploadFiles,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom: 18 + MediaQuery.viewInsetsOf(sheetContext).bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (projectId != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            12,
                            0,
                            12,
                            10,
                          ),
                          child: Card(
                            color: appSurfaceColor(context),
                            child: ListTile(
                              leading: Icon(Icons.folder_outlined),
                              title: Text(strings.folder),
                              trailing: Text(
                                selectedFolderId == null
                                    ? strings.projectRoot
                                    : organization.folders
                                              .where(
                                                (folder) =>
                                                    folder.id ==
                                                    selectedFolderId,
                                              )
                                              .firstOrNull
                                              ?.name ??
                                          strings.projectRoot,
                                style: TextStyle(color: brandBlue),
                              ),
                              onTap: () async {
                                final choice = await showProjectFolderPicker(
                                  sheetContext,
                                  organization,
                                  projectId: projectId,
                                  selectedFolderId: selectedFolderId,
                                );
                                if (choice != null) {
                                  setSheetState(
                                    () => selectedFolderId = choice.folderId,
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          0,
                          12,
                          10,
                        ),
                        child: Card(
                          color: appSurfaceColor(context),
                          child: ListTile(
                            leading: Icon(Icons.sell_outlined),
                            title: Text(strings.tags),
                            trailing: Text(
                              selectedTagIds.isEmpty
                                  ? strings.select
                                  : '${selectedTagIds.length}',
                              style: TextStyle(color: brandBlue),
                            ),
                            onTap: () async {
                              final selected = await showProjectTagPicker(
                                sheetContext,
                                organization,
                                projectId: projectId,
                                selectedTagIds: selectedTagIds,
                              );
                              if (selected != null) {
                                setSheetState(() => selectedTagIds = selected);
                              }
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          0,
                          12,
                          18,
                        ),
                        child: Material(
                          color: appSurfaceColor(context),
                          borderRadius: BorderRadius.circular(22),
                          child: Column(
                            children: [
                              _CaptureRow(
                                title: strings.takePhoto,
                                subtitle: strings.useCamera,
                                icon: Icons.photo_camera_outlined,
                                tint: brandBlue,
                                onTap: () =>
                                    Navigator.pop(sheetContext, 'camera'),
                              ),
                              const Divider(height: 1, indent: 72),
                              _CaptureRow(
                                title: strings.photoLibrary,
                                subtitle: strings.choosePhotos,
                                icon: Icons.image_outlined,
                                tint: const Color(0xFFE77878),
                                onTap: () =>
                                    Navigator.pop(sheetContext, 'gallery'),
                              ),
                              const Divider(height: 1, indent: 72),
                              _CaptureRow(
                                title: strings.deviceFiles,
                                subtitle: strings.pdfsAndDocuments,
                                icon: Icons.description_outlined,
                                tint: const Color(0xFFD49D3D),
                                onTap: () =>
                                    Navigator.pop(sheetContext, 'file'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (option == null || !context.mounted) return;
  try {
    String name;
    String mimeType;
    Uint8List bytes;
    if (option == 'camera' || option == 'gallery') {
      final picked = await ImagePicker().pickImage(
        source: option == 'camera' ? ImageSource.camera : ImageSource.gallery,
      );
      if (picked == null) return;
      name = picked.name;
      mimeType = picked.mimeType ?? 'image/jpeg';
      bytes = await picked.readAsBytes();
    } else {
      final picked = await FilePicker.pickFile();
      if (picked == null) return;
      name = picked.name;
      mimeType = _mimeTypeFor(name);
      bytes = await picked.readAsBytes();
    }
    await organization.addAttachment(
      fileName: name,
      mimeType: mimeType,
      bytes: bytes,
      projectId: projectId,
      folderId: selectedFolderId,
      tagIds: selectedTagIds,
      linkTo: linkTo,
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showReplacingSnackBar(
        SnackBar(content: Text(strings.fileImportFailed)),
      );
    }
  }
}

class FilesListView extends StatelessWidget {
  const FilesListView({
    super.key,
    required this.organization,
    required this.attachments,
    required this.heading,
    required this.emptyMessage,
    required this.onAdd,
  });

  final OrganizationController organization;
  final List<StoredAttachment> attachments;
  final String heading;
  final String emptyMessage;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final storage = organization.attachmentStorage;
    final storedBytes = attachments.fold<int>(
      0,
      (total, file) => total + file.sizeBytes,
    );
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 14, 12, 24),
      children: [
        if (attachments.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 6),
            child: Text(
              strings.fileStoredLocally(_formatBytes(storedBytes)),
              style: TextStyle(fontSize: 12, color: appMutedText(context)),
            ),
          ),
        if (attachments.isEmpty)
          ContentEmptyState(
            message: emptyMessage,
            actionLabel: strings.newFile,
            kind: ContentKind.file,
            onAdd: onAdd,
          )
        else
          ContentGroup(
            kind: ContentKind.file,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ContentGroupHeading(
                  kind: ContentKind.file,
                  title: heading,
                  count: attachments.length,
                  addLabel: strings.newFile,
                  onAdd: onAdd,
                ),
                if (storage == null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(strings.fileUnavailable),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: attachments.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.88,
                        ),
                    itemBuilder: (context, index) => _AttachmentCard(
                      attachment: attachments[index],
                      storage: storage,
                      organization: organization,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AttachmentCard extends StatelessWidget {
  const _AttachmentCard({
    required this.attachment,
    required this.storage,
    required this.organization,
  });

  final StoredAttachment attachment;
  final AttachmentStorage storage;
  final OrganizationController organization;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => openAttachmentPreview(context, attachment, organization),
    onLongPress: () =>
        _showAttachmentActions(context, attachment, organization),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AttachmentThumbnail(attachment: attachment, storage: storage),
          Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsetsDirectional.fromSTEB(8, 18, 8, 8),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC000000)],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (organization.folders
                          .where((folder) => folder.id == attachment.folderId)
                          .firstOrNull
                          ?.name
                      case final folderName?)
                    Text(
                      folderName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  if (attachment.tagIds.isNotEmpty)
                    Text(
                      _tagNames(organization, attachment.tagIds),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  Text(
                    attachment.fileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            top: 3,
            start: 3,
            child: Material(
              color: appSurfaceColor(context).withValues(alpha: 0.9),
              shape: const CircleBorder(),
              child: SizedBox(
                width: 34,
                height: 34,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  tooltip: AppLocalizations.of(context).moreActions,
                  onPressed: () =>
                      _showAttachmentActions(context, attachment, organization),
                  icon: Icon(Icons.more_vert, size: 20),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 6,
            end: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _fileKind(attachment),
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class AttachmentThumbnail extends StatelessWidget {
  const AttachmentThumbnail({
    super.key,
    required this.attachment,
    required this.storage,
  });

  final StoredAttachment attachment;
  final AttachmentStorage storage;

  @override
  Widget build(BuildContext context) {
    if (!attachment.mimeType.startsWith('image/')) {
      return ColoredBox(
        color: const Color(0xFFE8E8EC),
        child: Center(
          child: Icon(
            attachment.mimeType == 'application/pdf'
                ? Icons.picture_as_pdf_outlined
                : Icons.insert_drive_file_outlined,
            size: 42,
            color: brandBlue,
          ),
        ),
      );
    }
    return FutureBuilder<Uint8List?>(
      future: storage.get(attachment.id),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null || bytes.isEmpty) {
          return const ColoredBox(
            color: Color(0xFFE8E8EC),
            child: Center(child: Icon(Icons.broken_image_outlined)),
          );
        }
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const ColoredBox(
            color: Color(0xFFE8E8EC),
            child: Center(child: Icon(Icons.broken_image_outlined)),
          ),
        );
      },
    );
  }
}

Future<void> openAttachmentPreview(
  BuildContext context,
  StoredAttachment attachment,
  OrganizationController organization,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  builder: (context) =>
      _AttachmentPreview(attachment: attachment, organization: organization),
);

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({
    required this.attachment,
    required this.organization,
  });

  final StoredAttachment attachment;
  final OrganizationController organization;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final storage = organization.attachmentStorage;
    if (storage == null) return Center(child: Text(strings.fileUnavailable));
    return FutureBuilder<Uint8List?>(
      future: storage.get(attachment.id),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        return Column(
          children: [
            const _SheetHandle(),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close),
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                  ),
                  Expanded(
                    child: Text(
                      attachment.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (action) => _handleAttachmentAction(
                      context,
                      action,
                      attachment,
                      organization,
                    ),
                    itemBuilder: (context) =>
                        _attachmentActions(context, attachment),
                  ),
                ],
              ),
            ),
            Expanded(
              child: snapshot.connectionState != ConnectionState.done
                  ? const Center(child: CircularProgressIndicator())
                  : bytes == null || bytes.isEmpty
                  ? Center(child: Text(strings.fileUnavailable))
                  : attachment.mimeType.startsWith('image/')
                  ? InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 5,
                      child: Center(
                        child: Image.memory(bytes, fit: BoxFit.contain),
                      ),
                    )
                  : attachment.mimeType == 'application/pdf'
                  ? PdfViewer.data(bytes, sourceName: attachment.fileName)
                  : _FileDetails(attachment: attachment, strings: strings),
            ),
            if (!attachment.mimeType.startsWith('image/') &&
                attachment.mimeType != 'application/pdf')
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 18),
                child: FilledButton.icon(
                  onPressed: () => _saveCopy(context, attachment, storage),
                  icon: Icon(Icons.download_outlined),
                  label: Text(strings.saveACopy),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FileDetails extends StatelessWidget {
  const _FileDetails({required this.attachment, required this.strings});

  final StoredAttachment attachment;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insert_drive_file_outlined, size: 64, color: brandBlue),
          const SizedBox(height: 14),
          Text(attachment.fileName, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            '${attachment.mimeType} · ${_formatBytes(attachment.sizeBytes)}',
            textAlign: TextAlign.center,
            style: TextStyle(color: appMutedText(context)),
          ),
        ],
      ),
    ),
  );
}

List<PopupMenuEntry<String>> _attachmentActions(
  BuildContext context,
  StoredAttachment attachment,
) {
  final strings = AppLocalizations.of(context);
  return [
    PopupMenuItem(value: 'rename', child: Text(strings.renameFile)),
    if (attachment.projectId != null)
      PopupMenuItem(value: 'folder', child: Text(strings.folder)),
    PopupMenuItem(value: 'tags', child: Text(strings.tags)),
    PopupMenuItem(value: 'move', child: Text(strings.moveToLocation)),
    PopupMenuItem(value: 'save', child: Text(strings.saveACopy)),
    PopupMenuItem(value: 'delete', child: Text(strings.delete)),
  ];
}

Future<void> _showAttachmentActions(
  BuildContext context,
  StoredAttachment attachment,
  OrganizationController organization,
) async {
  final action = await showModalBottomSheet<String>(
    context: context,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: appPageColor(context),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _SheetHandle(),
          for (final item in [
            'rename',
            if (attachment.projectId != null) 'folder',
            'tags',
            'move',
            'save',
            'delete',
          ])
            ListTile(
              leading: Icon(_attachmentActionIcon(item)),
              title: Text(_attachmentActionTitle(context, item)),
              textColor: item == 'delete' ? Colors.red : null,
              onTap: () => Navigator.pop(sheetContext, item),
            ),
        ],
      ),
    ),
  );
  if (action != null && context.mounted) {
    await _handleAttachmentAction(context, action, attachment, organization);
  }
}

String _attachmentActionTitle(BuildContext context, String action) {
  final strings = AppLocalizations.of(context);
  return switch (action) {
    'rename' => strings.renameFile,
    'folder' => strings.folder,
    'tags' => strings.tags,
    'move' => strings.moveToLocation,
    'save' => strings.saveACopy,
    _ => strings.delete,
  };
}

IconData _attachmentActionIcon(String action) => switch (action) {
  'rename' => Icons.drive_file_rename_outline,
  'folder' => Icons.folder_outlined,
  'tags' => Icons.sell_outlined,
  'move' => Icons.drive_file_move_outline,
  'save' => Icons.download_outlined,
  _ => Icons.delete_outline,
};

Future<void> _handleAttachmentAction(
  BuildContext context,
  String action,
  StoredAttachment attachment,
  OrganizationController organization,
) async {
  switch (action) {
    case 'rename':
      final strings = AppLocalizations.of(context);
      final controller = TextEditingController(text: attachment.fileName);
      final name = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(strings.renameFile),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(labelText: strings.fileName),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text),
              child: Text(strings.save),
            ),
          ],
        ),
      );
      controller.dispose();
      if (name == null || name.trim().isEmpty || !context.mounted) return;
      await organization.updateAttachment(
        attachment.copyWith(fileName: name.trim()),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showReplacingSnackBar(SnackBar(content: Text(strings.fileRenamed)));
      }
    case 'move':
      await _moveAttachment(context, attachment, organization);
    case 'folder':
      await _moveAttachmentToFolder(context, attachment, organization);
    case 'tags':
      await _editAttachmentTags(context, attachment, organization);
    case 'save':
      final storage = organization.attachmentStorage;
      if (storage != null) await _saveCopy(context, attachment, storage);
    case 'delete':
      await _deleteAttachment(context, attachment, organization);
  }
}

String _tagNames(OrganizationController organization, List<String> tagIds) =>
    organization.tags
        .where((tag) => tagIds.contains(tag.id))
        .map((tag) => tag.name)
        .join(' · ');

Future<void> _editAttachmentTags(
  BuildContext context,
  StoredAttachment attachment,
  OrganizationController organization,
) async {
  final selected = await showProjectTagPicker(
    context,
    organization,
    projectId: attachment.projectId,
    selectedTagIds: attachment.tagIds,
  );
  if (selected == null) return;
  await organization.updateAttachment(attachment.copyWith(tagIds: selected));
}

Future<void> _moveAttachmentToFolder(
  BuildContext context,
  StoredAttachment attachment,
  OrganizationController organization,
) async {
  final projectId = attachment.projectId;
  if (projectId == null) return;
  final choice = await showProjectFolderPicker(
    context,
    organization,
    projectId: projectId,
    selectedFolderId: attachment.folderId,
  );
  if (choice == null) return;
  await organization.updateAttachment(
    attachment.copyWith(folderId: choice.folderId),
  );
}

Future<void> _moveAttachment(
  BuildContext context,
  StoredAttachment attachment,
  OrganizationController organization,
) async {
  final strings = AppLocalizations.of(context);
  final destination = await showProjectDestinationPicker(context, organization);
  if (destination == null || !context.mounted) return;
  if (destination.projectId == attachment.projectId) return;
  final projectName = destination.projectId == null
      ? strings.inboxLocation
      : organization.projects
            .where((project) => project.id == destination.projectId)
            .firstOrNull
            ?.name;
  if (projectName == null) return;
  final message = attachment.folderId == null
      ? strings.moveItemConfirm(1, projectName)
      : '${strings.moveItemConfirm(1, projectName)}\n\n${strings.folderClearedOnMove}';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.confirm),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(strings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(strings.move),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final nextTagIds = await showProjectTagMoveOptions(
    context,
    organization,
    tagIds: attachment.tagIds,
    destinationProjectId: destination.projectId,
  );
  if (nextTagIds == null || !context.mounted) return;
  await organization.updateAttachment(
    attachment.copyWith(
      projectId: destination.projectId,
      folderId: null,
      tagIds: nextTagIds,
    ),
  );
}

Future<void> _deleteAttachment(
  BuildContext context,
  StoredAttachment attachment,
  OrganizationController organization,
) async {
  final strings = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.delete),
      content: Text(strings.deleteFileConfirmation(attachment.fileName)),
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
  if (confirmed != true) return;
  try {
    final deletion = await organization.deleteAttachment(attachment);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showReplacingSnackBar(
        SnackBar(
          content: Text(strings.fileDeleted),
          action: SnackBarAction(
            label: strings.undo,
            onPressed: () => organization.restoreAttachment(deletion),
          ),
        ),
      );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showReplacingSnackBar(SnackBar(content: Text(strings.fileUnavailable)));
    }
  }
}

Future<void> _saveCopy(
  BuildContext context,
  StoredAttachment attachment,
  AttachmentStorage storage,
) async {
  final strings = AppLocalizations.of(context);
  try {
    final bytes = await storage.get(attachment.id);
    if (bytes == null) throw StateError('File bytes are missing.');
    await FilePicker.saveFile(
      fileName: attachment.fileName,
      bytes: bytes,
      mimeType: attachment.mimeType,
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showReplacingSnackBar(SnackBar(content: Text(strings.fileUnavailable)));
    }
  }
}

class _CaptureRow extends StatelessWidget {
  const _CaptureRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: tint),
    title: Text(title),
    subtitle: Text(subtitle, style: TextStyle(color: appMutedText(context))),
    trailing: Icon(Icons.chevron_right, color: appMutedText(context)),
    onTap: onTap,
  );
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

String _mimeTypeFor(String fileName) {
  final extension = fileName.split('.').last.toLowerCase();
  return switch (extension) {
    'pdf' => 'application/pdf',
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'gif' => 'image/gif',
    'webp' => 'image/webp',
    'svg' => 'image/svg+xml',
    'txt' => 'text/plain',
    'csv' => 'text/csv',
    'json' => 'application/json',
    'doc' => 'application/msword',
    'docx' =>
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'xls' => 'application/vnd.ms-excel',
    'xlsx' =>
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'ppt' => 'application/vnd.ms-powerpoint',
    'pptx' => 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    _ => 'application/octet-stream',
  };
}

String _fileKind(StoredAttachment attachment) {
  if (attachment.mimeType == 'application/pdf') return 'PDF';
  if (attachment.mimeType.startsWith('image/')) return 'image';
  final extension = attachment.fileName.split('.').last;
  return extension == attachment.fileName ? 'file' : extension.toUpperCase();
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}
