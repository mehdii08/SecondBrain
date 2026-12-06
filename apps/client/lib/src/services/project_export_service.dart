import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import '../domain/recurrence.dart';

enum ProjectExportContentType { tasks, notes, files, links, events }

class ProjectExportOptions {
  const ProjectExportOptions({
    required this.folderIds,
    required this.includeUnfiled,
    required this.contentTypes,
    required this.includeLinkedContent,
    required this.includeCompletedTasks,
    this.selectedTaskIds,
  });

  final Set<String> folderIds;
  final bool includeUnfiled;
  final Set<ProjectExportContentType> contentTypes;
  final bool includeLinkedContent;
  final bool includeCompletedTasks;
  final Set<String>? selectedTaskIds;
}

class ProjectExportArchive {
  const ProjectExportArchive({required this.bytes, required this.counts});

  final Uint8List bytes;
  final Map<ProjectExportContentType, int> counts;
}

class ProjectExportMissingFilesException implements Exception {
  const ProjectExportMissingFilesException();
}

class ProjectExportService {
  ProjectExportService(this.organization);

  final OrganizationController organization;

  Future<ProjectExportArchive> createArchive({
    required Project project,
    required ProjectExportOptions options,
    required AppLocalizations strings,
    required String languageCode,
    required bool rightToLeft,
    required String Function(String dateKey) formatDate,
    required String Function(String timeKey) formatTime,
    required String exportedAt,
  }) async {
    final projectFolders = organization.folders
        .where((folder) => folder.projectId == project.id)
        .toList();
    final validFolderIds = projectFolders.map((folder) => folder.id).toSet();
    final selectedFolderIds = options.folderIds
        .where(validFolderIds.contains)
        .toSet();

    bool inScope(String? projectId, String? folderId) {
      if (projectId != project.id) return false;
      if (folderId == null) return options.includeUnfiled;
      return selectedFolderIds.contains(folderId);
    }

    bool includes(ProjectExportContentType type) =>
        options.contentTypes.contains(type);
    bool taskIsAllowed(ProjectTask task) =>
        options.includeCompletedTasks ||
        (task.status != TaskStatus.done && task.status != TaskStatus.skipped);

    final tasksById = {for (final task in organization.tasks) task.id: task};
    final notesById = {for (final note in organization.notes) note.id: note};
    final draftsById = {
      for (final draft in organization.noteDrafts)
        if (!notesById.containsKey(draft.id)) draft.id: draft,
    };
    final filesById = {
      for (final file in organization.attachments) file.id: file,
    };
    final linksById = {for (final link in organization.links) link.id: link};
    final eventsById = {
      for (final event in organization.events) event.id: event,
    };

    final directTasks = includes(ProjectExportContentType.tasks)
        ? organization.tasks
              .where(
                (task) =>
                    task.projectId == project.id &&
                    inScope(task.projectId, task.folderId) &&
                    (options.selectedTaskIds == null ||
                        options.selectedTaskIds!.contains(task.id)) &&
                    taskIsAllowed(task),
              )
              .toList()
        : <ProjectTask>[];
    final directNotes = includes(ProjectExportContentType.notes)
        ? organization.notes
              .where((note) => inScope(note.projectId, note.folderId))
              .toList()
        : <Note>[];
    final directDrafts = includes(ProjectExportContentType.notes)
        ? organization.noteDrafts
              .where(
                (draft) =>
                    !notesById.containsKey(draft.id) &&
                    inScope(draft.projectId, draft.folderId),
              )
              .toList()
        : <NoteDraft>[];
    final directFiles = includes(ProjectExportContentType.files)
        ? organization.attachments
              .where((file) => inScope(file.projectId, file.folderId))
              .toList()
        : <StoredAttachment>[];
    final directLinks = includes(ProjectExportContentType.links)
        ? organization.links
              .where((link) => inScope(link.projectId, link.folderId))
              .toList()
        : <SavedLink>[];
    final directEvents = includes(ProjectExportContentType.events)
        ? organization.events
              .where((event) => inScope(event.projectId, event.folderId))
              .toList()
        : <CalendarEvent>[];

    final exportedTasks = {for (final task in directTasks) task.id: task};
    final exportedNotes = {for (final note in directNotes) note.id: note};
    final exportedDrafts = {for (final draft in directDrafts) draft.id: draft};
    final exportedFiles = {for (final file in directFiles) file.id: file};
    final exportedLinks = {for (final link in directLinks) link.id: link};
    final exportedEvents = {for (final event in directEvents) event.id: event};
    final selectedTaskReferences = directTasks
        .map(
          (task) =>
              ContentReference(type: ContentReferenceType.task, id: task.id),
        )
        .toSet();
    final relatedByTask = <String, Set<ContentReference>>{};

    if (options.includeLinkedContent && selectedTaskReferences.isNotEmpty) {
      for (final relationship in organization.relationships) {
        final selectedTask = selectedTaskReferences.firstWhereOrNull(
          relationship.connects,
        );
        if (selectedTask == null) continue;
        final related = relationship.other(selectedTask);
        if (related == null || !_typeEnabled(related.type, includes)) continue;
        final relatedTask = tasksById[related.id];
        final exists = switch (related.type) {
          ContentReferenceType.task =>
            relatedTask != null && taskIsAllowed(relatedTask),
          ContentReferenceType.note =>
            notesById.containsKey(related.id) ||
                draftsById.containsKey(related.id),
          ContentReferenceType.file => filesById.containsKey(related.id),
          ContentReferenceType.link => linksById.containsKey(related.id),
          ContentReferenceType.event => eventsById.containsKey(related.id),
        };
        if (!exists) continue;
        relatedByTask
            .putIfAbsent(selectedTask.id, () => <ContentReference>{})
            .add(related);
        switch (related.type) {
          case ContentReferenceType.task:
            exportedTasks[related.id] = tasksById[related.id]!;
          case ContentReferenceType.note:
            if (notesById[related.id] case final note?) {
              exportedNotes[related.id] = note;
            } else if (draftsById[related.id] case final draft?) {
              exportedDrafts[related.id] = draft;
            }
          case ContentReferenceType.file:
            exportedFiles[related.id] = filesById[related.id]!;
          case ContentReferenceType.link:
            exportedLinks[related.id] = linksById[related.id]!;
          case ContentReferenceType.event:
            exportedEvents[related.id] = eventsById[related.id]!;
        }
      }
    }

    if (includes(ProjectExportContentType.files)) {
      final attachedNoteIds = <String>{
        for (final note in exportedNotes.values) ...note.attachmentIds,
        for (final draft in exportedDrafts.values) ...draft.attachmentIds,
      };
      for (final id in attachedNoteIds) {
        if (filesById[id] case final file?) exportedFiles[id] = file;
      }
    }

    final storage = organization.attachmentStorage;
    final fileBytes = <String, Uint8List>{};
    for (final file in exportedFiles.values) {
      final bytes = await storage?.get(file.id);
      if (bytes == null) throw const ProjectExportMissingFilesException();
      fileBytes[file.id] = bytes;
    }

    final folderById = {for (final folder in projectFolders) folder.id: folder};
    final projectById = {
      for (final item in organization.projects) item.id: item,
    };

    String folderPath(String? folderId) {
      if (folderId == null) return strings.unsorted;
      final names = <String>[];
      var current = folderById[folderId];
      final seen = <String>{};
      while (current != null && seen.add(current.id)) {
        names.add(current.name);
        current = current.parentFolderId == null
            ? null
            : folderById[current.parentFolderId];
      }
      return names.isEmpty ? strings.unsorted : names.reversed.join(' / ');
    }

    String location(String? projectId, String? folderId) {
      if (projectId == null) return strings.inbox;
      final name = projectById[projectId]?.name ?? strings.projectRoot;
      final path = projectId == project.id
          ? folderPath(folderId)
          : _externalFolderPath(
              projectId,
              folderId,
              organization.projects,
              organization.folders,
              strings,
            );
      return path == strings.unsorted ? name : '$name / $path';
    }

    final zip = Archive();
    final filePaths = <String, String>{};
    for (final file in exportedFiles.values) {
      final path = _attachmentPath(file);
      filePaths[file.id] = path;
      zip.addFile(ArchiveFile.bytes(path, fileBytes[file.id]!));
    }

    final includedReferences = <ContentReference>{
      for (final task in exportedTasks.values)
        ContentReference(type: ContentReferenceType.task, id: task.id),
      for (final note in exportedNotes.values)
        ContentReference(type: ContentReferenceType.note, id: note.id),
      for (final draft in exportedDrafts.values)
        ContentReference(type: ContentReferenceType.note, id: draft.id),
      for (final file in exportedFiles.values)
        ContentReference(type: ContentReferenceType.file, id: file.id),
      for (final link in exportedLinks.values)
        ContentReference(type: ContentReferenceType.link, id: link.id),
      for (final event in exportedEvents.values)
        ContentReference(type: ContentReferenceType.event, id: event.id),
    };
    final html = _renderHtml(
      project: project,
      folders: _orderedProjectFolders(projectFolders)
          .where((entry) => selectedFolderIds.contains(entry.$1.id))
          .map((entry) => entry.$1)
          .toList(),
      includeUnfiled: options.includeUnfiled,
      directTasks: directTasks,
      relatedTasks: exportedTasks.values
          .where((task) => !directTasks.any((direct) => direct.id == task.id))
          .toList(),
      notes: exportedNotes.values.toList(),
      drafts: exportedDrafts.values.toList(),
      files: exportedFiles.values.toList(),
      links: exportedLinks.values.toList(),
      events: exportedEvents.values.toList(),
      projectTags: organization.tags,
      filePaths: filePaths,
      relatedByTask: relatedByTask,
      includedReferences: includedReferences,
      strings: strings,
      languageCode: languageCode,
      rightToLeft: rightToLeft,
      exportedAt: exportedAt,
      formatDate: formatDate,
      formatTime: formatTime,
      folderPath: folderPath,
      location: location,
    );
    zip.addFile(ArchiveFile.string('index.html', html));

    final bytes = Uint8List.fromList(ZipEncoder().encode(zip));
    return ProjectExportArchive(
      bytes: bytes,
      counts: {
        ProjectExportContentType.tasks: exportedTasks.length,
        ProjectExportContentType.notes:
            exportedNotes.length + exportedDrafts.length,
        ProjectExportContentType.files: exportedFiles.length,
        ProjectExportContentType.links: exportedLinks.length,
        ProjectExportContentType.events: exportedEvents.length,
      },
    );
  }

