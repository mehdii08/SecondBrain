import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/attachment_storage_contract.dart';
import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'design.dart';
import 'folders_page.dart';
import 'tags_page.dart';

Future<void> showNoteEditor(
  BuildContext context,
  OrganizationController organization, {
  Note? note,
  NoteDraft? draft,
  String? projectId,
}) async {
  final activeDraft =
      draft ??
      await organization.openNoteDraft(note: note, projectId: projectId);
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    enableDrag: false,
    isDismissible: false,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: appPageColor(context),
    builder: (_) => NoteEditorSheet(
      organization: organization,
      note: note,
      draft: activeDraft,
    ),
  );
}

class NotesListView extends StatelessWidget {
  const NotesListView({
    super.key,
    required this.notes,
    required this.drafts,
    required this.heading,
    required this.emptyMessage,
    required this.onCreate,
    required this.onOpenNote,
    required this.onOpenDraft,
    this.folders = const [],
    this.tags = const [],
    this.onLongPressNote,
  });

  final List<Note> notes;
  final List<NoteDraft> drafts;
  final String heading;
  final String emptyMessage;
  final VoidCallback onCreate;
  final ValueChanged<Note> onOpenNote;
  final ValueChanged<NoteDraft> onOpenDraft;
  final List<ProjectFolder> folders;
  final List<ProjectTag> tags;
  final ValueChanged<Note>? onLongPressNote;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final savedIds = notes.map((note) => note.id).toSet();
    final entries = <_NoteEntry>[
      for (final note in notes)
        _NoteEntry(
          note: note,
          folderName: folders
              .where((folder) => folder.id == note.folderId)
              .firstOrNull
              ?.name,
          tagNames: _selectedTagNames(tags, note.tagIds),
        ),
      for (final draft in drafts)
        if (!savedIds.contains(draft.id))
          _NoteEntry(
            draft: draft,
            folderName: folders
                .where((folder) => folder.id == draft.folderId)
                .firstOrNull
                ?.name,
            tagNames: _selectedTagNames(tags, draft.tagIds),
          ),
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 22, 12, 24),
      children: [
        Row(
          children: [
            Text(
              heading,
              style: TextStyle(fontSize: 21, color: Color(0xFF55545B)),
            ),
            const Spacer(),
            Text(
              '${entries.length}',
              style: TextStyle(color: appMutedText(context)),
            ),
            IconButton(
              onPressed: onCreate,
              tooltip: strings.newNote,
              icon: Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (entries.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsetsDirectional.fromSTEB(20, 28, 20, 24),
            decoration: BoxDecoration(
              color: appSurfaceColor(context),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const DashedIcon(icon: Icons.sticky_note_2_outlined),
                const SizedBox(height: 16),
                Text(
                  emptyMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onCreate,
                  icon: Icon(Icons.add),
                  label: Text(strings.newNote),
                  style: FilledButton.styleFrom(
                    backgroundColor: brandBlue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: appSurfaceColor(context),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                for (var index = 0; index < entries.length; index++) ...[
                  _NoteRow(
                    entry: entries[index],
                    onTap: () {
                      final entry = entries[index];
                      if (entry.note != null) {
                        onOpenNote(entry.note!);
                      } else {
                        onOpenDraft(entry.draft!);
                      }
                    },
                    onLongPress:
                        entries[index].note == null || onLongPressNote == null
                        ? null
                        : () => onLongPressNote!(entries[index].note!),
                  ),
                  if (index != entries.length - 1)
                    const Padding(
                      padding: EdgeInsetsDirectional.only(start: 14, end: 14),
                      child: Divider(height: 1),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _NoteEntry {
  const _NoteEntry({
    this.note,
    this.draft,
    this.folderName,
    this.tagNames = const [],
  });

  final Note? note;
  final NoteDraft? draft;
  final String? folderName;
  final List<String> tagNames;

  DateTime get updatedAt => note?.updatedAt ?? draft!.updatedAt;
  String get content => note?.content ?? draft!.content;
  bool get hasAttachments =>
      (note?.attachmentIds ?? draft!.attachmentIds).isNotEmpty;
  bool get isDraft => note == null;
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.entry, required this.onTap, this.onLongPress});

  final _NoteEntry entry;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final visibleContent = _cleanPlainText(entry.content);
    final contentLines = visibleContent
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final title = entry.isDraft
        ? (contentLines.isEmpty
              ? (entry.hasAttachments ? strings.photoNote : strings.newNote)
              : contentLines.first)
        : (entry.note!.title.isEmpty ? strings.photoNote : entry.note!.title);
    final preview = contentLines.length > 1
        ? contentLines.skip(1).take(2).join(' ')
        : contentLines.firstOrNull ?? '';
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 11, 14, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15),
                  ),
                ),
                if (entry.isDraft)
                  Text(
                    strings.noteDraft,
                    style: TextStyle(
                      color: appMutedText(context),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
            if (preview.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: appMutedText(context), fontSize: 14),
              ),
            ],
            if (entry.folderName case final folderName?)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 5),
                child: Row(
                  children: [
                    Icon(
                      Icons.folder_outlined,
                      size: 14,
                      color: appMutedText(context),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      folderName,
                      style: TextStyle(
                        color: appMutedText(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            if (entry.tagNames.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 5),
                child: Text(
                  entry.tagNames.join('  ·  '),
                  style: TextStyle(color: appMutedText(context), fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class NoteEditorSheet extends StatefulWidget {
  const NoteEditorSheet({
    super.key,
    required this.organization,
    required this.draft,
    this.note,
  });

  final OrganizationController organization;
  final NoteDraft draft;
  final Note? note;

  @override
  State<NoteEditorSheet> createState() => _NoteEditorSheetState();
}

class _NoteEditorSheetState extends State<NoteEditorSheet> {
  late final quill.QuillController documentController;
  late final String savedBaseline;
  late final _LocalAttachmentEmbedBuilder attachmentEmbedBuilder;
  late NoteDraft currentDraft;
  Timer? saveTimer;
  Future<void> pendingWrites = Future<void>.value();
  bool saving = false;
  bool closing = false;
  bool allowPop = false;
  bool choosingFolder = false;
  List<String> tagIds = const [];

  @override
  void initState() {
    super.initState();
    currentDraft = widget.draft;
    tagIds = List.of(currentDraft.tagIds);
    documentController = quill.QuillController(
      document: _documentFor(
        richContent: currentDraft.richContent,
        plainContent: currentDraft.content,
      ),
      selection: const TextSelection.collapsed(offset: 0),
    );
    savedBaseline = _encodeDocument(
      widget.note == null
          ? quill.Document()
          : _documentFor(
              richContent: widget.note!.richContent,
              plainContent: widget.note!.content,
            ),
    );
    attachmentEmbedBuilder = _LocalAttachmentEmbedBuilder(
      widget.organization.attachmentStorage,
    );
    documentController.addListener(_scheduleDraftWrite);
  }

  @override
  void dispose() {
    saveTimer?.cancel();
    documentController.removeListener(_scheduleDraftWrite);
    if (_encodeDocument(documentController.document) !=
            currentDraft.richContent ||
        _plainText(documentController.document) != currentDraft.content) {
      unawaited(_enqueueDraftWrite());
    }
    documentController.dispose();
    super.dispose();
  }

  String _encodeDocument(quill.Document document) =>
      jsonEncode(document.toDelta().toJson());

  quill.Document _documentFor({
    String? richContent,
    required String plainContent,
  }) {
    if (richContent != null) {
      try {
        return quill.Document.fromJson(
          jsonDecode(richContent) as List<dynamic>,
        );
      } on Object {
        // A bad rich-content row stays editable from its plain-text projection.
      }
    }
    final text = plainContent.endsWith('\n') ? plainContent : '$plainContent\n';
    return quill.Document.fromJson([
      {'insert': text},
    ]);
  }

  String _plainText(quill.Document document) => document
      .toPlainText()
      .replaceAll('\uFFFC', '')
      .replaceFirst(RegExp(r'\n$'), '');

  List<String> _attachmentIds(quill.Document document) {
    final ids = <String>{};
    for (final operation in document.toDelta().toJson()) {
      final insert = operation['insert'];
      if (insert is Map && insert['secondBrainFile'] is String) {
        ids.add(insert['secondBrainFile'] as String);
      }
    }
    return ids.toList();
  }

  void _scheduleDraftWrite() {
    saveTimer?.cancel();
    saveTimer = Timer(const Duration(milliseconds: 350), () {
      unawaited(_enqueueDraftWrite());
    });
  }

  Future<void> _enqueueDraftWrite() {
    final content = _plainText(documentController.document);
    final richContent = _encodeDocument(documentController.document);
    final attachmentIds = _attachmentIds(documentController.document);
    pendingWrites = pendingWrites.then((_) async {
      if (content == currentDraft.content &&
          richContent == currentDraft.richContent &&
          _sameIds(attachmentIds, currentDraft.attachmentIds) &&
          _sameIds(tagIds, currentDraft.tagIds)) {
        return;
      }
      final next = currentDraft.copyWith(
        content: content,
        richContent: richContent,
        attachmentIds: attachmentIds,
        tagIds: tagIds,
        updatedAt: DateTime.now().toUtc(),
      );
      await widget.organization.saveNoteDraft(next);
      currentDraft = next;
    });
    return pendingWrites;
  }

  bool _sameIds(List<String> first, List<String> second) {
    if (first.length != second.length) return false;
    final right = second.toSet();
    return first.every(right.contains);
  }

  Future<void> _save() async {
    if (saving) return;
    final strings = AppLocalizations.of(context);
    final content = _plainText(documentController.document);
    final attachmentIds = _attachmentIds(documentController.document);
    if (content.trim().isEmpty && attachmentIds.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.noteTitleRequired)));
      return;
    }
    setState(() => saving = true);
    saveTimer?.cancel();
    try {
      await _enqueueDraftWrite();
      await widget.organization.saveNote(
        currentDraft.copyWith(
          content: content,
          richContent: _encodeDocument(documentController.document),
          attachmentIds: attachmentIds,
          tagIds: tagIds,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      await _popSheet();
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.saveFailed)));
      }
    }
  }

  Future<void> _close() async {
    if (closing || saving) return;
    closing = true;
    final changed =
        _encodeDocument(documentController.document) != savedBaseline ||
        currentDraft.folderId !=
            (widget.note?.folderId ?? widget.draft.folderId) ||
        !_sameIds(tagIds, widget.note?.tagIds ?? widget.draft.tagIds);
    if (!changed) {
      saveTimer?.cancel();
      await pendingWrites;
      await widget.organization.discardNoteDraft(currentDraft);
      await _popSheet();
      return;
    }
    final strings = AppLocalizations.of(context);
    final action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.discardNoteTitle),
        content: Text(strings.discardNoteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'keep'),
            child: Text(strings.keepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'discard'),
            child: Text(strings.discardChanges),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'save'),
            child: Text(strings.save),
          ),
        ],
      ),
    );
    closing = false;
    if (!mounted || action == null || action == 'keep') return;
    if (action == 'save') {
      await _save();
    } else {
      saveTimer?.cancel();
      await pendingWrites;
      await widget.organization.discardNoteDraft(currentDraft);
      await _popSheet();
    }
  }

  Future<void> _popSheet() async {
    if (!mounted) return;
    setState(() => allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.pop(context);
  }

  Future<void> _pickImage(ImageSource source) async {
    final strings = AppLocalizations.of(context);
    try {
      final picked = await ImagePicker().pickImage(source: source);
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      if (bytes.isEmpty) throw StateError('The selected image is empty.');
      final attachment = await widget.organization.addImageAttachment(
        fileName: picked.name,
        mimeType: picked.mimeType ?? 'image/jpeg',
        bytes: bytes,
        projectId: currentDraft.projectId,
        folderId: currentDraft.folderId,
        tagIds: currentDraft.tagIds,
      );
      if (!mounted) return;
      final selection = documentController.selection;
      documentController.replaceText(
        selection.start,
        selection.end - selection.start,
        quill.BlockEmbed('secondBrainFile', attachment.id),
        TextSelection.collapsed(offset: selection.start + 1),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.attachmentFailed)));
      }
    }
  }

