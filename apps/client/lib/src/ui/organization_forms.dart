import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'design.dart';
import 'date_presentation.dart';

String kindLabel(AppLocalizations s, ProjectKind kind) => switch (kind) {
  ProjectKind.general => s.general,
  ProjectKind.trip => s.trip,
  ProjectKind.journal => s.journal,
};

String stageLabel(AppLocalizations s, ProjectStage stage) => switch (stage) {
  ProjectStage.idea => s.idea,
  ProjectStage.planned => s.planned,
  ProjectStage.inProgress => s.inProgress,
  ProjectStage.completed => s.completed,
  ProjectStage.cancelled => s.cancelled,
};

Future<void> showAreaEditor(
  BuildContext context,
  OrganizationController controller, {
  Area? area,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
  ),
  builder: (_) => _AreaEditor(controller: controller, area: area),
);

Future<void> showNewProject(
  BuildContext context,
  OrganizationController controller, {
  String? initialAreaId,
}) async {
  final strings = AppLocalizations.of(context);
  final kind = await showModalBottomSheet<ProjectKind>(
    context: context,
    constraints: const BoxConstraints(maxWidth: 430),
    backgroundColor: appPageColor(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeading(
            title: strings.newProject,
            onClose: () => Navigator.pop(sheetContext),
          ),
          SectionLabel(strings.projectTypes),
          for (final option in ProjectKind.values)
            ListTile(
              tileColor: appSurfaceColor(context),
              leading: IconTile(
                iconKey: option.name,
                colorValue: brandBlue.toARGB32(),
              ),
              title: Text(kindLabel(strings, option)),
              subtitle: Text(switch (option) {
                ProjectKind.general => strings.generalDescription,
                ProjectKind.trip => strings.tripDescription,
                ProjectKind.journal => strings.journalDescription,
              }),
              trailing: Icon(Icons.chevron_right),
              onTap: () => Navigator.pop(sheetContext, option),
            ),
          const SizedBox(height: 16),
        ],
      ),
    ),
  );
  if (kind != null && context.mounted) {
    await showProjectEditor(
      context,
      controller,
      initialKind: kind,
      initialAreaId: initialAreaId,
    );
  }
}

Future<void> showProjectEditor(
  BuildContext context,
  OrganizationController controller, {
  Project? project,
  ProjectKind initialKind = ProjectKind.general,
  String? initialAreaId,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
  ),
  builder: (_) => _ProjectEditor(
    controller: controller,
    project: project,
    initialKind: initialKind,
    initialAreaId: initialAreaId,
  ),
);

class _AreaEditor extends StatefulWidget {
  const _AreaEditor({required this.controller, this.area});
  final OrganizationController controller;
  final Area? area;

  @override
  State<_AreaEditor> createState() => _AreaEditorState();
}