  static bool _typeEnabled(
    ContentReferenceType type,
    bool Function(ProjectExportContentType) includes,
  ) => switch (type) {
    ContentReferenceType.task => includes(ProjectExportContentType.tasks),
    ContentReferenceType.note => includes(ProjectExportContentType.notes),
    ContentReferenceType.file => includes(ProjectExportContentType.files),
    ContentReferenceType.link => includes(ProjectExportContentType.links),
    ContentReferenceType.event => includes(ProjectExportContentType.events),
  };

  static String _attachmentPath(StoredAttachment file) {
    final name = file.fileName.split(RegExp(r'[/\\]')).last;
    final safeName = name
        .replaceAll(RegExp(r'[\x00-\x1f]'), '_')
        .replaceAll('..', '_')
        .trim();
    final safeId = file.id.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return 'attachments/${safeId}_${safeName.isEmpty ? 'file' : safeName}';
  }

  static List<(ProjectFolder, int)> _orderedProjectFolders(
    List<ProjectFolder> folders,
  ) {
    final children = <String?, List<ProjectFolder>>{};
    for (final folder in folders) {
      children.putIfAbsent(folder.parentFolderId, () => []).add(folder);
    }
    for (final group in children.values) {
      group.sort((a, b) => a.order.compareTo(b.order));
    }
    final result = <(ProjectFolder, int)>[];
    final visited = <String>{};
    void visit(String? parentId, int depth) {
      for (final folder in children[parentId] ?? const <ProjectFolder>[]) {
        if (!visited.add(folder.id)) continue;
        result.add((folder, depth));
        visit(folder.id, depth + 1);
      }
    }

    visit(null, 0);
    return result;
  }

