import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import '../services/link_metadata_service.dart';
import 'design.dart';
import 'project_destination_picker.dart';
import 'folders_page.dart';
import 'tags_page.dart';

Future<void> showLinkEditor(
  BuildContext context,
  OrganizationController organization, {
  SavedLink? link,
  String? projectId,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  builder: (_) => _LinkEditorSheet(
    organization: organization,
    link: link,
    projectId: projectId,
  ),
);

class LinksListView extends StatelessWidget {
  const LinksListView({
    super.key,
    required this.organization,
    required this.links,
    required this.heading,
    required this.emptyMessage,
    required this.projectId,
    required this.onAdd,
  });

  final OrganizationController organization;
  final List<SavedLink> links;
  final String heading;
  final String emptyMessage;
  final String? projectId;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 14, 12, 24),
      children: [
        Row(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: Text(
                heading,
                style: TextStyle(fontSize: 21, color: Color(0xFF55545B)),
              ),
            ),
            const Spacer(),
            Text(
              '${links.length}',
              style: TextStyle(color: appMutedText(context)),
            ),
            IconButton(
              onPressed: onAdd,
              tooltip: strings.addLink,
              icon: Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (links.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: appMutedText(context)),
              ),
            ),
          )
        else
          for (final link in links)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _SavedLinkCard(link: link, organization: organization),
            ),
      ],
    );
  }
}

class _SavedLinkCard extends StatelessWidget {
  const _SavedLinkCard({required this.link, required this.organization});

  final SavedLink link;
  final OrganizationController organization;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Material(
      color: appSurfaceColor(context),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _openSavedLink(context, link),
        onLongPress: () => _showLinkActions(context, link, organization),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _LinkThumbnail(link: link),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      link.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      link.host,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: appMutedText(context),
                        fontSize: 12,
                      ),
                    ),
                    if (link.folderId case final folderId?)
                      if (organization.folders
                              .where((folder) => folder.id == folderId)
                              .firstOrNull
                              ?.name
                          case final folderName?)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(top: 3),
                          child: Text(
                            folderName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: appMutedText(context),
                              fontSize: 12,
                            ),
                          ),
                        ),
                    if (link.tagIds.isNotEmpty)
                      Text(
                        organization.tags
                            .where((tag) => link.tagIds.contains(tag.id))
                            .map((tag) => tag.name)
                            .join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: appMutedText(context),
                          fontSize: 12,
                        ),
                      ),
                    if (link.displayDescription case final description?) ...[
                      const SizedBox(height: 4),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: appMutedText(context),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: strings.moreActions,
                onSelected: (action) =>
                    _handleLinkAction(context, action, link, organization),
                itemBuilder: (context) => _linkActions(context),
                icon: Icon(Icons.more_vert, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkThumbnail extends StatelessWidget {
  const _LinkThumbnail({required this.link});

  final SavedLink link;

  @override
  Widget build(BuildContext context) {
    final image = link.previewImageUrl;
    final favicon = link.faviconUrl;
    if (image != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          image,
          width: 96,
          height: 72,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallback(context, favicon),
        ),
      );
    }
    return _fallback(context, favicon);
  }

  Widget _fallback(BuildContext context, String? favicon) => Container(
    width: 96,
    height: 72,
    decoration: BoxDecoration(
      color: const Color(0xFFF9F9FA),
      border: Border.all(color: const Color(0xFFE7E6EB)),
      borderRadius: BorderRadius.circular(12),
    ),
    alignment: Alignment.center,
    child: favicon == null
        ? Icon(Icons.link, size: 28, color: appMutedText(context))
        : Image.network(
            favicon,
            width: 28,
            height: 28,
            errorBuilder: (_, _, _) =>
                Icon(Icons.link, size: 28, color: appMutedText(context)),
          ),
  );
}

class _LinkEditorSheet extends StatefulWidget {
  const _LinkEditorSheet({
    required this.organization,
    required this.projectId,
    this.link,
  });