class _AreaEditorState extends State<_AreaEditor> {
  late final TextEditingController name;
  late String iconKey;
  late int colorValue;
  late int shade;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.area?.name ?? '');
    iconKey = widget.area?.iconKey ?? 'person';
    colorValue = widget.area?.colorValue ?? 0xFFA84BE8;
    shade = widget.area?.shade ?? 3;
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final strings = AppLocalizations.of(context);
    if (name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showReplacingSnackBar(SnackBar(content: Text(strings.nameRequired)));
      return;
    }
    setState(() => saving = true);
    try {
      await widget.controller.saveArea(
        existing: widget.area,
        name: name.text,
        iconKey: iconKey,
        colorValue: colorValue,
        shade: shade,
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showReplacingSnackBar(SnackBar(content: Text(strings.saveFailed)));
        setState(() => saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return FractionallySizedBox(
      heightFactor: 0.88,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            SheetHeading(
              title: widget.area == null ? strings.newArea : strings.editArea,
              onClose: () => Navigator.pop(context),
              onSave: saving ? null : save,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  MediaQuery.viewInsetsOf(context).bottom + 24,
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: name,
                      autofocus: widget.area == null,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: strings.areaName,
                        filled: true,
                        fillColor: appSurfaceColor(context),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => save(),
                    ),
                    SectionLabel(strings.appearance),
                    ColorAndIconPicker(
                      iconKey: iconKey,
                      colorValue: colorValue,
                      shade: shade,
                      onIconChanged: (value) => setState(() => iconKey = value),
                      onColorChanged: (value) =>
                          setState(() => colorValue = value),
                      onShadeChanged: (value) => setState(() => shade = value),
                    ),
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

class _ProjectEditor extends StatefulWidget {
  const _ProjectEditor({
    required this.controller,
    this.project,
    required this.initialKind,
    this.initialAreaId,
  });
  final OrganizationController controller;
  final Project? project;
  final ProjectKind initialKind;
  final String? initialAreaId;

  @override
  State<_ProjectEditor> createState() => _ProjectEditorState();
}

class _ProjectEditorState extends State<_ProjectEditor> {
  late final TextEditingController name;
  late final TextEditingController tripDestination;
  late ProjectKind kind;
  late ProjectStage stage;
  late String? areaId;
  late String? dueDate;
  late String? tripStartDate;
  late String? tripEndDate;
  late String iconKey;
  late int colorValue;
  late int shade;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final project = widget.project;
    name = TextEditingController(text: project?.name ?? '');
    tripDestination = TextEditingController(
      text: project?.tripDestination ?? '',
    );
    kind = project?.kind ?? widget.initialKind;
    stage = project?.stage ?? ProjectStage.planned;
    areaId = project?.areaId ?? widget.initialAreaId;
    dueDate = project?.dueDate;
    tripStartDate = project?.tripStartDate;
    tripEndDate = project?.tripEndDate;
    iconKey = project?.iconKey ?? 'project';
    colorValue = project?.colorValue ?? brandBlue.toARGB32();
    shade = project?.shade ?? 3;
  }

  @override
  void dispose() {
    name.dispose();
    tripDestination.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final strings = AppLocalizations.of(context);
    if (name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showReplacingSnackBar(SnackBar(content: Text(strings.nameRequired)));
      return;
    }
    final start = tripStartDate == null ? null : DateTime.parse(tripStartDate!);
    final end = tripEndDate == null ? null : DateTime.parse(tripEndDate!);
    if (start != null && end != null && end.isBefore(start)) {
      ScaffoldMessenger.of(context).showReplacingSnackBar(
        SnackBar(content: Text(strings.tripDateRangeInvalid)),
      );
      return;
    }
    setState(() => saving = true);
    try {
      await widget.controller.saveProject(
        existing: widget.project,
        name: name.text,
        areaId: areaId,
        kind: kind,
        stage: stage,
        dueDate: dueDate,
        tripDestination: tripDestination.text.trim().isEmpty
            ? null
            : tripDestination.text.trim(),
        tripStartDate: tripStartDate,
        tripEndDate: tripEndDate,
        iconKey: iconKey,
        colorValue: colorValue,
        shade: shade,
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showReplacingSnackBar(SnackBar(content: Text(strings.saveFailed)));
        setState(() => saving = false);
      }
    }
  }

  Future<void> pickDate() async {
    final selected = await showAppDatePicker(
      context: context,
      initialDate: dueDate == null ? DateTime.now() : DateTime.parse(dueDate!),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) {
      setState(
        () => dueDate =
            '${selected.year.toString().padLeft(4, '0')}-'
            '${selected.month.toString().padLeft(2, '0')}-'
            '${selected.day.toString().padLeft(2, '0')}',
      );
    }
  }

  Future<void> pickTripDate({required bool isStart}) async {
    final current = isStart ? tripStartDate : tripEndDate;
    final selected = await showAppDatePicker(
      context: context,
      initialDate: current == null ? DateTime.now() : DateTime.parse(current),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected == null || !mounted) return;
    final dateKey =
        '${selected.year.toString().padLeft(4, '0')}-'
        '${selected.month.toString().padLeft(2, '0')}-'
        '${selected.day.toString().padLeft(2, '0')}';
    setState(() {
      if (isStart) {
        tripStartDate = dateKey;
      } else {
        tripEndDate = dateKey;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return FractionallySizedBox(
      heightFactor: 0.95,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            SheetHeading(
              title: widget.project == null
                  ? strings.newProject
                  : strings.editProject,
              onClose: () => Navigator.pop(context),
              onSave: saving ? null : save,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  MediaQuery.viewInsetsOf(context).bottom + 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: name,
                      autofocus: widget.project == null,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: strings.projectName,
                        filled: true,
                        fillColor: appSurfaceColor(context),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => save(),
                    ),
                    SectionLabel(strings.projectTypes),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in ProjectKind.values)
                          ChoiceChip(
                            label: Text(kindLabel(strings, option)),
                            selected: kind == option,
                            onSelected: (_) => setState(() => kind = option),
                          ),
                      ],
                    ),
                    if (kind == ProjectKind.trip) ...[
                      SectionLabel(strings.tripDetails),
                      TextField(
                        controller: tripDestination,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: strings.destination,
                          prefixIcon: Icon(Icons.place_outlined),
                          filled: true,
                          fillColor: appSurfaceColor(context),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Material(
                        color: appSurfaceColor(context),
                        borderRadius: BorderRadius.circular(22),
                        child: Column(
                          children: [
                            ListTile(
                              title: Text(strings.startDate),
                              leading: Icon(Icons.flight_takeoff_outlined),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (tripStartDate != null)
                                    IconButton(
                                      tooltip: strings.clearDate,
                                      onPressed: () =>
                                          setState(() => tripStartDate = null),
                                      icon: Icon(Icons.close, size: 18),
                                    ),
                                  Text(
                                    tripStartDate == null
                                        ? strings.select
                                        : AppDatePresentation.formatMediumDate(
                                            context,
                                            DateTime.parse(tripStartDate!),
                                          ),
                                    style: TextStyle(color: brandBlue),
                                  ),
                                ],
                              ),
                              onTap: () => pickTripDate(isStart: true),
                            ),
                            Divider(height: 1),
                            ListTile(
                              title: Text(strings.endDate),
                              leading: Icon(Icons.flight_land_outlined),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (tripEndDate != null)
                                    IconButton(
                                      tooltip: strings.clearDate,
                                      onPressed: () =>
                                          setState(() => tripEndDate = null),
                                      icon: Icon(Icons.close, size: 18),
                                    ),
                                  Text(
                                    tripEndDate == null
                                        ? strings.select
                                        : AppDatePresentation.formatMediumDate(
                                            context,
                                            DateTime.parse(tripEndDate!),
                                          ),
                                    style: TextStyle(color: brandBlue),
                                  ),
                                ],
                              ),
                              onTap: () => pickTripDate(isStart: false),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SectionLabel(strings.area),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(strings.noArea),
                          selected: areaId == null,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => areaId = null),
                        ),
                        for (final area in widget.controller.areas)
                          ChoiceChip(
                            label: Text(area.name),
                            selected: areaId == area.id,
                            showCheckmark: false,
                            avatar: Icon(
                              iconFor(area.iconKey),
                              size: 18,
                              color: Color(area.colorValue),
                            ),
                            onSelected: (_) => setState(() => areaId = area.id),
                          ),
                      ],
                    ),
                    SectionLabel(strings.schedule),
                    Material(
                      color: appSurfaceColor(context),
                      borderRadius: BorderRadius.circular(22),
                      child: Column(
                        children: [
                          ListTile(
                            title: Text(strings.status),
                            leading: Icon(Icons.circle_outlined),
                            trailing: DropdownButton<ProjectStage>(
                              value: stage,
                              underline: const SizedBox.shrink(),
                              items: [
                                for (final value in ProjectStage.values)
                                  DropdownMenuItem(
                                    value: value,
                                    child: Text(stageLabel(strings, value)),
                                  ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => stage = value);
                                }
                              },
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            title: Text(strings.dueDate),
                            leading: Icon(Icons.calendar_month_outlined),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (dueDate != null)
                                  IconButton(
                                    onPressed: () =>
                                        setState(() => dueDate = null),
                                    icon: Icon(Icons.close, size: 18),
                                  ),
                                Text(
                                  dueDate == null
                                      ? strings.select
                                      : AppDatePresentation.formatMediumDate(
                                          context,
                                          DateTime.parse(dueDate!),
                                        ),
                                  style: TextStyle(color: brandBlue),
                                ),
                              ],
                            ),
                            onTap: pickDate,
                          ),
                        ],
                      ),
                    ),
                    SectionLabel(strings.appearance),
                    ColorAndIconPicker(
                      iconKey: iconKey,
                      colorValue: colorValue,
                      shade: shade,
                      onIconChanged: (value) => setState(() => iconKey = value),
                      onColorChanged: (value) =>
                          setState(() => colorValue = value),
                      onShadeChanged: (value) => setState(() => shade = value),
                    ),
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