  static String _externalFolderPath(
    String projectId,
    String? folderId,
    List<Project> projects,
    List<ProjectFolder> folders,
    AppLocalizations strings,
  ) {
    if (folderId == null) return strings.unsorted;
    final folderById = {for (final folder in folders) folder.id: folder};
    final names = <String>[];
    var current = folderById[folderId];
    final seen = <String>{};
    while (current != null &&
        current.projectId == projectId &&
        seen.add(current.id)) {
      names.add(current.name);
      current = current.parentFolderId == null
          ? null
          : folderById[current.parentFolderId];
    }
    return names.isEmpty ? strings.unsorted : names.reversed.join(' / ');
  }

  static String _renderHtml({
    required Project project,
    required List<ProjectFolder> folders,
    required bool includeUnfiled,
    required List<ProjectTask> directTasks,
    required List<ProjectTask> relatedTasks,
    required List<Note> notes,
    required List<NoteDraft> drafts,
    required List<StoredAttachment> files,
    required List<SavedLink> links,
    required List<CalendarEvent> events,
    required List<ProjectTag> projectTags,
    required Map<String, String> filePaths,
    required Map<String, Set<ContentReference>> relatedByTask,
    required Set<ContentReference> includedReferences,
    required AppLocalizations strings,
    required String languageCode,
    required bool rightToLeft,
    required String exportedAt,
    required String Function(String dateKey) formatDate,
    required String Function(String timeKey) formatTime,
    required String Function(String? folderId) folderPath,
    required String Function(String? projectId, String? folderId) location,
  }) {
    final taskById = {
      for (final task in [...directTasks, ...relatedTasks]) task.id: task,
    };
    final noteById = {for (final note in notes) note.id: note};
    final draftById = {for (final draft in drafts) draft.id: draft};
    final fileById = {for (final file in files) file.id: file};
    final linkById = {for (final link in links) link.id: link};
    final eventById = {for (final event in events) event.id: event};

    String escape(String value) => const HtmlEscape().convert(value);
    String attr(String value) =>
        const HtmlEscape(HtmlEscapeMode.attribute).convert(value);
    String anchor(ContentReference reference) =>
        '${reference.type.name}-${Uri.encodeComponent(reference.id)}';
    String relativePath(String path) =>
        path.split('/').map(Uri.encodeComponent).join('/');
    String itemTitle(ContentReference reference) => switch (reference.type) {
      ContentReferenceType.task => taskById[reference.id]?.title ?? '',
      ContentReferenceType.note =>
        noteById[reference.id]?.title ??
            _firstLine(draftById[reference.id]?.content ?? ''),
      ContentReferenceType.file => fileById[reference.id]?.fileName ?? '',
      ContentReferenceType.link => linkById[reference.id]?.displayTitle ?? '',
      ContentReferenceType.event => eventById[reference.id]?.title ?? '',
    };
    String typeLabel(ContentReferenceType type) => switch (type) {
      ContentReferenceType.task => strings.tasks,
      ContentReferenceType.note => strings.notes,
      ContentReferenceType.file => strings.files,
      ContentReferenceType.link => strings.links,
      ContentReferenceType.event => strings.events,
    };
    String recurrenceText(RecurrenceRule? rule) {
      if (rule == null) return '';
      if (rule.pattern != RecurrencePattern.custom) {
        return switch (rule.pattern) {
          RecurrencePattern.daily => strings.everyDay,
          RecurrencePattern.weekdays => strings.everyWeekday,
          RecurrencePattern.weekly => strings.everyWeek,
          RecurrencePattern.monthly => strings.everyMonth,
          RecurrencePattern.yearly => strings.everyYear,
          RecurrencePattern.custom => '',
        };
      }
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

    String reminderText(List<int> offsets) {
      if (offsets.isEmpty) return '';
      return offsets
          .map((minutes) {
            if (minutes == 0) return strings.onTime;
            if (minutes == 5) return strings.fiveMinutesBefore;
            if (minutes == 15) return strings.fifteenMinutesBefore;
            if (minutes == 30) return strings.thirtyMinutesBefore;
            if (minutes == 60) return strings.oneHourBefore;
            if (minutes == 1440) return strings.oneDayBefore;
            return strings.customReminderDuration(
              minutes ~/ 1440,
              (minutes % 1440) ~/ 60,
              minutes % 60,
            );
          })
          .join(' · ');
    }

    String relatedList(ProjectTask task) {
      final references = relatedByTask[task.id]
          ?.where(includedReferences.contains)
          .toList();
      if (references == null || references.isEmpty) return '';
      references.sort((a, b) {
        final type = a.type.index.compareTo(b.type.index);
        return type != 0 ? type : itemTitle(a).compareTo(itemTitle(b));
      });
      return '<div class="related"><strong>${escape(strings.exportRelatedContent)}</strong><ul>${references.map((reference) => '<li><span>${escape(typeLabel(reference.type))}: </span><a href="#${attr(anchor(reference))}">${escape(itemTitle(reference))}</a></li>').join()}</ul></div>';
    }

    String taskStatus(TaskStatus status) => switch (status) {
      TaskStatus.toDo => strings.taskStatusToDo,
      TaskStatus.inProgress => strings.inProgress,
      TaskStatus.done => strings.taskStatusDone,
      TaskStatus.skipped => strings.taskStatusSkipped,
    };
    String taskPriority(TaskPriority priority) => switch (priority) {
      TaskPriority.none => strings.priorityNone,
      TaskPriority.low => strings.priorityLow,
      TaskPriority.medium => strings.priorityMedium,
      TaskPriority.high => strings.priorityHigh,
    };

    final directById = {for (final task in directTasks) task.id: task};
    final children = <String?, List<ProjectTask>>{};
    for (final task in directTasks) {
      final parentId = directById.containsKey(task.parentTaskId)
          ? task.parentTaskId
          : null;
      children.putIfAbsent(parentId, () => []).add(task);
    }
    for (final group in children.values) {
      group.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    String renderTask(ProjectTask task, Set<String> ancestors) {
      if (!ancestors.add(task.id)) return '';
      final due = task.dueDate == null
          ? ''
          : '<span><b>${escape(strings.dueDate)}:</b> ${escape(formatDate(task.dueDate!))}${task.dueTime == null ? '' : ' ${escape(formatTime(task.dueTime!))}'}</span>';
      final repeat = recurrenceText(task.recurrenceRule);
      final reminders = reminderText(task.reminderOffsetsMinutes);
      final taskTags = task.tagIds
          .map(
            (id) => projectTags.where((tag) => tag.id == id).firstOrNull?.name,
          )
          .whereType<String>()
          .toList();
      final details = <String>[
        '<span><b>${escape(strings.status)}:</b> ${escape(taskStatus(task.status))}</span>',
        '<span><b>${escape(strings.priority)}:</b> ${escape(taskPriority(task.priority))}</span>',
        if (due.isNotEmpty) due,
        if (repeat.isNotEmpty)
          '<span><b>${escape(strings.repeat)}:</b> ${escape(repeat)}</span>',
        if (reminders.isNotEmpty)
          '<span><b>${escape(strings.reminders)}:</b> ${escape(reminders)}</span>',
        if (taskTags.isNotEmpty)
          '<span><b>${escape(strings.tags)}:</b> ${escape(taskTags.join(' · '))}</span>',
      ];
      final description = task.description.trim().isEmpty
          ? ''
          : '<p class="body">${escape(task.description).replaceAll('\n', '<br>')}</p>';
      final nested = children[task.id] ?? const <ProjectTask>[];
      final output =
          '<article class="task" id="${attr(anchor(ContentReference(type: ContentReferenceType.task, id: task.id)))}"><h3>${escape(task.title)}</h3><div class="meta">${details.join('')}</div>$description${relatedList(task)}${nested.isEmpty ? '' : '<div class="children">${nested.map((child) => renderTask(child, Set<String>.of(ancestors))).join()}</div>'}</article>';
      return output;
    }

    String taskSection(String? folderId, String title) {
      final roots = children[null] ?? const <ProjectTask>[];
      final groupTasks = roots.where((task) => task.folderId == folderId);
      if (groupTasks.isEmpty) return '';
      return '<section class="folder-tasks"><h3>${escape(title)}</h3>${groupTasks.map((task) => renderTask(task, <String>{})).join()}</section>';
    }

    String renderNote(Note note, {bool isDraft = false}) {
      final attachmentLinks = note.attachmentIds.where(filePaths.containsKey).map((
        id,
      ) {
        final file = fileById[id]!;
        final href = relativePath(filePaths[id]!);
        return '<li><a href="${attr(href)}">${escape(file.fileName)}</a></li>';
      }).join();
      return '<article class="content-item" id="${attr(anchor(ContentReference(type: ContentReferenceType.note, id: note.id)))}"><h3>${escape(note.title.isEmpty ? strings.notes : note.title)}${isDraft ? ' <span class="badge">${escape(strings.exportDraft)}</span>' : ''}</h3><p class="location"><b>${escape(strings.exportLocation)}:</b> ${escape(location(note.projectId, note.folderId))}</p><pre>${escape(note.content)}</pre>${attachmentLinks.isEmpty ? '' : '<h4>${escape(strings.files)}</h4><ul>$attachmentLinks</ul>'}</article>';
    }

    String renderDraft(NoteDraft draft) => renderNote(
      Note(
        id: draft.id,
        projectId: draft.projectId,
        folderId: draft.folderId,
        tagIds: draft.tagIds,
        content: draft.content,
        richContent: draft.richContent,
        attachmentIds: draft.attachmentIds,
        createdAt: draft.createdAt,
        updatedAt: draft.updatedAt,
      ),
      isDraft: true,
    );

    String renderFile(StoredAttachment file) {
      final path = relativePath(filePaths[file.id]!);
      final image = file.mimeType.startsWith('image/')
          ? '<img class="preview" src="${attr(path)}" alt="${attr(file.fileName)}">'
          : '';
      return '<article class="content-item" id="${attr(anchor(ContentReference(type: ContentReferenceType.file, id: file.id)))}"><h3>${escape(file.fileName)}</h3><p class="location"><b>${escape(strings.exportLocation)}:</b> ${escape(location(file.projectId, file.folderId))}</p>$image<p><a href="${attr(path)}">${escape(strings.saveACopy)} · ${escape(file.fileName)}</a> · ${escape(file.mimeType)} · ${file.sizeBytes} B</p></article>';
    }

    String renderLink(SavedLink link) {
      final uri = Uri.tryParse(link.url);
      final safeUrl =
          uri != null && (uri.scheme == 'https' || uri.scheme == 'http')
          ? uri.toString()
          : null;
      return '<article class="content-item" id="${attr(anchor(ContentReference(type: ContentReferenceType.link, id: link.id)))}"><h3>${escape(link.displayTitle)}</h3><p class="location"><b>${escape(strings.exportLocation)}:</b> ${escape(location(link.projectId, link.folderId))}</p><p>${safeUrl == null ? escape(link.url) : '<a href="${attr(safeUrl)}" target="_blank" rel="noopener noreferrer">${escape(link.url)}</a>'}</p>${link.displayDescription == null ? '' : '<p class="body">${escape(link.displayDescription!)}</p>'}</article>';
    }

    String renderEvent(CalendarEvent event) {
      final date = event.allDay
          ? '${formatDate(event.startDate)}${event.startDate == event.endDate ? '' : ' – ${formatDate(event.endDate)}'} · ${strings.allDay}'
          : '${formatDate(event.startDate)} ${event.startTime == null ? '' : formatTime(event.startTime!)}${event.endDate == event.startDate && event.endTime != null ? ' – ${formatTime(event.endTime!)}' : ''}${event.endDate == event.startDate ? '' : ' – ${formatDate(event.endDate)} ${event.endTime == null ? '' : formatTime(event.endTime!)}'}';
      final repeat = recurrenceText(event.recurrenceRule);
      final reminders = reminderText(event.reminderOffsetsMinutes);
      final eventTags = event.tagIds
          .map(
            (id) => projectTags.where((tag) => tag.id == id).firstOrNull?.name,
          )
          .whereType<String>()
          .toList();
      final metadata = <String>[
        '<p><b>${escape(strings.schedule)}:</b> ${escape(date)}</p>',
        if (repeat.isNotEmpty)
          '<p><b>${escape(strings.repeat)}:</b> ${escape(repeat)}</p>',
        if (reminders.isNotEmpty)
          '<p><b>${escape(strings.reminders)}:</b> ${escape(reminders)}</p>',
        if (eventTags.isNotEmpty)
          '<p><b>${escape(strings.tags)}:</b> ${escape(eventTags.join(' · '))}</p>',
      ];
      return '<article class="content-item" id="${attr(anchor(ContentReference(type: ContentReferenceType.event, id: event.id)))}"><h3>${escape(event.title)}</h3><p class="location"><b>${escape(strings.exportLocation)}:</b> ${escape(location(event.projectId, event.folderId))}</p>${metadata.join()}${event.description.trim().isEmpty ? '' : '<p class="body">${escape(event.description).replaceAll('\n', '<br>')}</p>'}</article>';
    }

    String contentSection(String heading, List<String> contents) =>
        contents.isEmpty
        ? ''
        : '<section><h2>${escape(heading)}</h2>${contents.join()}</section>';

    final folderList = folders.isEmpty
        ? ''
        : '<section><h2>${escape(strings.exportFolderSelection)}</h2><ul>${folders.map((folder) => '<li>${escape(folderPath(folder.id))}</li>').join()}</ul></section>';
    final unfiledLabel = strings.exportUnfiledItems;
    final taskHtml = <String>[
      if (includeUnfiled) taskSection(null, unfiledLabel),
      for (final folder in folders)
        taskSection(folder.id, folderPath(folder.id)),
    ];
    final relatedTaskHtml = relatedTasks.map((task) {
      final metadata =
          '<span><b>${escape(strings.status)}:</b> ${escape(taskStatus(task.status))}</span><span><b>${escape(strings.priority)}:</b> ${escape(taskPriority(task.priority))}</span>';
      final due = task.dueDate == null
          ? ''
          : '<span><b>${escape(strings.dueDate)}:</b> ${escape(formatDate(task.dueDate!))}${task.dueTime == null ? '' : ' ${escape(formatTime(task.dueTime!))}'}</span>';
      final repeat = recurrenceText(task.recurrenceRule);
      final reminders = reminderText(task.reminderOffsetsMinutes);
      final taskTags = task.tagIds
          .map(
            (id) => projectTags.where((tag) => tag.id == id).firstOrNull?.name,
          )
          .whereType<String>()
          .toList();
      final extra = <String>[
        if (repeat.isNotEmpty)
          '<span><b>${escape(strings.repeat)}:</b> ${escape(repeat)}</span>',
        if (reminders.isNotEmpty)
          '<span><b>${escape(strings.reminders)}:</b> ${escape(reminders)}</span>',
        if (taskTags.isNotEmpty)
          '<span><b>${escape(strings.tags)}:</b> ${escape(taskTags.join(' · '))}</span>',
      ];
      return '<article class="task related-task" id="${attr(anchor(ContentReference(type: ContentReferenceType.task, id: task.id)))}"><h3>${escape(task.title)}</h3><p class="location"><b>${escape(strings.exportLocation)}:</b> ${escape(location(task.projectId, task.folderId))}</p><div class="meta">$metadata$due${extra.join()}</div>${task.description.trim().isEmpty ? '' : '<p class="body">${escape(task.description).replaceAll('\n', '<br>')}</p>'}</article>';
    }).toList();

    final notesHtml = <String>[
      ...notes.map(renderNote),
      ...drafts.map(renderDraft),
    ];
    final fileHtml = files.map(renderFile).toList();
    final linkHtml = links.map(renderLink).toList();
    final eventHtml = events.map(renderEvent).toList();
    final taskSectionHtml = contentSection(strings.tasks, [
      ...taskHtml.where((html) => html.isNotEmpty),
      ...relatedTaskHtml,
    ]);
    final taskOutput = directTasks.isEmpty && relatedTasks.isEmpty
        ? ''
        : taskSectionHtml;

    return '''<!doctype html>
<html lang="${attr(languageCode)}" dir="${rightToLeft ? 'rtl' : 'ltr'}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escape(project.name)} · Second Brain</title>
<style>
:root{color-scheme:light;--page:#f5f4fa;--surface:#fff;--ink:#202127;--muted:#666873;--line:#dedde5;--blue:#1688f5;--tint:#e7f2ff}*{box-sizing:border-box}body{margin:0;background:var(--page);color:var(--ink);font:16px/1.6 system-ui,-apple-system,"Segoe UI",sans-serif}main{max-width:980px;margin:0 auto;padding:24px 16px 48px}header,.card,section{background:var(--surface);border:1px solid var(--line);border-radius:20px;padding:20px;margin:14px 0}header{border-top:5px solid var(--blue)}h1,h2,h3,h4{line-height:1.3;margin:0 0 12px}h1{font-size:clamp(1.7rem,5vw,2.4rem)}h2{font-size:1.35rem;color:#245a94}h3{font-size:1.1rem}p{margin:8px 0}.muted,.location{color:var(--muted);font-size:.92rem}.meta{display:flex;flex-wrap:wrap;gap:6px 16px;color:var(--muted);font-size:.92rem}.body,pre{white-space:pre-wrap;overflow-wrap:anywhere}.task,.content-item{border-top:1px solid var(--line);padding:14px 0}.task:first-child,.content-item:first-child{border-top:0}.children{margin-inline-start:18px;border-inline-start:2px solid var(--line);padding-inline-start:14px}.related{margin-top:12px;padding:12px;background:var(--tint);border-radius:12px}.related ul{margin:6px 0 0;padding-inline-start:22px}.badge{display:inline-block;background:var(--tint);color:#245a94;border-radius:20px;padding:2px 8px;font-size:.75rem;vertical-align:middle}.preview{display:block;max-width:min(100%,560px);max-height:420px;object-fit:contain;background:var(--page);border-radius:12px;margin:12px 0}.folder-tasks{margin-block:14px}.related-task{border-inline-start:3px solid var(--blue);padding-inline-start:14px}a{color:#176fc0;overflow-wrap:anywhere}footer{color:var(--muted);font-size:.85rem;padding:16px;text-align:center}@media print{body{background:#fff}main{max-width:none;padding:0}header,.card,section{break-inside:avoid;box-shadow:none;margin:8px 0;padding:14px}a{color:inherit;text-decoration:underline}}
</style>
</head>
<body><main>
<header><h1>${escape(project.name)}</h1><p>${escape(strings.exportedOn)}: ${escape(exportedAt)}</p><p class="muted">${escape(strings.exportProjectDescription)}</p></header>
$folderList
$taskOutput
${contentSection(strings.notes, notesHtml)}
${contentSection(strings.files, fileHtml)}
${contentSection(strings.links, linkHtml)}
${contentSection(strings.events, eventHtml)}
<footer>Second Brain · ${escape(project.name)}</footer>
</main></body></html>''';
  }

  static String _firstLine(String content) => content
      .split('\n')
      .map((line) => line.trim())
      .firstWhere((line) => line.isNotEmpty, orElse: () => '');
}

extension<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (final value in this) {
      if (test(value)) return value;
    }
    return null;
  }
}
