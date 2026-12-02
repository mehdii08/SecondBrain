import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import 'design.dart';
import 'organization_forms.dart';

class ProjectDetail extends StatefulWidget {
  const ProjectDetail({
    super.key,
    required this.projectId,
    required this.organization,
  });

  final String projectId;
  final OrganizationController organization;

  @override
  State<ProjectDetail> createState() => _ProjectDetailState();
}

class _ProjectDetailState extends State<ProjectDetail> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.organization,
    builder: (context, _) {
      final strings = AppLocalizations.of(context);
      final matches = widget.organization.projects.where(
        (p) => p.id == widget.projectId,
      );
      if (matches.isEmpty) {
        return Scaffold(
          body: SafeArea(child: Center(child: Text(strings.loadFailed))),
        );
      }
      final project = matches.first;
      final labels = [
        strings.tasks,
        strings.notes,
        strings.files,
        strings.links,
        strings.calendar,
      ];
      final icons = [
        Icons.task_alt,
        Icons.sticky_note_2_outlined,
        Icons.attach_file,
        Icons.link,
        Icons.calendar_today_outlined,
      ];
      final messages = [
        strings.noTasks,
        strings.noNotes,
        strings.noFiles,
        strings.noLinks,
        strings.noCalendarItems,
      ];
      return Scaffold(
        appBar: AppBar(
          backgroundColor: pageColor,
          title: Text(project.name),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.more_horiz),
              tooltip: strings.edit,
              onPressed: () => showProjectEditor(
                context,
                widget.organization,
                project: project,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 38, 12, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      labels[selectedTab],
                      style: const TextStyle(
                        fontSize: 21,
                        color: Color(0xFF55545B),
                      ),
                    ),
                    const Spacer(),
                    if (selectedTab == 0 && project.dueDate != null)
                      Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(DateTime.parse(project.dueDate!)),
                        style: const TextStyle(color: mutedText),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: Center(
                    child: Text(
                      messages[selectedTab],
                      style: const TextStyle(color: mutedText),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            color: pageColor,
            padding: const EdgeInsetsDirectional.fromSTEB(3, 8, 3, 5),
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
                            width: 62,
                            height: 38,
                            decoration: BoxDecoration(
                              color: selectedTab == index
                                  ? const Color(0xFFE0F0FF)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Icon(
                              icons[index],
                              size: 25,
                              color: selectedTab == index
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
                              fontSize: 11,
                              color: selectedTab == index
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
    },
  );
}
