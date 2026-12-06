import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../services/reminder_service.dart';
import 'design.dart';

Future<List<int>?> showReminderPicker(
  BuildContext context, {
  required List<int> current,
  required ReminderService service,
}) => showModalBottomSheet<List<int>>(
  context: context,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  builder: (_) => ReminderPickerSheet(current: current, service: service),
);

Future<int?> showReminderOffsetEditor(
  BuildContext context, {
  required int currentMinutes,
}) => showDialog<int>(
  context: context,
  builder: (_) => _CustomReminderDialog(initialMinutes: currentMinutes),
);

String reminderOffsetLabel(AppLocalizations strings, int offset) =>
    switch (offset) {
      0 => strings.onTime,
      5 => strings.fiveMinutesBefore,
      15 => strings.fifteenMinutesBefore,
      30 => strings.thirtyMinutesBefore,
      60 => strings.oneHourBefore,
      1440 => strings.oneDayBefore,
      _ => _customReminderOffsetLabel(strings, offset),
    };

String _customReminderOffsetLabel(AppLocalizations strings, int offset) {
  final days = offset ~/ 1440;
  final hours = (offset % 1440) ~/ 60;
  final minutes = offset % 60;
  final parts = <String>[
    if (days > 0) strings.reminderDaysUnit(days),
    if (hours > 0) strings.reminderHoursUnit(hours),
    if (minutes > 0) strings.reminderMinutesUnit(minutes),
  ];
  return strings.reminderBefore(parts.join(' '));
}

class ReminderPickerSheet extends StatefulWidget {
  const ReminderPickerSheet({
    super.key,
    required this.current,
    required this.service,
  });

  final List<int> current;
  final ReminderService service;

  @override
  State<ReminderPickerSheet> createState() => _ReminderPickerSheetState();
}

class _ReminderPickerSheetState extends State<ReminderPickerSheet> {
  late final Set<int> selected = widget.current.toSet();
  ReminderPermissionState? permission;
  bool permissionRequestAttempted = false;

  static const presets = <int>[0, 5, 15, 30, 60, 1440];

  @override
  void initState() {
    super.initState();
    _loadPermission();
  }

  Future<void> _loadPermission() async {
    final value = await widget.service.permissionState();
    if (mounted) setState(() => permission = value);
  }