  Future<void> _chooseFolder() async {
    final projectId = currentDraft.projectId;
    if (projectId == null || choosingFolder) return;
    choosingFolder = true;
    final choice = await showProjectFolderPicker(
      context,
      widget.organization,
      projectId: projectId,
      selectedFolderId: currentDraft.folderId,
    );
    choosingFolder = false;
    if (choice == null || !mounted) return;
    final next = currentDraft.copyWith(
      folderId: choice.folderId,
      updatedAt: DateTime.now().toUtc(),
    );
    try {
      await widget.organization.saveNoteDraft(next);
      if (mounted) setState(() => currentDraft = next);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
        );
      }
    }
  }

  Future<void> _chooseTags() async {
    final selected = await showProjectTagPicker(
      context,
      widget.organization,
      projectId: currentDraft.projectId,
      selectedTagIds: tagIds,
    );
    if (selected == null || !mounted) return;
    final next = currentDraft.copyWith(
      tagIds: selected,
      updatedAt: DateTime.now().toUtc(),
    );
    try {
      await widget.organization.saveNoteDraft(next);
      if (mounted) {
        setState(() {
          tagIds = selected;
          currentDraft = next;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
        );
      }
    }
  }

  Future<void> _showFormattingTools() async {
    final strings = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appSurfaceColor(context),
      builder: (context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 6),
              child: Text(strings.formatText),
            ),
            quill.QuillSimpleToolbar(
              controller: documentController,
              config: const quill.QuillSimpleToolbarConfig(
                showFontFamily: false,
                showFontSize: false,
                showColorButton: false,
                showBackgroundColorButton: false,
                showClearFormat: false,
                showIndent: false,
                showSearchButton: false,
                showSubscript: false,
                showSuperscript: false,
                showDirection: false,
                multiRowsDisplay: true,
                showDividers: false,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final height = MediaQuery.sizeOf(context).height;
    return PopScope<Object?>(
      canPop: allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: SizedBox(
        height: height,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 5, 12, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _close,
                      icon: Icon(Icons.close),
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                    ),
                    Expanded(
                      child: Text(
                        widget.note == null
                            ? strings.newNote
                            : strings.editNote,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    IconButton.filled(
                      onPressed: saving ? null : _save,
                      icon: Icon(Icons.check),
                      tooltip: strings.save,
                      style: IconButton.styleFrom(
                        backgroundColor: brandBlue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 8),
                  child: quill.QuillEditor.basic(
                    controller: documentController,
                    config: quill.QuillEditorConfig(
                      placeholder: strings.notePlaceholder,
                      padding: EdgeInsets.zero,
                      scrollable: true,
                      textCapitalization: TextCapitalization.sentences,
                      embedBuilders: [attachmentEmbedBuilder],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 14, 14),
                child: Material(
                  color: appSurfaceColor(context),
                  borderRadius: BorderRadius.circular(32),
                  elevation: 3,
                  shadowColor: Colors.black.withValues(alpha: 0.08),
                  child: SizedBox(
                    height: 58,
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: strings.photoLibrary,
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: Icon(Icons.image_outlined),
                        ),
                        IconButton(
                          tooltip: strings.takePhoto,
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: Icon(Icons.photo_camera_outlined),
                        ),
                        IconButton(
                          tooltip: strings.formatText,
                          onPressed: _showFormattingTools,
                          icon: Icon(Icons.text_fields, size: 27),
                        ),
                        if (currentDraft.projectId != null)
                          IconButton(
                            tooltip: strings.folder,
                            onPressed: _chooseFolder,
                            icon: Icon(Icons.folder_outlined),
                          ),
                        IconButton(
                          tooltip: strings.tags,
                          onPressed: _chooseTags,
                          icon: Icon(Icons.sell_outlined),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _cleanPlainText(String content) => content.replaceAll('\uFFFC', '');

List<String> _selectedTagNames(List<ProjectTag> tags, List<String> tagIds) => [
  for (final tag in tags)
    if (tagIds.contains(tag.id)) tag.name,
];

class _LocalAttachmentEmbedBuilder extends quill.EmbedBuilder {
  _LocalAttachmentEmbedBuilder(this.storage);

  final AttachmentStorage? storage;
  final Map<String, Future<Uint8List?>> _imageLoads = {};

  @override
  String get key => 'secondBrainFile';

  @override
  Widget build(BuildContext context, quill.EmbedContext embedContext) {
    final id = (embedContext.node.value as dynamic).data as String;
    final activeStorage = storage;
    if (activeStorage == null) {
      return Icon(Icons.broken_image_outlined);
    }
    final image = _imageLoads.putIfAbsent(id, () => activeStorage.get(id));
    return FutureBuilder<Uint8List?>(
      future: image,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 150,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (bytes == null || bytes.isEmpty) {
          return const SizedBox(
            height: 100,
            child: Center(child: Icon(Icons.broken_image_outlined)),
          );
        }
        return LayoutBuilder(
          builder: (context, constraints) => ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 360,
              maxHeight: 320,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(bytes, fit: BoxFit.contain),
            ),
          ),
        );
      },
    );
  }
}
