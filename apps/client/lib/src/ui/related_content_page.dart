import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../data/attachment_storage_contract.dart';
import '../domain/organization.dart';
import 'design.dart';
import 'event_editor.dart';
import 'files_page.dart' show AttachmentThumbnail, showFileCaptureSheet;
import 'links_page.dart' show showLinkEditor;
import 'notes_page.dart' show showNoteEditor;

const _relatedContentTypes = [
  ContentReferenceType.note,
  ContentReferenceType.event,
  ContentReferenceType.file,
  ContentReferenceType.link,
];

ContentKind _contentKind(ContentReferenceType type) => switch (type) {
  ContentReferenceType.task => ContentKind.task,
  ContentReferenceType.note => ContentKind.note,
  ContentReferenceType.file => ContentKind.file,
  ContentReferenceType.link => ContentKind.link,
  ContentReferenceType.event => ContentKind.event,
};

Future<List<ContentReference>?> showRelatedItemsPicker(
  BuildContext context,
  OrganizationController organization, {
  required ContentReference source,
  ContentReferenceType? initialType,
}) => showModalBottomSheet<List<ContentReference>>(
  context: context,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  builder: (_) => _RelatedItemsPicker(
    organization: organization,
    source: source,
    initialType: initialType,
  ),
);

class RelatedContentSection extends StatefulWidget {
  const RelatedContentSection({
    super.key,
    required this.organization,
    required this.source,
    required this.projectId,
    required this.onOpen,
  });

  final OrganizationController organization;
  final ContentReference source;
  final String? projectId;
  final ValueChanged<ContentReference> onOpen;

  @override
  State<RelatedContentSection> createState() => _RelatedContentSectionState();
}