  Future<void> _requestIfNeeded() async {
    final strings = AppLocalizations.of(context);
    permission ??= await widget.service.permissionState();
    if (!mounted) return;
    if (permission == ReminderPermissionState.granted) return;
    if (permissionRequestAttempted) return;
    permissionRequestAttempted = true;
    if (widget.service.isAndroid) {
      permission = await widget.service.requestPermission();
      if (mounted) setState(() {});
      return;
    }
    final allow = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.reminderPermissionTitle),
        content: Text(strings.reminderPermissionExplanation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.allowNotifications),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (allow == true) {
      permission = await widget.service.requestPermission();
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggle(int offset) async {
    if (!selected.contains(offset)) {
      await _requestIfNeeded();
      if (!mounted) return;
    }
    setState(() {
      if (selected.contains(offset)) {
        selected.remove(offset);
      } else {
        selected.add(offset);
      }
    });
  }

  Future<void> _addCustom() async {
    final value = await showDialog<int>(
      context: context,
      builder: (context) => const _CustomReminderDialog(),
    );
    if (value == null || !mounted) return;
    if (!selected.contains(value)) {
      await _requestIfNeeded();
      if (!mounted) return;
    }
    setState(() => selected.add(value));
  }

  Future<void> _openSettings() async {
    if (widget.service.isWeb) {
      final strings = AppLocalizations.of(context);
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(strings.notificationSettings),
          content: Text(strings.browserNotificationSettingsHint),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(strings.ok),
            ),
          ],
        ),
      );
      return;
    }
    await widget.service.openNotificationSettings();
    permissionRequestAttempted = false;
    final value = await widget.service.refreshPermissionAndReschedule();
    if (mounted) setState(() => permission = value);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final ordered = selected.toList()..sort();
    final webFallback = widget.service.isWeb && ordered.isNotEmpty;
    final needsSettings =
        ordered.isNotEmpty &&
        (permission == ReminderPermissionState.denied ||
            permission == ReminderPermissionState.exactAlarmDenied);
    final unsupported =
        ordered.isNotEmpty && permission == ReminderPermissionState.unavailable;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          16,
          12,
          16,
          18 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                ),
                Expanded(
                  child: Text(
                    strings.reminders,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18),
                  ),
                ),
                IconButton.filled(
                  onPressed: () {
                    final result = ordered;
                    Navigator.pop(context, result);
                  },
                  icon: Icon(Icons.check),
                  tooltip: AppLocalizations.of(context).save,
                  style: IconButton.styleFrom(backgroundColor: brandBlue),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Card(
              color: appSurfaceColor(context),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    title: Text(strings.none),
                    trailing: selected.isEmpty
                        ? Icon(Icons.check, color: brandBlue)
                        : null,
                    onTap: () => setState(selected.clear),
                  ),
                  for (final offset in presets)
                    ListTile(
                      title: Text(_label(strings, offset)),
                      trailing: selected.contains(offset)
                          ? Icon(Icons.check, color: brandBlue)
                          : null,
                      onTap: () => _toggle(offset),
                    ),
                  const Divider(height: 1),
                  ListTile(
                    title: Text(strings.customReminder),
                    trailing: Icon(Icons.chevron_right),
                    onTap: _addCustom,
                  ),
                ],
              ),
            ),
            if (needsSettings) ...[
              const SizedBox(height: 12),
              _PermissionNotice(
                message: permission == ReminderPermissionState.exactAlarmDenied
                    ? strings.exactAlarmPermissionDenied
                    : strings.reminderPermissionDenied,
                action: strings.notificationSettings,
                onTap: _openSettings,
              ),
            ] else if (unsupported && ordered.isNotEmpty) ...[
              const SizedBox(height: 12),
              _PermissionNotice(
                message: strings.reminderNotificationsUnavailable,
              ),
            ],
            if (webFallback) ...[
              const SizedBox(height: 12),
              _PermissionNotice(
                message: strings.webBackgroundAlertsUnavailable,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _label(AppLocalizations strings, int offset) =>
      reminderOffsetLabel(strings, offset);
}

class _PermissionNotice extends StatelessWidget {
  const _PermissionNotice({required this.message, this.action, this.onTap});

  final String message;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF3E0),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(Icons.notifications_off_outlined, color: Color(0xFF9A5B00)),
        const SizedBox(width: 10),
        Expanded(child: Text(message, style: TextStyle(fontSize: 13))),
        if (action != null && onTap != null)
          TextButton(onPressed: onTap, child: Text(action!)),
      ],
    ),
  );
}

class _CustomReminderDialog extends StatefulWidget {
  const _CustomReminderDialog({this.initialMinutes = 60});

  final int initialMinutes;

  @override
  State<_CustomReminderDialog> createState() => _CustomReminderDialogState();
}

class _CustomReminderDialogState extends State<_CustomReminderDialog> {
  late int days;
  late int hours;
  late int minutes;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialMinutes.clamp(0, 364 * 1440 + 1439);
    days = initial ~/ 1440;
    hours = (initial % 1440) ~/ 60;
    minutes = initial % 60;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(strings.customReminder),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: _numberPicker(strings.days, 364, days, (v) => days = v),
              ),
              Expanded(
                child: _numberPicker(
                  strings.hours,
                  23,
                  hours,
                  (v) => hours = v,
                ),
              ),
              Expanded(
                child: _numberPicker(
                  strings.minutes,
                  59,
                  minutes,
                  (v) => minutes = v,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            strings.customReminderDuration(days, hours, minutes),
            textAlign: TextAlign.center,
            style: TextStyle(color: appMutedText(context)),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, days * 1440 + hours * 60 + minutes),
          child: Text(strings.add),
        ),
      ],
    );
  }

  Widget _numberPicker(
    String label,
    int maximum,
    int value,
    ValueChanged<int> onChanged,
  ) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 3),
    child: DropdownButtonFormField<int>(
      initialValue: value,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: [
        for (var number = 0; number <= maximum; number++)
          DropdownMenuItem(value: number, child: Text('$number')),
      ],
      onChanged: (next) {
        if (next != null) setState(() => onChanged(next));
      },
    ),
  );
}