  final OrganizationController organization;
  final SavedLink? link;
  final String? projectId;

  @override
  State<_LinkEditorSheet> createState() => _LinkEditorSheetState();
}

class _LinkEditorSheetState extends State<_LinkEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _url = TextEditingController();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _metadataService = const LinkMetadataService();
  Timer? _metadataDebounce;
  LinkPreviewMetadata? _preview;
  bool _saving = false;
  bool _fetchingPreview = false;
  String? folderId;
  List<String> tagIds = const [];

  @override
  void initState() {
    super.initState();
    final link = widget.link;
    _url.text = link?.url ?? '';
    _title.text = link?.title ?? '';
    _description.text = link?.description ?? '';
    folderId = link?.folderId;
    tagIds = List.of(link?.tagIds ?? const []);
    if (link != null) {
      _preview = LinkPreviewMetadata(
        title: link.previewTitle,
        description: link.previewDescription,
        imageUrl: link.previewImageUrl,
        faviconUrl: link.faviconUrl,
      );
    }
  }

  @override
  void dispose() {
    _metadataDebounce?.cancel();
    _url.dispose();
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _onUrlChanged(String value) {
    _metadataDebounce?.cancel();
    final uri = _normalizedHttpUri(value);
    if (uri == null) return;
    if (widget.link?.url != uri.toString()) _preview = null;
    _metadataDebounce = Timer(const Duration(milliseconds: 650), () {
      unawaited(_loadPreview(uri));
    });
  }

  Future<void> _pasteUrl() async {
    try {
      final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
      final value = clipboard?.text?.trim();
      if (value == null || value.isEmpty) return;
      _url.text = value;
      _onUrlChanged(value);
      if (mounted) setState(() {});
    } catch (_) {
      // Some browser contexts do not grant clipboard access.
    }
  }

  Future<void> _chooseFolder() async {
    final projectId = widget.link?.projectId ?? widget.projectId;
    if (projectId == null) return;
    final choice = await showProjectFolderPicker(
      context,
      widget.organization,
      projectId: projectId,
      selectedFolderId: folderId,
    );
    if (choice != null && mounted) {
      setState(() => folderId = choice.folderId);
    }
  }

  Future<void> _loadPreview(Uri uri) async {
    if (mounted) setState(() => _fetchingPreview = true);
    final preview = await _metadataService.fetch(uri);
    if (!mounted) return;
    if (_normalizedHttpUri(_url.text) != uri) {
      setState(() => _fetchingPreview = false);
      return;
    }
    setState(() {
      _fetchingPreview = false;
      _preview = preview;
      if (_title.text.trim().isEmpty && preview?.title != null) {
        _title.text = preview!.title!;
      }
      if (_description.text.trim().isEmpty && preview?.description != null) {
        _description.text = preview!.description!;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final uri = _normalizedHttpUri(_url.text)!;
    setState(() => _saving = true);
    try {
      await widget.organization.saveLink(
        existing: widget.link,
        projectId: widget.link?.projectId ?? widget.projectId,
        folderId: folderId,
        tagIds: tagIds,
        url: uri.toString(),
        title: _title.text,
        description: _description.text,
        previewTitle: _preview?.title,
        previewDescription: _preview?.description,
        previewImageUrl: _preview?.imageUrl,
        faviconUrl: _preview?.faviconUrl,
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final availableHeight =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    return SizedBox(
      height: availableHeight * 0.94,
      child: Form(
        key: _formKey,
        child: Column(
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
                    icon: Icon(Icons.close),
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                  ),
                  Expanded(
                    child: Text(
                      widget.link == null ? strings.addLink : strings.editLink,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: _saving ? null : _save,
                    tooltip: strings.save,
                    style: IconButton.styleFrom(backgroundColor: brandBlue),
                    icon: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(Icons.check, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 20, 24),
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 12,
                      bottom: 6,
                    ),
                    child: Text(
                      strings.linkUrl.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        color: appMutedText(context),
                      ),
                    ),
                  ),
                  _FieldSurface(
                    child: Row(
                      children: [
                        Padding(
                          padding: EdgeInsetsDirectional.only(start: 14),
                          child: Icon(Icons.link, color: appMutedText(context)),
                        ),
                        Expanded(
                          child: TextFormField(
                            controller: _url,
                            autofocus: true,
                            keyboardType: TextInputType.url,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              hintText: strings.pasteUrlHere,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 18,
                              ),
                            ),
                            onChanged: _onUrlChanged,
                            validator: (value) =>
                                _normalizedHttpUri(value ?? '') == null
                                ? strings.invalidLinkUrl
                                : null,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: TextButton.icon(
                            onPressed: _pasteUrl,
                            icon: Icon(Icons.content_paste, size: 18),
                            label: Text(strings.paste),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _FieldSurface(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _title,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            prefixIcon: Icon(Icons.subject),
                            hintText: strings.titleOptional,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 18,
                            ),
                          ),
                        ),
                        const Divider(height: 1, indent: 54),
                        TextFormField(
                          controller: _description,
                          minLines: 2,
                          maxLines: 5,
                          decoration: InputDecoration(
                            prefixIcon: const Padding(
                              padding: EdgeInsets.only(bottom: 34),
                              child: Icon(Icons.notes_outlined),
                            ),
                            hintText: strings.descriptionOptional,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if ((widget.link?.projectId ?? widget.projectId) != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(top: 12),
                      child: Card(
                        color: appSurfaceColor(context),
                        child: ListTile(
                          leading: Icon(Icons.folder_outlined),
                          title: Text(strings.folder),
                          trailing: Text(
                            folderId == null
                                ? strings.projectRoot
                                : widget.organization.folders
                                          .where(
                                            (folder) => folder.id == folderId,
                                          )
                                          .firstOrNull
                                          ?.name ??
                                      strings.projectRoot,
                            style: TextStyle(color: brandBlue),
                          ),
                          onTap: _chooseFolder,
                        ),
                      ),
                    ),
                  Card(
                    color: appSurfaceColor(context),
                    child: ListTile(
                      leading: Icon(Icons.sell_outlined),
                      title: Text(strings.tags),
                      trailing: Text(
                        tagIds.isEmpty ? strings.select : '${tagIds.length}',
                        style: TextStyle(color: brandBlue),
                      ),
                      onTap: () async {
                        final selected = await showProjectTagPicker(
                          context,
                          widget.organization,
                          projectId: widget.link?.projectId ?? widget.projectId,
                          selectedTagIds: tagIds,
                        );
                        if (selected != null && mounted) {
                          setState(() => tagIds = selected);
                        }
                      },
                    ),
                  ),
                  if (_normalizedHttpUri(_url.text) != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 8,
                        top: 6,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _preview == null
                                  ? strings.linkPreviewOptional
                                  : strings.linkPreviewReady,
                              style: TextStyle(
                                color: appMutedText(context),
                                fontSize: 12,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _fetchingPreview
                                ? null
                                : () {
                                    final uri = _normalizedHttpUri(_url.text);
                                    if (uri != null) {
                                      unawaited(_loadPreview(uri));
                                    }
                                  },
                            child: Text(
                              _fetchingPreview
                                  ? strings.loading
                                  : strings.retryPreview,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldSurface extends StatelessWidget {
  const _FieldSurface({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: appSurfaceColor(context),
    borderRadius: BorderRadius.circular(22),
    child: child,
  );
}

Uri? _normalizedHttpUri(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty || trimmed.contains(RegExp(r'\s'))) return null;
  final candidate = trimmed.contains('://') ? trimmed : 'https://$trimmed';
  final uri = Uri.tryParse(candidate);
  if (uri == null ||
      !uri.hasAuthority ||
      uri.host.isEmpty ||
      (uri.scheme != 'http' && uri.scheme != 'https')) {
    return null;
  }
  return uri;
}

List<PopupMenuEntry<String>> _linkActions(BuildContext context) {
  final strings = AppLocalizations.of(context);
  return [
    PopupMenuItem(value: 'open', child: Text(strings.open)),
    PopupMenuItem(value: 'copy', child: Text(strings.copyUrl)),
    PopupMenuItem(value: 'edit', child: Text(strings.edit)),
    PopupMenuItem(value: 'move', child: Text(strings.moveToLocation)),
    PopupMenuItem(value: 'delete', child: Text(strings.delete)),
  ];
}

Future<void> _showLinkActions(
  BuildContext context,
  SavedLink link,
  OrganizationController organization,
) async {
  final strings = AppLocalizations.of(context);
  final action = await showModalBottomSheet<String>(
    context: context,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: appPageColor(context),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in const ['open', 'copy', 'edit', 'move', 'delete'])
            ListTile(
              leading: Icon(switch (item) {
                'open' => Icons.open_in_new,
                'copy' => Icons.content_copy,
                'edit' => Icons.edit_outlined,
                'move' => Icons.drive_file_move_outline,
                _ => Icons.delete_outline,
              }),
              title: Text(switch (item) {
                'open' => strings.open,
                'copy' => strings.copyUrl,
                'edit' => strings.edit,
                'move' => strings.moveToLocation,
                _ => strings.delete,
              }),
              textColor: item == 'delete' ? Colors.red : null,
              onTap: () => Navigator.pop(sheetContext, item),
            ),
        ],
      ),
    ),
  );
  if (action != null && context.mounted) {
    await _handleLinkAction(context, action, link, organization);
  }
}

Future<void> _handleLinkAction(
  BuildContext context,
  String action,
  SavedLink link,
  OrganizationController organization,
) async {
  switch (action) {
    case 'open':
      await _openSavedLink(context, link);
    case 'copy':
      await Clipboard.setData(ClipboardData(text: link.url));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).linkCopied)),
        );
      }
    case 'edit':
      await showLinkEditor(context, organization, link: link);
    case 'move':
      await _moveSavedLink(context, link, organization);
    case 'delete':
      await _deleteSavedLink(context, link, organization);
  }
}

Future<void> _openSavedLink(BuildContext context, SavedLink link) async {
  final strings = AppLocalizations.of(context);
  try {
    final success = await launchUrl(link.uri);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.linkOpenFailed)));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.linkOpenFailed)));
    }
  }
}

