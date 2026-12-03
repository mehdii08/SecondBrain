import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../controllers/settings_controller.dart';
import 'design.dart';
import 'inbox_page.dart';
import 'projects_page.dart';
import 'upcoming_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.organization,
    required this.settings,
  });
  final OrganizationController organization;
  final SettingsController settings;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final labels = [
      strings.projects,
      strings.upcoming,
      strings.inbox,
      strings.calendar,
    ];
    final icons = [
      Icons.grid_view_outlined,
      Icons.schedule_outlined,
      Icons.inbox_outlined,
      Icons.calendar_today_outlined,
    ];
    return Scaffold(
      body: IndexedStack(
        index: selectedTab,
        children: [
          ProjectsPage(
            organization: widget.organization,
            settings: widget.settings,
          ),
          UpcomingPage(organization: widget.organization),
          InboxPage(organization: widget.organization),
          _EmptyHomePage(
            title: strings.calendar,
            message: strings.noCalendarItems,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: pageColor,
          padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 5),
          child: Row(
            children: [
              for (var index = 0; index < labels.length; index++)
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => selectedTab = index),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 66,
                          height: 39,
                          decoration: BoxDecoration(
                            color: index == selectedTab
                                ? const Color(0xFFE0F0FF)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Icon(
                            icons[index],
                            size: 26,
                            color: index == selectedTab
                                ? brandBlue
                                : Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          labels[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: index == selectedTab
                                ? brandBlue
                                : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyHomePage extends StatelessWidget {
  const _EmptyHomePage({required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 75),
          Text(title, style: const TextStyle(fontSize: 27)),
          const SizedBox(height: 50),
          Center(
            child: Text(message, style: const TextStyle(color: mutedText)),
          ),
        ],
      ),
    ),
  );
}
