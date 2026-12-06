import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'design.dart';
import 'content_add_menu.dart';
import 'files_page.dart'
    show AttachmentThumbnail, openAttachmentPreview, showFileCaptureSheet;
import 'links_page.dart' show showLinkEditor;
import 'notes_page.dart' show showNoteEditor;

const _inboxFilter = '__inbox__';
const _noAreaFilter = '__no_area__';

enum _LibraryKind {
  notes(ContentKind.note),
  files(ContentKind.file),
  links(ContentKind.link);

  const _LibraryKind(this.contentKind);

  final ContentKind contentKind;
}

enum _LibrarySort { recent, name, size }

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.organization});

  final OrganizationController organization;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final searchController = TextEditingController();
  _LibraryKind selectedKind = _LibraryKind.notes;
  _LibrarySort sort = _LibrarySort.recent;
  bool searching = false;
  String? projectFilter;
  String? areaFilter;
  bool includeArchived = false;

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
      final entries = _entries(strings);
      final counts = {
        for (final kind in _LibraryKind.values)
          kind: _entries(strings, kind: kind).length,
      };
      return Scaffold(
        backgroundColor: appPageColor(context),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back),
                      tooltip: strings.back,
                    ),
                    Expanded(
                      child: Text(
                        strings.library,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() {
                        searching = !searching;
                        if (!searching) searchController.clear();
                      }),
                      icon: Icon(searching ? Icons.close : Icons.search),
                      tooltip: strings.search,
                    ),
                    IconButton(
                      onPressed: _openFilters,
                      icon: Icon(Icons.filter_list),
                      tooltip: strings.libraryFilters,
                    ),
                    ContentAddMenu(organization: widget.organization),
                  ],
                ),
              ),
              if (searching)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 8),
                  child: TextField(
                    controller: searchController,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: strings.searchLibrary,
                      prefixIcon: Icon(Icons.search),
                      suffixIcon: searchController.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                searchController.clear();
                                setState(() {});
                              },
                              icon: Icon(Icons.cancel_outlined),
                            ),
                      filled: true,
                      fillColor: appSurfaceColor(context),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              _buildFilterChips(strings),
              _buildTabs(strings, counts),
              Expanded(
                child: entries.isEmpty
                    ? _LibraryEmptyState(
                        message: _emptyMessage(strings),
                        onCreate: () => _createItem(selectedKind),
                        createLabel: _createLabel(strings),
                        kind: selectedKind.contentKind,
                      )
                    : CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              12,
                              12,
                              12,
                              24,
                            ),
                            sliver: DecoratedSliver(
                              decoration: selectedKind.contentKind
                                  .groupDecoration(context),
                              sliver: SliverPadding(
                                padding: const EdgeInsets.all(7),
                                sliver: SliverMainAxisGroup(
                                  slivers: [
                                    SliverToBoxAdapter(
                                      child: ContentGroupHeading(
                                        kind: selectedKind.contentKind,
                                        title: switch (selectedKind) {
                                          _LibraryKind.notes => strings.notes,
                                          _LibraryKind.files => strings.files,
                                          _LibraryKind.links => strings.links,
                                        },
                                        count: entries.length,
                                        addLabel: _createLabel(strings),
                                        onAdd: () => _createItem(selectedKind),
                                      ),
                                    ),
                                    SliverList.builder(
                                      itemCount: entries.length,
                                      itemBuilder: (context, index) {
                                        final entry = entries[index];
                                        return _LibraryResultCard(
                                          entry: entry,
                                          organization: widget.organization,
                                          onOpen: () => _openEntry(entry),
                                          onEditLink:
                                              entry.kind == _LibraryKind.links
                                              ? () => showLinkEditor(
                                                  context,
                                                  widget.organization,
                                                  link: entry.link,
                                                )
                                              : null,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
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

  List<_LibraryEntry> _entries(AppLocalizations strings, {_LibraryKind? kind}) {
    final activeKind = kind ?? selectedKind;
    final entries = <_LibraryEntry>[];
    final query = searchController.text.trim().toLowerCase();
    bool matches(String? itemProjectId, List<String> tagIds, String content) {
      final project = itemProjectId == null
          ? null
          : widget.organization.projects
                .where((item) => item.id == itemProjectId)
                .firstOrNull;
      if (itemProjectId != null && project == null) return false;
      if (!includeArchived && project?.isArchived == true) return false;
      if (projectFilter == _inboxFilter && itemProjectId != null) return false;
      if (projectFilter != null &&
          projectFilter != _inboxFilter &&
          itemProjectId != projectFilter) {
        return false;
      }
      if (areaFilter == _noAreaFilter &&
          (itemProjectId == null || project?.areaId != null)) {
        return false;
      }
      if (areaFilter != null &&
          areaFilter != _noAreaFilter &&
          project?.areaId != areaFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      final area = widget.organization.areas
          .where((item) => item.id == project?.areaId)
          .firstOrNull;
      final tags = widget.organization.tags
          .where((tag) => tagIds.contains(tag.id))
          .map((tag) => tag.name)
          .join(' ');
      final searchable =
          '$content $tags ${project?.name ?? ''} ${area?.name ?? ''}'
              .toLowerCase();
      return searchable.contains(query);
    }

    if (activeKind == _LibraryKind.notes) {
      for (final note in widget.organization.notes) {
        if (!matches(
          note.projectId,
          note.tagIds,
          '${note.title} ${note.content}',
        )) {
          continue;
        }
        entries.add(
          _LibraryEntry(
            kind: _LibraryKind.notes,
            record: note,
            title: note.title.isEmpty ? strings.photoNote : note.title,
            preview: note.preview,
            projectId: note.projectId,
            tagIds: note.tagIds,
            updatedAt: note.updatedAt,
          ),
        );
      }
    } else if (activeKind == _LibraryKind.files) {
      for (final file in widget.organization.attachments) {
        if (!matches(
          file.projectId,
          file.tagIds,
          '${file.fileName} ${file.mimeType}',
        )) {
          continue;
        }
        entries.add(
          _LibraryEntry(
            kind: _LibraryKind.files,
            record: file,
            title: file.fileName,
            preview: '${file.mimeType} · ${_formatBytes(file.sizeBytes)}',
            projectId: file.projectId,
            tagIds: file.tagIds,
            updatedAt: file.updatedAt,
          ),
        );
      }
    } else {
      for (final link in widget.organization.links) {
        if (!matches(
          link.projectId,
          link.tagIds,
          '${link.displayTitle} ${link.url} ${link.description ?? ''} ${link.previewDescription ?? ''}',
        )) {
          continue;
        }
        entries.add(
          _LibraryEntry(
            kind: _LibraryKind.links,
            record: link,
            title: link.displayTitle,
            preview: link.displayDescription ?? link.host,
            projectId: link.projectId,
            tagIds: link.tagIds,
            updatedAt: link.updatedAt,
          ),
        );
      }
    }

    entries.sort((a, b) {
      if (sort == _LibrarySort.name) {
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
      if (sort == _LibrarySort.size &&
          a.kind == _LibraryKind.files &&
          b.kind == _LibraryKind.files) {
        return b.file.sizeBytes.compareTo(a.file.sizeBytes);
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return entries;
  }

  Widget _buildFilterChips(AppLocalizations strings) => SizedBox(
    height: 48,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      children: [
        ActionChip(
          avatar: Icon(Icons.crop_portrait_outlined, size: 17),
          label: Text(_selectedProjectLabel(strings)),
          onPressed: _openFilters,
        ),
        const SizedBox(width: 8),
        ActionChip(
          avatar: Icon(Icons.dashboard_outlined, size: 17),
          label: Text(_selectedAreaLabel(strings)),
          onPressed: _openFilters,
        ),
      ],
    ),
  );

  Widget _buildTabs(AppLocalizations strings, Map<_LibraryKind, int> counts) {
    final tabs = [
      (_LibraryKind.notes, strings.notes),
      (_LibraryKind.files, strings.files),
      (_LibraryKind.links, strings.links),
    ];
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          for (final (kind, label) in tabs)
            Expanded(
              child: InkWell(
                onTap: () => setState(() {
                  selectedKind = kind;
                  sort = _LibrarySort.recent;
                }),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(kind.contentKind.icon, size: 18),
                          const SizedBox(width: 5),
                          Text(label, maxLines: 1),
                          const SizedBox(width: 5),
                          Text(
                            '${counts[kind] ?? 0}',
                            style: TextStyle(color: appMutedText(context)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 2,
                      color: selectedKind == kind
                          ? brandBlue
                          : Colors.transparent,
                    ),
                  ],
                ),
              ),
            ),
          PopupMenuButton<_LibrarySort>(
            tooltip: strings.sortBy,
            icon: Icon(Icons.sort),
            initialValue: sort,
            onSelected: (value) => setState(() => sort = value),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _LibrarySort.recent,
                child: Text(strings.recentlyUpdated),
              ),
              PopupMenuItem(
                value: _LibrarySort.name,
                child: Text(strings.nameAscending),
              ),
              if (selectedKind == _LibraryKind.files)
                PopupMenuItem(
                  value: _LibrarySort.size,
                  child: Text(strings.largestFirst),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openFilters() async {
    final value = await showModalBottomSheet<_LibraryFilterSelection>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (_) => _LibraryFilterSheet(
        organization: widget.organization,
        selection: _LibraryFilterSelection(
          projectId: projectFilter,
          areaId: areaFilter,
          includeArchived: includeArchived,
        ),
      ),
    );
    if (value != null && mounted) {
      setState(() {
        projectFilter = value.projectId;
        areaFilter = value.areaId;
        includeArchived = value.includeArchived;
      });
    }
  }

  Future<void> _createItem(_LibraryKind kind) async {
    switch (kind) {
      case _LibraryKind.notes:
        await showNoteEditor(context, widget.organization, projectId: null);
      case _LibraryKind.files:
        await showFileCaptureSheet(
          context,
          widget.organization,
          projectId: null,
        );
      case _LibraryKind.links:
        await showLinkEditor(context, widget.organization, projectId: null);
    }
  }

  Future<void> _openEntry(_LibraryEntry entry) async {
    switch (entry.kind) {
      case _LibraryKind.notes:
        await showNoteEditor(context, widget.organization, note: entry.note);
      case _LibraryKind.files:
        await openAttachmentPreview(context, entry.file, widget.organization);
      case _LibraryKind.links:
        final link = entry.link;
        try {
          final opened = await launchUrl(link.uri);
          if (!opened && mounted) {
            ScaffoldMessenger.of(context).showReplacingSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).linkOpenFailed),
              ),
            );
          }
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showReplacingSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).linkOpenFailed),
              ),
            );
          }
        }
    }
  }

  String _selectedProjectLabel(AppLocalizations strings) {
    if (projectFilter == null) return strings.allProjects;
    if (projectFilter == _inboxFilter) return strings.inbox;
    return widget.organization.projects
            .where((item) => item.id == projectFilter)
            .firstOrNull
            ?.name ??
        strings.allProjects;
  }

  String _selectedAreaLabel(AppLocalizations strings) {
    if (areaFilter == null) return strings.allAreas;
    if (areaFilter == _noAreaFilter) return strings.noArea;
    return widget.organization.areas
            .where((item) => item.id == areaFilter)
            .firstOrNull
            ?.name ??
        strings.allAreas;
  }

  String _emptyMessage(AppLocalizations strings) {
    if (searchController.text.trim().isNotEmpty ||
        projectFilter != null ||
        areaFilter != null) {
      return strings.noLibraryResults;
    }
    return switch (selectedKind) {
      _LibraryKind.notes => strings.noNotes,
      _LibraryKind.files => strings.noFiles,
      _LibraryKind.links => strings.noLinks,
    };
  }

  String _createLabel(AppLocalizations strings) => switch (selectedKind) {
    _LibraryKind.notes => strings.newNote,
    _LibraryKind.files => strings.newFile,
    _LibraryKind.links => strings.addLink,
  };
}

class _LibraryFilterSelection {
  const _LibraryFilterSelection({
    required this.projectId,
    required this.areaId,
    required this.includeArchived,
  });

  final String? projectId;
  final String? areaId;
  final bool includeArchived;
}

class _LibraryFilterSheet extends StatefulWidget {
  const _LibraryFilterSheet({
    required this.organization,
    required this.selection,
  });

  final OrganizationController organization;
  final _LibraryFilterSelection selection;

  @override
  State<_LibraryFilterSheet> createState() => _LibraryFilterSheetState();
}

class _LibraryFilterSheetState extends State<_LibraryFilterSheet> {
  late String? projectId = widget.selection.projectId;
  late String? areaId = widget.selection.areaId;
  late bool includeArchived = widget.selection.includeArchived;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final projects =
        widget.organization.projects
            .where((project) => includeArchived || !project.isArchived)
            .toList()
          ..sort((a, b) {
            final aArea = widget.organization.areas
                .where((area) => area.id == a.areaId)
                .firstOrNull
                ?.name;
            final bArea = widget.organization.areas
                .where((area) => area.id == b.areaId)
                .firstOrNull
                ?.name;
            final areaCompare = (aArea ?? '').compareTo(bArea ?? '');
            return areaCompare == 0 ? a.name.compareTo(b.name) : areaCompare;
          });
    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .82,
        child: Column(
          children: [
            SheetHeading(
              title: strings.libraryFilters,
              onClose: () => Navigator.pop(context),
              onSave: () => Navigator.pop(
                context,
                _LibraryFilterSelection(
                  projectId: projectId,
                  areaId: areaId,
                  includeArchived: includeArchived,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 12),
                children: [
                  SwitchListTile(
                    title: Text(strings.includeArchived),
                    value: includeArchived,
                    onChanged: (value) => setState(() {
                      includeArchived = value;
                      if (!value &&
                          widget.organization.projects.any(
                            (project) =>
                                project.id == projectId && project.isArchived,
                          )) {
                        projectId = null;
                      }
                    }),
                  ),
                  SectionLabel(strings.project),
                  _FilterOption(
                    title: strings.allProjects,
                    selected: projectId == null,
                    onTap: () => setState(() => projectId = null),
                  ),
                  _FilterOption(
                    title: strings.inbox,
                    selected: projectId == _inboxFilter,
                    icon: Icons.inbox_outlined,
                    onTap: () => setState(() => projectId = _inboxFilter),
                  ),
                  for (final project in projects)
                    _FilterOption(
                      title: project.name,
                      subtitle: _projectArea(project, strings),
                      selected: projectId == project.id,
                      icon: Icons.crop_portrait_outlined,
                      onTap: () => setState(() => projectId = project.id),
                    ),
                  SectionLabel(strings.area),
                  _FilterOption(
                    title: strings.allAreas,
                    selected: areaId == null,
                    icon: Icons.dashboard_outlined,
                    onTap: () => setState(() => areaId = null),
                  ),
                  _FilterOption(
                    title: strings.noArea,
                    selected: areaId == _noAreaFilter,
                    icon: Icons.folder_outlined,
                    onTap: () => setState(() => areaId = _noAreaFilter),
                  ),
                  for (final area in widget.organization.areas)
                    _FilterOption(
                      title: area.name,
                      selected: areaId == area.id,
                      icon: iconFor(area.iconKey),
                      onTap: () => setState(() => areaId = area.id),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(
                    context,
                    const _LibraryFilterSelection(
                      projectId: null,
                      areaId: null,
                      includeArchived: false,
                    ),
                  ),
                  child: Text(strings.clearFilters),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _projectArea(Project project, AppLocalizations strings) {
    if (project.isArchived) return strings.archivedProjects;
    return widget.organization.areas
        .where((area) => area.id == project.areaId)
        .firstOrNull
        ?.name;
  }
}

class _FilterOption extends StatelessWidget {
  const _FilterOption({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    tileColor: appSurfaceColor(context),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    leading: icon == null ? null : Icon(icon, color: brandBlue),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: selected ? Icon(Icons.check, color: brandBlue) : null,
    onTap: onTap,
  );
}

class _LibraryEntry {
  const _LibraryEntry({
    required this.kind,
    required this.record,
    required this.title,
    required this.preview,
    required this.projectId,
    required this.tagIds,
    required this.updatedAt,
  });

  final _LibraryKind kind;
  final Object record;
  final String title;
  final String preview;
  final String? projectId;
  final List<String> tagIds;
  final DateTime updatedAt;

  Note get note => record as Note;
  StoredAttachment get file => record as StoredAttachment;
  SavedLink get link => record as SavedLink;
}

class _LibraryResultCard extends StatelessWidget {
  const _LibraryResultCard({
    required this.entry,
    required this.organization,
    required this.onOpen,
    this.onEditLink,
  });

  final _LibraryEntry entry;
  final OrganizationController organization;
  final VoidCallback onOpen;
  final VoidCallback? onEditLink;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final project = organization.projects
        .where((item) => item.id == entry.projectId)
        .firstOrNull;
    final area = organization.areas
        .where((item) => item.id == project?.areaId)
        .firstOrNull;
    final location = entry.projectId == null
        ? strings.inbox
        : [project?.name, area?.name].whereType<String>().join(' · ');
    final tagNames = organization.tags
        .where((tag) => entry.tagIds.contains(tag.id))
        .map((tag) => tag.name)
        .join(' · ');
    final type = switch (entry.kind) {
      _LibraryKind.notes => strings.notes,
      _LibraryKind.files => strings.files,
      _LibraryKind.links => strings.links,
    };
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Material(
        color: appSurfaceColor(context),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 6, 10),
            child: Row(
              children: [
                _preview(context),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (entry.preview.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          entry.preview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: appMutedText(context),
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 5),
                      Text(
                        '$type · $location',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: brandBlue, fontSize: 11),
                      ),
                      if (tagNames.isNotEmpty)
                        Text(
                          tagNames,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xFF8155A5),
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onEditLink != null)
                  IconButton(
                    onPressed: onEditLink,
                    tooltip: strings.edit,
                    icon: Icon(Icons.edit_outlined),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _preview(BuildContext context) {
    if (entry.kind == _LibraryKind.files) {
      final storage = organization.attachmentStorage;
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 76,
          height: 66,
          child: storage == null
              ? Icon(Icons.insert_drive_file_outlined)
              : AttachmentThumbnail(attachment: entry.file, storage: storage),
        ),
      );
    }
    if (entry.kind == _LibraryKind.links) {
      final link = entry.link;
      final imageUrl = link.previewImageUrl;
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 76,
          height: 66,
          child: imageUrl == null
              ? _iconPreview(Icons.link)
              : Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _iconPreview(Icons.link),
                ),
        ),
      );
    }
    return Container(
      width: 76,
      height: 66,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1D8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.sticky_note_2_outlined, color: Color(0xFFB08030)),
    );
  }

  Widget _iconPreview(IconData icon) => Container(
    color: const Color(0xFFE7F2FF),
    child: Icon(icon, color: brandBlue, size: 28),
  );
}

class _LibraryEmptyState extends StatelessWidget {
  const _LibraryEmptyState({
    required this.message,
    required this.createLabel,
    required this.kind,
    required this.onCreate,
  });

  final String message;
  final String createLabel;
  final ContentKind kind;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DashedIcon(kind: kind),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: appMutedText(context)),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onCreate,
            icon: Icon(kind.icon),
            label: Text(createLabel),
            style: FilledButton.styleFrom(
              backgroundColor: kind.backdrop(context, strong: true),
              foregroundColor: kind.accent(context),
            ),
          ),
        ],
      ),
    ),
  );
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kilobytes = bytes / 1024;
  if (kilobytes < 1024) return '${kilobytes.toStringAsFixed(1)} KB';
  return '${(kilobytes / 1024).toStringAsFixed(1)} MB';
}
