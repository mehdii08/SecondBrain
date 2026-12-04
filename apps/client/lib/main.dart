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
    await Future.wait([organization.initialize(), settings.initialize()]);
    reminders.languageCode = settings.languageCode ?? 'en';
    settings.addListener(() {
      reminders.languageCode = settings.languageCode ?? 'en';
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
      title: 'SecondBrain',
      locale: settings.languageCode == null
          ? null
          : Locale(settings.languageCode!),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
        FlutterQuillLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: brandBlue),
        scaffoldBackgroundColor: pageColor,
      ),
      builder: (context, child) => AppSettingsScope(
        settings: settings,
        child: ColoredBox(
          color: pageColor,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: child,
            ),
          ),
        ),
      ),
      home: HomeShell(
        organization: organization,
        settings: settings,
        reminders: activeReminders,
        initialReminderPayload: activeReminders.launchPayload,
      ),
    ),
  );
}
