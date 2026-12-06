import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'design.dart';

Future<List<String>?> showProjectTagPicker(
  BuildContext context,
  OrganizationController organization, {
  required String? projectId,
  required List<String> selectedTagIds,
}) => showModalBottomSheet<List<String>>(
  context: context,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  builder: (_) => _TagPickerSheet(
    organization: organization,
    projectId: projectId,
    selectedTagIds: selectedTagIds,
  ),
);

/// Keeps global tags, and asks how to handle project tags unavailable in the
/// destination scope. Conversion is the primary/default action.
Future<List<String>?> showProjectTagMoveOptions(
  BuildContext context,
  OrganizationController organization, {
  required List<String> tagIds,
  required String? destinationProjectId,
}) async {
  final incompatibleTags = organization.tags
      .where(
        (tag) =>
            tagIds.contains(tag.id) &&
            tag.projectId != null &&
            tag.projectId != destinationProjectId,
      )
      .toList();
  if (incompatibleTags.isEmpty) return tagIds;
  final strings = AppLocalizations.of(context);
  final convert = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.projectTagMoveExplanation),
      content: Text(incompatibleTags.map((tag) => tag.name).join(' · ')),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(strings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(strings.removeProjectTags),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(strings.convertProjectTags),
        ),
      ],
    ),
  );
  if (convert == null) return null;
  if (!convert) {
    final incompatibleIds = incompatibleTags.map((tag) => tag.id).toSet();
    return tagIds.where((id) => !incompatibleIds.contains(id)).toList();
  }
  final normalizedIds = List<String>.of(tagIds);
  for (final tag in incompatibleTags) {
    final global = organization.tags
        .where(
          (candidate) =>
              candidate.isGlobal &&
              candidate.name.toLowerCase() == tag.name.toLowerCase(),
        )
        .firstOrNull;
    final destination =
        global ??
        await organization.saveTag(
          projectId: null,
          name: tag.name,
          colorValue: tag.colorValue,
        );
    normalizedIds[normalizedIds.indexOf(tag.id)] = destination.id;
  }
  return normalizedIds.toSet().toList();
}

class _TagPickerSheet extends StatefulWidget {
  const _TagPickerSheet({
    required this.organization,
    required this.projectId,
    required this.selectedTagIds,
  });

  final OrganizationController organization;
  final String? projectId;
  final List<String> selectedTagIds;

  @override
  State<_TagPickerSheet> createState() => _TagPickerSheetState();
}

class _TagPickerSheetState extends State<_TagPickerSheet> {
  late final Set<String> selected = widget.selectedTagIds.toSet();

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final scopedTags = widget.organization.tags
          .where((tag) => tag.projectId == widget.projectId)
          .toList();
      final globalTags = widget.organization.tags
          .where((tag) => tag.isGlobal)
          .toList();
      return SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.78,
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
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                    ),
                    Expanded(
                      child: Text(
                        strings.selectTags,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    IconButton.filled(
                      onPressed: () =>
                          Navigator.pop(context, selected.toList()),
                      tooltip: strings.save,
                      style: IconButton.styleFrom(backgroundColor: brandBlue),
                      icon: Icon(Icons.check, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 10, 20),
                  children: [
                    if (widget.projectId != null)
                      _TagSection(
                        title: strings.projectTags,
                        tags: scopedTags,
                        selected: selected,
                        createLabel: strings.createProjectTag,
                        projectId: widget.projectId,
                        organization: widget.organization,
                        onToggle: _toggle,
                        onCreate: _createTag,
                        onManage: _manageTag,
                      ),
                    _TagSection(
                      title: strings.globalTags,
                      tags: globalTags,
                      selected: selected,
                      createLabel: strings.createGlobalTag,
                      projectId: null,
                      organization: widget.organization,
                      onToggle: _toggle,
                      onCreate: _createTag,
                      onManage: _manageTag,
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

  void _toggle(ProjectTag tag) {
    setState(() {
      if (!selected.add(tag.id)) selected.remove(tag.id);
    });
  }

  Future<void> _createTag(String? projectId) async {
    final strings = AppLocalizations.of(context);
    final name = await _askTagName(
      context,
      title: projectId == null
          ? strings.createGlobalTag
          : strings.createProjectTag,
    );
    if (name == null || !mounted) return;
    try {
      final tag = await widget.organization.saveTag(
        projectId: projectId,
        name: name,
      );
      if (mounted) setState(() => selected.add(tag.id));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showReplacingSnackBar(SnackBar(content: Text(strings.tagSaveFailed)));
      }
    }
  }

  Future<void> _manageTag(ProjectTag tag, String action) async {
    final strings = AppLocalizations.of(context);
    switch (action) {
      case 'rename':
        final name = await _askTagName(
          context,
          title: strings.renameTag,
          initialName: tag.name,
        );
        if (name == null || !mounted) return;
        try {
          await widget.organization.saveTag(
            existing: tag,
            projectId: tag.projectId,
            name: name,
            colorValue: tag.colorValue,
          );
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showReplacingSnackBar(
              SnackBar(content: Text(strings.tagSaveFailed)),
            );
          }
        }
      case 'merge':
        final candidates = widget.organization.tags
            .where(
              (candidate) =>
                  candidate.projectId == tag.projectId &&
                  candidate.id != tag.id,
            )
            .toList();
        if (candidates.isEmpty) return;
        final destination = await showModalBottomSheet<ProjectTag>(
          context: context,
          backgroundColor: appPageColor(context),
          builder: (sheetContext) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                SheetHeading(
                  title: strings.chooseTagToMerge,
                  onClose: () => Navigator.pop(sheetContext),
                ),
                for (final candidate in candidates)
                  ListTile(
                    leading: Icon(
                      Icons.sell_outlined,
                      color: Color(candidate.colorValue),
                    ),
                    title: Text(candidate.name),
                    onTap: () => Navigator.pop(sheetContext, candidate),
                  ),
              ],
            ),
          ),
        );
        if (destination == null || !mounted) return;
        await widget.organization.mergeTags(tag, destination);
        if (mounted) {
          setState(() {
            if (selected.remove(tag.id)) selected.add(destination.id);
          });
        }
      case 'delete':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(strings.deleteTag),
            content: Text(strings.deleteTagConfirmation(tag.name)),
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
        if (confirmed != true || !mounted) return;
        await widget.organization.deleteTag(tag);
        if (mounted) setState(() => selected.remove(tag.id));
    }
  }
}

