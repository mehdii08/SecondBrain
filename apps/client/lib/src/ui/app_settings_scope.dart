import 'package:material_ui/material_ui.dart';

import '../controllers/settings_controller.dart';

class AppSettingsScope extends InheritedNotifier<SettingsController> {
  const AppSettingsScope({
    super.key,
    required SettingsController settings,
    required super.child,
  }) : super(notifier: settings);

  static SettingsController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppSettingsScope>()?.notifier;
}
