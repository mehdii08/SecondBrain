import 'package:material_ui/material_ui.dart';
import 'package:flutter_quill/flutter_quill.dart';

import 'dart:async';

import 'l10n/app_localizations.dart';
import 'src/controllers/organization_controller.dart';
import 'src/controllers/settings_controller.dart';
import 'src/data/attachment_storage.dart';
import 'src/data/local_database.dart';
import 'src/data/organization_repository.dart';
import 'src/data/settings_repository.dart';
import 'src/services/backup_service.dart';
import 'src/services/reminder_service.dart';
import 'src/ui/design.dart';
import 'src/ui/app_settings_scope.dart';
import 'src/ui/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final reminders = ReminderService();
    await reminders.initialize();
    final database = await openLocalDatabase();
    final repository = SembastOrganizationRepository(database);
    final attachmentStorage = createLocalAttachmentStorage(database);
    await BackupService.recoverPendingRestore(
      repository: repository,
      attachmentStorage: attachmentStorage,
    );
    final organization = OrganizationController(
      repository,
      reminders: reminders,
      attachmentStorage: attachmentStorage,
    );
    final settings = SettingsController(SembastSettingsRepository(database));
    void updateReminderLanguage() {
      reminders.languageCode =
          settings.displayLanguageCode ??
          SettingsController.defaultLanguageCode;
    }

    await settings.initialize();
    updateReminderLanguage();
    await organization.initialize();
    settings.addListener(() {
      updateReminderLanguage();
      organization.refresh();
    });
    runApp(
      SecondBrainApp(
        organization: organization,
        settings: settings,
        reminders: reminders,
      ),
    );
  } catch (error) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Could not open local data: $error')),
        ),
      ),
    );
  }
}

class SecondBrainApp extends StatelessWidget {
  SecondBrainApp({
    super.key,
    required this.organization,
    required this.settings,
    this.reminders,
  });

  final OrganizationController organization;
  final SettingsController settings;
  final ReminderService? reminders;
  late final ReminderService activeReminders = reminders ?? ReminderService();

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: settings,
    builder: (context, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Second Brain',
      locale: switch (settings.displayLanguageCode) {
        final language? => Locale(language),
        null => null,
      },
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
        FlutterQuillLocalizations.delegate,
      ],
      theme: lightAppTheme,
      darkTheme: darkAppTheme,
      themeMode: switch (settings.themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final dark =
            settings.themeMode == 'dark' ||
            (settings.themeMode == 'system' &&
                media.platformBrightness == Brightness.dark);
        return AppSettingsScope(
          settings: settings,
          child: MediaQuery(
            data: media.copyWith(
              textScaler: _MultipliedTextScaler(
                media.textScaler,
                settings.textScale,
              ),
            ),
            child: FocusTraversalGroup(
              policy: ReadingOrderTraversalPolicy(),
              child: ColoredBox(
                color: dark ? darkAppPalette.page : lightAppPalette.page,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      home: HomeShell(
        organization: organization,
        settings: settings,
        reminders: activeReminders,
        initialReminderPayload: activeReminders.launchPayload,
      ),
    ),
  );
}

/// Adds the app's preferred size while preserving platform nonlinear scaling.
class _MultipliedTextScaler extends TextScaler {
  const _MultipliedTextScaler(this.base, this.factor);

  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  @override
  // Legacy estimate required by TextScaler; real scaling remains nonlinear.
  double get textScaleFactor => base.scale(14) / 14 * factor;
}
