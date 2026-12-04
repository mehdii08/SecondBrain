import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../domain/recurrence.dart';
import 'design.dart';

/// Distinguishes dismissing the picker from explicitly choosing Never.
class RepeatSelection {
  const RepeatSelection(this.rule);

  final RecurrenceRule? rule;
}

enum RecurrenceEditScope { occurrence, series }

Future<RecurrenceEditScope?> showRecurrenceScopePicker(
  BuildContext context, {
  required bool deleting,
  required bool canChooseOccurrence,
}) => showModalBottomSheet<RecurrenceEditScope>(
  context: context,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  builder: (sheetContext) {
    final strings = AppLocalizations.of(sheetContext);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeading(
            title: deleting
                ? strings.deleteRepeatScope
                : strings.editRepeatScope,
            onClose: () => Navigator.pop(sheetContext),
          ),
          if (canChooseOccurrence)
            ListTile(
              leading: Icon(Icons.event_outlined),
              title: Text(strings.thisOccurrence),
              subtitle: Text(strings.thisOccurrenceDescription),
              onTap: () =>
                  Navigator.pop(sheetContext, RecurrenceEditScope.occurrence),
            ),
          ListTile(
            leading: Icon(Icons.repeat),
            title: Text(strings.entireSeries),
            subtitle: Text(strings.entireSeriesDescription),
            onTap: () =>
                Navigator.pop(sheetContext, RecurrenceEditScope.series),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  },
);

Future<bool> showDeleteConfirmation(
  BuildContext context, {
  required String message,
}) async {
  final strings = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(strings.delete),
          content: Text(message),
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
      ) ??
      false;
}

Future<RepeatSelection?> showRepeatRulePicker(
  BuildContext context, {
  required RecurrenceRule? current,
  required bool allowCompletionDate,
}) => showModalBottomSheet<RepeatSelection>(
  context: context,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  builder: (context) => _RepeatOptionsSheet(
    current: current,
    allowCompletionDate: allowCompletionDate,
  ),
);

String repeatRuleLabel(AppLocalizations strings, RecurrenceRule? rule) {
  if (rule == null) return strings.never;
  return switch (rule.pattern) {
    RecurrencePattern.daily => strings.everyDay,
    RecurrencePattern.weekdays => strings.everyWeekday,
    RecurrencePattern.weekly => strings.everyWeek,
    RecurrencePattern.monthly => strings.everyMonth,
    RecurrencePattern.yearly => strings.everyYear,
    RecurrencePattern.custom => _customRuleLabel(strings, rule),
  };
}

String _customRuleLabel(AppLocalizations strings, RecurrenceRule rule) {
  if (rule.interval == 1) {
    return switch (rule.unit) {
      RecurrenceUnit.day => strings.everyDay,
      RecurrenceUnit.week => strings.everyWeek,
      RecurrenceUnit.month => strings.everyMonth,
      RecurrenceUnit.year => strings.everyYear,
    };
  }
  return switch (rule.unit) {
    RecurrenceUnit.day => strings.repeatEveryDays(rule.interval),
    RecurrenceUnit.week => strings.repeatEveryWeeks(rule.interval),
    RecurrenceUnit.month => strings.repeatEveryMonths(rule.interval),
    RecurrenceUnit.year => strings.repeatEveryYears(rule.interval),
  };
}

class _RepeatOptionsSheet extends StatelessWidget {
  const _RepeatOptionsSheet({
    required this.current,
    required this.allowCompletionDate,
  });