Future<void> _moveSavedLink(
  BuildContext context,
  SavedLink link,
  OrganizationController organization,
) async {
  final strings = AppLocalizations.of(context);
  final destination = await showProjectDestinationPicker(context, organization);
  if (destination == null || !context.mounted) return;
  if (destination.projectId == link.projectId) return;
  final projectName = destination.projectId == null
      ? strings.inboxLocation
      : organization.projects
            .where((project) => project.id == destination.projectId)
            .firstOrNull
            ?.name;
  if (projectName == null) return;
  final message = link.folderId == null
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
    tagIds: link.tagIds,
    destinationProjectId: destination.projectId,
  );
  if (nextTagIds == null || !context.mounted) return;
  await organization.updateLink(
    link.copyWith(
      projectId: destination.projectId,
      folderId: null,
      tagIds: nextTagIds,
    ),
  );
  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.itemMoved),
          action: SnackBarAction(
            label: strings.undo,
            onPressed: () => organization.updateLink(link),
          ),
        ),
      );
  }
}

Future<void> _deleteSavedLink(
  BuildContext context,
  SavedLink link,
  OrganizationController organization,
) async {
  final strings = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.delete),
      content: Text(strings.deleteLinkConfirmation(link.displayTitle)),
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
  final relationships = await organization.deleteLink(link);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.linkDeleted),
          action: SnackBarAction(
            label: strings.undo,
            onPressed: () =>
                organization.restoreLink(link, relationships: relationships),
          ),
        ),
      );
  }
}
