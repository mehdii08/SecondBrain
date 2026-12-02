import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'src/controllers/organization_controller.dart';
import 'src/controllers/settings_controller.dart';
import 'src/data/local_database.dart';
import 'src/data/organization_repository.dart';
import 'src/data/settings_repository.dart';
import 'src/ui/design.dart';
import 'src/ui/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final database = await openLocalDatabase();
    final organization = OrganizationController(
      SembastOrganizationRepository(database),
    );
    final settings = SettingsController(SembastSettingsRepository(database));
    await Future.wait([organization.initialize(), settings.initialize()]);
    runApp(SecondBrainApp(organization: organization, settings: settings));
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
  const SecondBrainApp({
    super.key,
    required this.organization,
    required this.settings,
  });

  final OrganizationController organization;
  final SettingsController settings;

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
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: brandBlue),
        scaffoldBackgroundColor: pageColor,
      ),
      builder: (context, child) => ColoredBox(
        color: pageColor,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: child,
          ),
        ),
      ),
      home: HomeShell(organization: organization, settings: settings),
    ),
  );
}
