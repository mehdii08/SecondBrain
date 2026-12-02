import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'design.dart';

class ProjectTasksView extends StatelessWidget {
  const ProjectTasksView({
    super.key,
    required this.tasks,
    required this.newestFirst,
    required this.onAdd,
    required this.onToggle,
  });

  final List<ProjectTask> tasks;
  final bool newestFirst;
  final VoidCallback onAdd;
  final ValueChanged<ProjectTask> onToggle;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    if (tasks.isEmpty) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 24, 8, 20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsetsDirectional.fromSTEB(20, 29, 20, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.045),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                const DashedIcon(icon: Icons.check_box_outlined),
                const SizedBox(height: 17),
                Text(
                  strings.noTasksInProject,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111116),
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  strings.tasksStayHere,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, size: 23),
                  label: Text(strings.newTask),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF087CF2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      18,
                      10,
                      20,
                      10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final sorted = List<ProjectTask>.of(tasks)
      ..sort(
        (a, b) => newestFirst
            ? b.createdAt.compareTo(a.createdAt)
            : a.createdAt.compareTo(b.createdAt),
      );
    return SafeArea(
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 22, 10, 24),
        children: [
          Row(
            children: [
              Text(
                strings.tasks,
                style: const TextStyle(fontSize: 21, color: Color(0xFF55545B)),
              ),
              const Spacer(),
              Text('${tasks.length}', style: const TextStyle(color: mutedText)),
              IconButton(onPressed: onAdd, icon: const Icon(Icons.add)),
            ],
          ),
          const SizedBox(height: 10),
          for (final task in sorted)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                child: CheckboxListTile(
                  value: task.isDone,
                  onChanged: (_) => onToggle(task),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    task.title,
                    style: TextStyle(
                      decoration: task.isDone
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle: task.description.isEmpty
                      ? null
                      : Text(task.description),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class TaskCaptureSheet extends StatefulWidget {
  const TaskCaptureSheet({
    super.key,
    required this.projectId,
    required this.organization,
  });

  final String projectId;
  final OrganizationController organization;

  @override
  State<TaskCaptureSheet> createState() => _TaskCaptureSheetState();
}

class _TaskCaptureSheetState extends State<TaskCaptureSheet> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  bool saving = false;
  bool showTitleError = false;

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (titleController.text.trim().isEmpty) {
      setState(() => showTitleError = true);
      return;
    }
    setState(() => saving = true);
    try {
      await widget.organization.createTask(
        projectId: widget.projectId,
        title: titleController.text,
        description: descriptionController.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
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
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD4D4D9),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 23),
              decoration: InputDecoration(
                hintText: strings.taskTitleHint,
                errorText: showTitleError ? strings.nameRequired : null,
                border: InputBorder.none,
              ),
              onChanged: (_) {
                if (showTitleError) setState(() => showTitleError = false);
              },
              onSubmitted: (_) => save(),
            ),
            TextField(
              controller: descriptionController,
              maxLines: 2,
              minLines: 1,
              decoration: InputDecoration(
                hintText: strings.taskDescriptionHint,
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconButton.filled(
                onPressed: saving ? null : save,
                icon: const Icon(Icons.arrow_upward),
                style: IconButton.styleFrom(backgroundColor: brandBlue),
                tooltip: strings.save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