class _RelatedContentSectionState extends State<RelatedContentSection> {
  ContentReferenceType? selectedType;
  bool _creating = false;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final references = widget.organization.relationships
          .where((relationship) => relationship.connects(widget.source))
          .map((relationship) => relationship.other(widget.source)!)
          .toList();
      final items = references
          .map(
            (reference) =>
                _resolveItem(widget.organization, reference, strings),
          )
          .whereType<_RelatedItem>()
          .where(
            (item) =>
                selectedType == null || item.reference.type == selectedType,
          )
          .toList();
      final type = selectedType;
      final emptyKind = type == null ? null : _contentKind(type);
      return Container(
        width: double.infinity,
        margin: const EdgeInsetsDirectional.only(top: 14),
        padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 10, 10),
        decoration: BoxDecoration(
          color: const Color(0xFFE7F2FF),
          border: Border.all(color: const Color(0x223B82F6)),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.link, color: Color(0xFF2878C8)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.relatedContent,
                    style: TextStyle(
                      color: Color(0xFF194C7C),
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _CountPill(count: references.length),
                IconButton(
                  onPressed: _creating ? null : _linkExisting,
                  tooltip: strings.linkExisting,
                  icon: Icon(Icons.link, color: Color(0xFF194C7C)),
                ),
              ],
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _RelatedTab(
                    label: strings.all,
                    selected: selectedType == null,
                    count: references.length,
                    onTap: () => setState(() => selectedType = null),
                  ),
                  for (final type in _relatedContentTypes)
                    _RelatedTab(
                      label: _typeLabel(strings, type),
                      selected: selectedType == type,
                      count: references
                          .where((reference) => reference.type == type)
                          .length,
                      onTap: () => setState(() => selectedType = type),
                    ),
                ],
              ),
            ),
            if (items.isEmpty && emptyKind != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: ContentEmptyState.message(
                  kind: emptyKind,
                  message: strings.noRelatedItems,
                ),
              )
            else if (items.isEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(4, 12, 4, 8),
                child: Text(
                  strings.noRelatedItems,
                  style: TextStyle(color: appMutedText(context)),
                ),
              )
            else ...[
              const SizedBox(height: 6),
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ContentGroup(
                    kind: _contentKind(item.reference.type),
                    child: _RelatedItemCard(
                      item: item,
                      storage: widget.organization.attachmentStorage,
                      onTap: () => widget.onOpen(item.reference),
                      onRemove: () => _remove(item.reference),
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: _creating ? null : _linkExisting,
                  icon: const Icon(Icons.link, size: 18),
                  label: Text(strings.linkExisting),
                ),
                if (type != null)
                  _createButton(strings, () => _createAndLink(type))
                else
                  MenuAnchor(
                    menuChildren: [
                      for (final itemType in _relatedContentTypes)
                        MenuItemButton(
                          leadingIcon: Icon(_contentKind(itemType).icon),
                          onPressed: () => _createAndLink(itemType),
                          child: Text(_createTypeLabel(strings, itemType)),
                        ),
                    ],
                    builder: (_, controller, _) => _createButton(
                      strings,
                      () => controller.isOpen
                          ? controller.close()
                          : controller.open(),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );

  Widget _createButton(AppLocalizations strings, VoidCallback onPressed) =>
      OutlinedButton.icon(
        onPressed: _creating ? null : onPressed,
        icon: const Icon(Icons.add, size: 18),
        label: Text(strings.createAndLink),
      );

  String _createTypeLabel(
    AppLocalizations strings,
    ContentReferenceType type,
  ) => switch (type) {
    ContentReferenceType.task => strings.addMenuTask,
    ContentReferenceType.note => strings.addMenuNote,
    ContentReferenceType.event => strings.addMenuEvent,
    ContentReferenceType.file => strings.addMenuFile,
    ContentReferenceType.link => strings.addMenuLink,
  };

  Future<void> _createAndLink(ContentReferenceType type) async {
    if (_creating || !mounted) return;
    setState(() => _creating = true);
    final organization = widget.organization;
    final projectId = widget.projectId;
    final source = widget.source;
    try {
      switch (type) {
        case ContentReferenceType.note:
          await showNoteEditor(
            context,
            organization,
            projectId: projectId,
            linkTo: source,
          );
        case ContentReferenceType.event:
          await showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            constraints: const BoxConstraints(maxWidth: 430),
            backgroundColor: appPageColor(context),
            builder: (_) => EventEditorSheet(
              organization: organization,
              initialProjectId: projectId,
              fixedPlacement: true,
              linkTo: source,
            ),
          );
        case ContentReferenceType.file:
          await showFileCaptureSheet(
            context,
            organization,
            projectId: projectId,
            linkTo: source,
          );
        case ContentReferenceType.link:
          await showLinkEditor(
            context,
            organization,
            projectId: projectId,
            linkTo: source,
          );
        case ContentReferenceType.task:
          throw ArgumentError.value(type, 'type', 'Unsupported content type');
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showReplacingSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _linkExisting() async {
    final references = await showRelatedItemsPicker(
      context,
      widget.organization,
      source: widget.source,
      initialType: selectedType,
    );
    if (references == null || !mounted) return;
    try {
      await widget.organization.addRelationships(widget.source, references);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showReplacingSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
        );
      }
    }
  }

  Future<void> _remove(ContentReference reference) async {
    final relationship = widget.organization.relationships
        .where(
          (item) =>
              item.connects(widget.source) &&
              item.other(widget.source) == reference,
        )
        .firstOrNull;
    if (relationship != null) {
      await widget.organization.removeRelationship(relationship);
    }
  }
}

class _RelatedItemsPicker extends StatefulWidget {
  const _RelatedItemsPicker({
    required this.organization,
    required this.source,
    this.initialType,
  });

  final OrganizationController organization;
  final ContentReference source;
  final ContentReferenceType? initialType;

  @override
  State<_RelatedItemsPicker> createState() => _RelatedItemsPickerState();
}

class _RelatedItemsPickerState extends State<_RelatedItemsPicker> {
  final searchController = TextEditingController();
  final Set<ContentReference> selected = {};
  late ContentReferenceType? selectedType = widget.initialType;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final existing = widget.organization.relationships
          .where((relationship) => relationship.connects(widget.source))
          .map((relationship) => relationship.other(widget.source)!)
          .toSet();
      final query = searchController.text.trim().toLowerCase();
      final items = _allRelatedItems(widget.organization, strings)
          .where((item) => item.reference != widget.source)
          .where((item) => !existing.contains(item.reference))
          .where(
            (item) =>
                selectedType == null || item.reference.type == selectedType,
          )
          .where(
            (item) =>
                query.isEmpty ||
                item.title.toLowerCase().contains(query) ||
                item.subtitle.toLowerCase().contains(query),
          )
          .toList();
      final type = selectedType;
      final emptyKind = type == null ? null : _contentKind(type);
      return SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .82,
          child: Column(
            children: [
              const _SheetHandle(),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close),
                    ),
                    Expanded(
                      child: Text(
                        strings.linkItems,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    IconButton.filled(
                      onPressed: () =>
                          Navigator.pop(context, selected.toList()),
                      style: IconButton.styleFrom(backgroundColor: brandBlue),
                      icon: Icon(Icons.check, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: strings.searchRelatedItems,
                    prefixIcon: Icon(Icons.search),
                    border: InputBorder.none,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _TypeChip(
                      label: strings.all,
                      selected: selectedType == null,
                      onTap: () => setState(() => selectedType = null),
                    ),
                    for (final type in _relatedContentTypes)
                      _TypeChip(
                        label: _typeLabel(strings, type),
                        selected: selectedType == type,
                        onTap: () => setState(() => selectedType = type),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? emptyKind != null
                          ? ListView(
                              padding: const EdgeInsets.all(12),
                              children: [
                                ContentEmptyState.message(
                                  kind: emptyKind,
                                  message: strings.noRelatedItems,
                                ),
                              ],
                            )
                          : Center(
                              child: Text(
                                strings.noRelatedItems,
                                style: TextStyle(color: appMutedText(context)),
                              ),
                            )
                    : ListView.builder(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          8,
                          12,
                          20,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final isSelected = selected.contains(item.reference);
                          return Card(
                            color: appSurfaceColor(context),
                            child: ListTile(
                              leading: Icon(
                                _typeIcon(item.reference.type),
                                color: brandBlue,
                              ),
                              title: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                item.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Checkbox(
                                value: isSelected,
                                onChanged: (_) => _toggle(item.reference),
                              ),
                              onTap: () => _toggle(item.reference),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      );
    },
  );

  void _toggle(ContentReference reference) {
    setState(() {
      if (!selected.add(reference)) selected.remove(reference);
    });
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 7),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}

class _RelatedTab extends StatelessWidget {
  const _RelatedTab({
    required this.label,
    required this.selected,
    required this.count,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 6),
      margin: const EdgeInsetsDirectional.only(end: 5),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: selected ? const Color(0xFF2878C8) : Colors.transparent,
            width: 2,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: selected ? const Color(0xFF2878C8) : appMutedText(context),
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          if (count > 0) ...[
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 5,
                vertical: 1,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0x223B82F6)
                    : const Color(0xFFE4E4E7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  color: selected
                      ? const Color(0xFF2878C8)
                      : appMutedText(context),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _RelatedItemCard extends StatelessWidget {
  const _RelatedItemCard({
    required this.item,
    required this.storage,
    required this.onTap,
    required this.onRemove,
  });

  final _RelatedItem item;
  final AttachmentStorage? storage;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 6),
      child: Material(
        color: appSurfaceColor(context),
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          dense: true,
          leading: _relatedPreview(),
          title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            item.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            tooltip: strings.removeRelationship,
            onPressed: onRemove,
            icon: Icon(Icons.link_off_outlined),
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _relatedPreview() {
    final file = item.file;
    if (file != null && storage != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 58,
          height: 58,
          child: AttachmentThumbnail(attachment: file, storage: storage!),
        ),
      );
    }
    final previewImageUrl = item.link?.previewImageUrl;
    if (previewImageUrl != null && previewImageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 58,
          height: 58,
          child: Image.network(
            previewImageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _iconPreview(),
          ),
        ),
      );
    }
    return _iconPreview();
  }

  Widget _iconPreview() => Container(
    width: 58,
    height: 58,
    decoration: BoxDecoration(
      color: const Color(0xFFE7F2FF),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(_typeIcon(item.reference.type), color: brandBlue),
  );
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0x223B82F6),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text('$count'),
  );
}

class _RelatedItem {
  const _RelatedItem({
    required this.reference,
    required this.title,
    required this.subtitle,
    this.file,
    this.link,
  });

  final ContentReference reference;
  final String title;
  final String subtitle;
  final StoredAttachment? file;
  final SavedLink? link;
}

List<_RelatedItem> _allRelatedItems(
  OrganizationController organization,
  AppLocalizations strings,
) => [
  for (final note in organization.notes)
    _RelatedItem(
      reference: ContentReference(type: ContentReferenceType.note, id: note.id),
      title: note.title.isEmpty ? strings.photoNote : note.title,
      subtitle: _location(organization, note.projectId, strings),
    ),
  for (final file in organization.attachments)
    _RelatedItem(
      reference: ContentReference(type: ContentReferenceType.file, id: file.id),
      title: file.fileName,
      subtitle: _location(organization, file.projectId, strings),
      file: file,
    ),
  for (final link in organization.links)
    _RelatedItem(
      reference: ContentReference(type: ContentReferenceType.link, id: link.id),
      title: link.displayTitle,
      subtitle:
          '${link.host} · ${_location(organization, link.projectId, strings)}',
      link: link,
    ),
  for (final event in organization.events)
    _RelatedItem(
      reference: ContentReference(
        type: ContentReferenceType.event,
        id: event.id,
      ),
      title: event.title,
      subtitle: _location(organization, event.projectId, strings),
    ),
];

_RelatedItem? _resolveItem(
  OrganizationController organization,
  ContentReference reference,
  AppLocalizations strings,
) => _allRelatedItems(
  organization,
  strings,
).where((item) => item.reference == reference).firstOrNull;

String _location(
  OrganizationController organization,
  String? projectId,
  AppLocalizations strings,
) => projectId == null
    ? strings.inboxLocation
    : organization.projects
              .where((project) => project.id == projectId)
              .firstOrNull
              ?.name ??
          strings.project;

String _typeLabel(AppLocalizations strings, ContentReferenceType type) =>
    switch (type) {
      ContentReferenceType.task => strings.tasks,
      ContentReferenceType.note => strings.notes,
      ContentReferenceType.file => strings.files,
      ContentReferenceType.link => strings.links,
      ContentReferenceType.event => strings.events,
    };

IconData _typeIcon(ContentReferenceType type) => switch (type) {
  ContentReferenceType.task => Icons.check_box_outlined,
  ContentReferenceType.note => Icons.sticky_note_2_outlined,
  ContentReferenceType.file => Icons.attach_file,
  ContentReferenceType.link => Icons.link,
  ContentReferenceType.event => Icons.calendar_today_outlined,
};

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 4),
    child: Container(
      width: 40,
      height: 5,
      decoration: BoxDecoration(
        color: const Color(0xFFD4D4D9),
        borderRadius: BorderRadius.circular(99),
      ),
    ),
  );
}