  final RecurrenceRule? current;
  final bool allowCompletionDate;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final options = <(String, RecurrenceRule?)>[
      (strings.never, null),
      (
        strings.everyDay,
        const RecurrenceRule(pattern: RecurrencePattern.daily),
      ),
      (
        strings.everyWeekday,
        const RecurrenceRule(pattern: RecurrencePattern.weekdays),
      ),
      (
        strings.everyWeek,
        const RecurrenceRule(pattern: RecurrencePattern.weekly),
      ),
      (
        strings.everyMonth,
        const RecurrenceRule(pattern: RecurrencePattern.monthly),
      ),
      (
        strings.everyYear,
        const RecurrenceRule(pattern: RecurrencePattern.yearly),
      ),
    ];

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .82,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeading(
              title: strings.repeat,
              onClose: () => Navigator.pop(context),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final (label, rule) in options)
                    ListTile(
                      title: Text(label),
                      trailing: _sameRule(current, rule)
                          ? Icon(Icons.check, color: brandBlue)
                          : null,
                      onTap: () =>
                          Navigator.pop(context, RepeatSelection(rule)),
                    ),
                  ListTile(
                    title: Text(
                      strings.customRepeat,
                      style: TextStyle(color: brandBlue),
                    ),
                    trailing: Icon(Icons.chevron_right),
                    onTap: () async {
                      final result = await showModalBottomSheet<RecurrenceRule>(
                        context: context,
                        isScrollControlled: true,
                        constraints: const BoxConstraints(maxWidth: 430),
                        backgroundColor: appPageColor(context),
                        builder: (context) => _CustomRepeatSheet(
                          current: current?.pattern == RecurrencePattern.custom
                              ? current!
                              : null,
                          allowCompletionDate: allowCompletionDate,
                        ),
                      );
                      if (result != null && context.mounted) {
                        Navigator.pop(context, RepeatSelection(result));
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _sameRule(RecurrenceRule? a, RecurrenceRule? b) {
    if (a == null || b == null) return a == null && b == null;
    return a.pattern == b.pattern &&
        a.interval == b.interval &&
        a.unit == b.unit &&
        a.basis == b.basis;
  }
}

class _CustomRepeatSheet extends StatefulWidget {
  const _CustomRepeatSheet({
    required this.current,
    required this.allowCompletionDate,
  });

  final RecurrenceRule? current;
  final bool allowCompletionDate;

  @override
  State<_CustomRepeatSheet> createState() => _CustomRepeatSheetState();
}

class _CustomRepeatSheetState extends State<_CustomRepeatSheet> {
  late final TextEditingController intervalController;
  late RecurrenceUnit unit;
  late RecurrenceBasis basis;
  bool intervalError = false;

  @override
  void initState() {
    super.initState();
    intervalController = TextEditingController(
      text: '${widget.current?.interval ?? 1}',
    );
    unit = widget.current?.unit ?? RecurrenceUnit.day;
    basis = widget.current?.basis ?? RecurrenceBasis.dueDate;
  }

  @override
  void dispose() {
    intervalController.dispose();
    super.dispose();
  }

  void save() {
    final interval = int.tryParse(intervalController.text.trim());
    if (interval == null || interval < 1 || interval > 9999) {
      setState(() => intervalError = true);
      return;
    }
    Navigator.pop(
      context,
      RecurrenceRule(
        pattern: RecurrencePattern.custom,
        interval: interval,
        unit: unit,
        basis: widget.allowCompletionDate ? basis : RecurrenceBasis.dueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          16,
          8,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetHeading(
                title: strings.customRepeat,
                onClose: () => Navigator.pop(context),
                onSave: save,
              ),
              if (widget.allowCompletionDate) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<RecurrenceBasis>(
                  initialValue: basis,
                  decoration: InputDecoration(labelText: strings.repeatType),
                  items: [
                    DropdownMenuItem(
                      value: RecurrenceBasis.dueDate,
                      child: Text(strings.byDueDates),
                    ),
                    DropdownMenuItem(
                      value: RecurrenceBasis.completionDate,
                      child: Text(strings.byCompletionDate),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => basis = value);
                  },
                ),
              ],
              const SizedBox(height: 16),
              Text(
                strings.frequency,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: intervalController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: strings.every,
                        errorText: intervalError ? strings.invalidRepeat : null,
                      ),
                      onChanged: (_) {
                        if (intervalError) {
                          setState(() => intervalError = false);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 4,
                    child: DropdownButtonFormField<RecurrenceUnit>(
                      initialValue: unit,
                      decoration: InputDecoration(labelText: strings.unit),
                      items: [
                        DropdownMenuItem(
                          value: RecurrenceUnit.day,
                          child: Text(strings.day),
                        ),
                        DropdownMenuItem(
                          value: RecurrenceUnit.week,
                          child: Text(strings.week),
                        ),
                        DropdownMenuItem(
                          value: RecurrenceUnit.month,
                          child: Text(strings.month),
                        ),
                        DropdownMenuItem(
                          value: RecurrenceUnit.year,
                          child: Text(strings.year),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => unit = value);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _customRuleLabel(
                  strings,
                  RecurrenceRule(
                    pattern: RecurrencePattern.custom,
                    interval: int.tryParse(intervalController.text) ?? 1,
                    unit: unit,
                  ),
                ),
                style: TextStyle(color: appMutedText(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