class _TagSection extends StatelessWidget {
  const _TagSection({
    required this.title,
    required this.tags,
    required this.selected,
    required this.createLabel,
    required this.projectId,
    required this.organization,
    required this.onToggle,
    required this.onCreate,
    required this.onManage,
  });

  final String title;
  final List<ProjectTag> tags;
  final Set<String> selected;
  final String createLabel;
  final String? projectId;
  final OrganizationController organization;
  final ValueChanged<ProjectTag> onToggle;
  final ValueChanged<String?> onCreate;
  final void Function(ProjectTag, String) onManage;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F0FF),
        border: Border.all(color: const Color(0x1FA855F7)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
            child: Row(
              children: [
                Icon(Icons.sell_outlined, color: Color(0xFFA855F7)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: Color(0xFF67347C),
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x1FA855F7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('${tags.length}'),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 4),
            decoration: BoxDecoration(
              color: appPageColor(context),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                for (final tag in tags)
                  ListTile(
                    leading: Icon(
                      Icons.sell_outlined,
                      color: Color(tag.colorValue),
                    ),
                    title: Text(tag.name),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: selected.contains(tag.id),
                          onChanged: (_) => onToggle(tag),
                        ),
                        PopupMenuButton<String>(
                          tooltip: strings.moreActions,
                          onSelected: (action) => onManage(tag, action),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'rename',
                              child: Text(strings.renameTag),
                            ),
                            PopupMenuItem(
                              value: 'merge',
                              child: Text(strings.mergeTag),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(strings.deleteTag),
                            ),
                          ],
                        ),
                      ],
                    ),
                    onTap: () => onToggle(tag),
                  ),
                if (tags.isNotEmpty) const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.label_outline,
                    color: appMutedText(context),
                  ),
                  title: Text(
                    createLabel,
                    style: TextStyle(color: appMutedText(context)),
                  ),
                  onTap: () => onCreate(projectId),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<String?> _askTagName(
  BuildContext context, {
  required String title,
  String initialName = '',
}) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => _TagNameDialog(title: title, initialName: initialName),
  );
  if (name == null || name.trim().isEmpty) return null;
  return name.trim();
}

class _TagNameDialog extends StatefulWidget {
  const _TagNameDialog({required this.title, required this.initialName});

  final String title;
  final String initialName;

  @override
  State<_TagNameDialog> createState() => _TagNameDialogState();
}

class _TagNameDialogState extends State<_TagNameDialog> {
  late final TextEditingController controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: strings.tagName),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: Text(strings.save),
        ),
      ],
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 4),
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
