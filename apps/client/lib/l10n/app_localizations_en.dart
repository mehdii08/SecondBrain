// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Second Brain';

  @override
  String get projectsByArea => 'Projects by Area';

  @override
  String get welcomeTitle => 'Welcome to Second Brain';

  @override
  String get welcomeDescription =>
      'A calm home for everything you\'re working on — organized into Areas and Projects.';

  @override
  String get areasInfoTitle => 'Areas';

  @override
  String get areasInfoDescription =>
      'Broad parts of your life like Work, Health, or Travel.';

  @override
  String get projectsInfoTitle => 'Projects';

  @override
  String get projectsInfoDescription =>
      'Goals that live inside an area, with their tasks, notes, and events.';

  @override
  String get createFirstArea => 'Create your first area';

  @override
  String get startByCreatingArea => 'Start by creating your first area.';

  @override
  String get projects => 'Projects';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get inbox => 'Inbox';

  @override
  String get calendar => 'Calendar';

  @override
  String get tasks => 'Tasks';

  @override
  String get notes => 'Notes';

  @override
  String get newNote => 'New Note';

  @override
  String get editNote => 'Edit Note';

  @override
  String get notePlaceholder => 'Write something...';

  @override
  String get noteTitleRequired => 'Add some text or an image before saving.';

  @override
  String get noNotesInProject => 'No notes in this project';

  @override
  String get noInboxNotes => 'No notes in your Inbox yet.';

  @override
  String get discardNoteTitle => 'Discard changes?';

  @override
  String get discardNoteMessage => 'Your note has unsaved changes.';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get discardChanges => 'Discard';

  @override
  String get noteDraft => 'Draft';

  @override
  String get photoLibrary => 'Photo Library';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get formatText => 'Format text';

  @override
  String get photoNote => 'Photo note';

  @override
  String get attachmentFailed =>
      'Could not add that image. Check that it is available and try again.';

  @override
  String get fileImportFailed =>
      'Could not add that file. Check that it is available and try again.';

  @override
  String get uploadFiles => 'Upload Files';

  @override
  String get useCamera => 'Use the camera';

  @override
  String get choosePhotos => 'Choose from your photos';

  @override
  String get deviceFiles => 'Files';

  @override
  String get pdfsAndDocuments => 'PDFs and documents';

  @override
  String get newFile => 'New File';

  @override
  String get addLink => 'Add Link';

  @override
  String get editLink => 'Edit Link';

  @override
  String get linkUrl => 'URL';

  @override
  String get pasteUrlHere => 'Paste URL here';

  @override
  String get paste => 'Paste';

  @override
  String get titleOptional => 'Title (optional)';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get linkPreviewOptional =>
      'Preview details are optional and depend on the website.';

  @override
  String get linkPreviewReady => 'Website preview details are available.';

  @override
  String get retryPreview => 'Retry preview';

  @override
  String get loading => 'Loading…';

  @override
  String get itemMoved => 'Moved';

  @override
  String get invalidLinkUrl => 'Enter a valid http or https URL.';

  @override
  String get copyUrl => 'Copy URL';

  @override
  String get linkCopied => 'URL copied';

  @override
  String get linkOpenFailed => 'Could not open this link.';

  @override
  String get linkDeleted => 'Link deleted';

  @override
  String deleteLinkConfirmation(String title) {
    return 'Delete $title?';
  }

  @override
  String get fileUnavailable => 'This file is unavailable on this device.';

  @override
  String get saveACopy => 'Save a copy';

  @override
  String get renameFile => 'Rename file';

  @override
  String get fileName => 'File name';

  @override
  String get folder => 'Folder';

  @override
  String get taskFolderInboxHint =>
      'Move this task to a project to assign a folder.';

  @override
  String taskFolderInherited(String folder) {
    return '$folder (from parent task)';
  }

  @override
  String taskFolderSeries(String folder) {
    return '$folder. Edit the entire series to change the folder.';
  }

  @override
  String get selectFolder => 'Select Folder';

  @override
  String get projectRoot => 'Project root';

  @override
  String get unsorted => 'Unsorted';

  @override
  String get straightIntoProject => 'Straight into the project';

  @override
  String get newFolder => 'New folder';

  @override
  String get manageFolders => 'Manage folders';

  @override
  String get noProjectFolders => 'No folders yet';

  @override
  String get exportProject => 'Export project';

  @override
  String get exportProjectDescription =>
      'Choose folders and content to save as an offline, readable ZIP.';

  @override
  String get exportFolderSelection => 'Folders to include';

  @override
  String get exportSelectAll => 'Select all';

  @override
  String get exportClearSelection => 'Clear selection';

  @override
  String get exportUnfiledItems => 'Unfiled items';

  @override
  String get exportTasksToInclude => 'Tasks to include';

  @override
  String get exportChooseTasksIndividually => 'Choose tasks individually';

  @override
  String get exportContentTypes => 'Content types';

  @override
  String get exportIncludeRelated =>
      'Include content related to included tasks';

  @override
  String get exportIncludeRelatedDescription =>
      'Related items are included once, even when stored elsewhere.';

  @override
  String get exportIncludeCompleted => 'Include completed and skipped tasks';

  @override
  String get exportProjectAction => 'Export ZIP';

  @override
  String get exportProjectBusy => 'Preparing export…';

  @override
  String get saveProjectExport => 'Save project export';

  @override
  String get projectExported => 'Project export saved.';

  @override
  String get projectExportFailed => 'Project export could not be saved.';

  @override
  String get projectExportMissingFiles =>
      'Some selected files are missing from local storage. No export was saved.';

  @override
  String get projectExportNoFolders => 'This project has no folders.';

  @override
  String get exportedOn => 'Exported on';

  @override
  String get exportLocation => 'Location';

  @override
  String get exportRelatedContent => 'Related content';

  @override
  String get exportDraft => 'Draft';

  @override
  String get folderName => 'Folder name';

  @override
  String get renameFolder => 'Rename folder';

  @override
  String get folderNameConflict =>
      'Enter a name that is unique in this folder level.';

  @override
  String get addSubfolder => 'Add subfolder';

  @override
  String get moveFolder => 'Move folder';

  @override
  String get deleteFolder => 'Delete folder';

  @override
  String deleteFolderMoveContents(String name) {
    return 'Delete $name? Its tasks and child folders will be moved.';
  }

  @override
  String get moveToParentFolder => 'Move contents to parent folder';

  @override
  String get moveToProjectRoot => 'Move contents to project root';

  @override
  String get folderDeleted => 'Folder deleted; its contents were moved.';

  @override
  String get folderClearedOnMove =>
      'Its folder assignment will be cleared because the destination project has different folders.';

  @override
  String get folderMoveConflict =>
      'That destination has a folder with the same name.';

  @override
  String folderTaskCount(int count) {
    return '$count tasks';
  }

  @override
  String get selectTags => 'Select Tags';

  @override
  String get tags => 'Tags';

  @override
  String get projectTags => 'Project Tags';

  @override
  String get globalTags => 'Global Tags';

  @override
  String get createProjectTag => 'Create project tag';

  @override
  String get createGlobalTag => 'Create global tag';

  @override
  String get tagName => 'Tag name';

  @override
  String get renameTag => 'Rename tag';

  @override
  String get mergeTag => 'Merge tag';

  @override
  String get deleteTag => 'Delete tag';

  @override
  String get chooseTagToMerge => 'Choose a tag to merge into';

  @override
  String get projectTagMoveExplanation =>
      'This item has tags from its current project. Choose what to do with them for the new project.';

  @override
  String get convertProjectTags => 'Convert to global tags';

  @override
  String get removeProjectTags => 'Remove project tags';

  @override
  String get tagSaveFailed =>
      'Couldn\'t save that tag. Check its name and try again.';

  @override
  String get relatedContent => 'Related Content';

  @override
  String get all => 'All';

  @override
  String get linkExisting => 'Link existing';

  @override
  String get createAndLink => 'Create and link';

  @override
  String get noRelatedItems => 'No related items yet.';

  @override
  String get searchRelatedItems => 'Search items';

  @override
  String get removeRelationship => 'Remove link';

  @override
  String get linkItems => 'Link items';

  @override
  String deleteTagConfirmation(String name) {
    return 'Delete $name? Tagged items will keep their content and lose only this tag.';
  }

  @override
  String get fileRenamed => 'File renamed';

  @override
  String get fileDeleted => 'File deleted';

  @override
  String get moreActions => 'More actions';

  @override
  String deleteFileConfirmation(String name) {
    return 'Delete $name? This removes its stored bytes and note embeds. Notes with no other content will also be deleted.';
  }

  @override
  String fileStoredLocally(String size) {
    return '$size stored locally';
  }

  @override
  String get noInboxFiles => 'No files in your Inbox yet.';

  @override
  String get noInboxLinks => 'No links in your Inbox yet.';

  @override
  String get moveToLocation => 'Move to...';

  @override
  String get move => 'Move';

  @override
  String get inboxLocation => 'Inbox';

  @override
  String get files => 'Files';

  @override
  String get links => 'Links';

  @override
  String get unsortedProjects => 'Unsorted projects';

  @override
  String newProjectInArea(String areaName) {
    return 'New project in $areaName area';
  }

  @override
  String get noProjects => 'No projects yet';

  @override
  String get createFirstProject =>
      'Create a project to organize what matters to you.';

  @override
  String get addProject => 'Add project';

  @override
  String get newProject => 'New Project';

  @override
  String get editProject => 'Edit Project';

  @override
  String get newArea => 'New Area';

  @override
  String get editArea => 'Edit Area';

  @override
  String get project => 'Project';

  @override
  String get area => 'Area';

  @override
  String get noArea => 'No area';

  @override
  String get projectName => 'Project name';

  @override
  String get areaName => 'Area name';

  @override
  String get projectTypes => 'Project types';

  @override
  String get general => 'General';

  @override
  String get trip => 'Trip';

  @override
  String get journal => 'Journal';

  @override
  String get generalDescription => 'A flexible setup for anything';

  @override
  String get tripDescription => 'Plan and remember a journey';

  @override
  String get tripDetails => 'Trip details';

  @override
  String get destination => 'Destination';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'End date';

  @override
  String get tripDateRangeInvalid =>
      'The end date must be on or after the start date.';

  @override
  String tripStartsIn(int count) {
    return 'Starts in $count days';
  }

  @override
  String get tripStartsToday => 'Starts today';

  @override
  String get tripInProgress => 'Trip is in progress';

  @override
  String get tripEnded => 'Trip ended';

  @override
  String get tripDatesNotSet => 'Add trip dates in Edit Project.';

  @override
  String get places => 'Places';

  @override
  String get addPlace => 'Add place';

  @override
  String get placeName => 'Place name';

  @override
  String get address => 'Address';

  @override
  String get mapUrl => 'Map URL';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get placeNotes => 'Notes';

  @override
  String get noPlacesYet => 'No places yet. Add a place for this trip.';

  @override
  String get invalidMapUrl => 'Enter a valid HTTP or HTTPS map URL.';

  @override
  String get invalidCoordinates =>
      'Enter both valid latitude and longitude values.';

  @override
  String get expandSection => 'Expand section';

  @override
  String get collapseSection => 'Collapse section';

  @override
  String get itinerary => 'Itinerary';

  @override
  String get addToItinerary => 'Add to itinerary';

  @override
  String get noItineraryItems =>
      'No itinerary items yet. Add tasks, events, places, or notes by travel day.';

  @override
  String get chooseItineraryItem => 'Choose an item';

  @override
  String get itineraryDate => 'Travel day';

  @override
  String get noItineraryCandidates =>
      'This Trip has no tasks, events, places, or notes to add yet.';

  @override
  String get removeFromItinerary => 'Remove from itinerary';

  @override
  String removeItineraryItemConfirmation(String item) {
    return 'Remove $item from this travel day? The original item will stay in the Trip.';
  }

  @override
  String get itineraryAlreadyAdded =>
      'This item is already on that travel day.';

  @override
  String get journalDescription => 'Write about the days that happened';

  @override
  String get schedule => 'Schedule';

  @override
  String get status => 'Status';

  @override
  String get idea => 'Idea';

  @override
  String get planned => 'Planned';

  @override
  String get inProgress => 'In Progress';

  @override
  String get completed => 'Completed';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get dueDate => 'Due Date';

  @override
  String get select => 'Select';

  @override
  String get appearance => 'Appearance';

  @override
  String get icon => 'Icon';

  @override
  String get color => 'Color';

  @override
  String get shade => 'Shade';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deleteArea => 'Delete area';

  @override
  String get deleteAreaMessage =>
      'Projects in this area will become independent.';

  @override
  String get edit => 'Edit';

  @override
  String get moveToArea => 'Move to area';

  @override
  String get archive => 'Archive';

  @override
  String get restore => 'Restore';

  @override
  String get archivedProjects => 'Archived projects';

  @override
  String get noArchivedProjects => 'No archived projects';

  @override
  String get projectDeleteConfirmTitle => 'Permanently delete project?';

  @override
  String projectDeleteConfirmMessage(
    String projectName,
    int taskCount,
    int noteCount,
    int fileCount,
    int linkCount,
    int eventCount,
    int placeCount,
  ) {
    return 'This permanently deletes “$projectName” and its content. Tasks: $taskCount; notes and drafts: $noteCount; files: $fileCount; links: $linkCount; events: $eventCount; places: $placeCount. Related items outside this project will remain, but their links to it will be removed. This cannot be undone.';
  }

  @override
  String get projectDeleteBackupFirst => 'Back up first';

  @override
  String get projectDeletePermanently => 'Delete permanently';

  @override
  String get projectDeletedFileCleanupFailed =>
      'The project was deleted, but some local file data could not be removed.';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get noTasks => 'No tasks yet';

  @override
  String get noTasksInProject => 'No tasks in this project';

  @override
  String get noUnsortedTasks => 'No tasks outside folders';

  @override
  String get noTasksInFolder => 'No tasks in this folder';

  @override
  String get noInboxTasks => 'No tasks in your Inbox yet.';

  @override
  String get noFilesInProject => 'No files in this project';

  @override
  String get noLinksInProject => 'No links in this project';

  @override
  String get newTask => 'New Task';

  @override
  String get createAndAddDetails => 'Create & add details';

  @override
  String get sortTasks => 'Sort tasks';

  @override
  String get taskTitleHint => 'What needs to be done?';

  @override
  String get newEvent => 'New Event';

  @override
  String get events => 'Events';

  @override
  String get dayView => 'Day';

  @override
  String get threeDayView => '3-Day';

  @override
  String get weekView => 'Week';

  @override
  String get monthView => 'Month';

  @override
  String get goToNow => 'Go to now';

  @override
  String get calendarView => 'Calendar view';

  @override
  String get eventTitleHint => 'What\'s happening?';

  @override
  String get eventDescriptionHint => 'Add a description...';

  @override
  String get allDay => 'All Day';

  @override
  String get starts => 'Starts';

  @override
  String get ends => 'Ends';

  @override
  String get eventEndBeforeStart => 'The event must end after it starts.';

  @override
  String get chooseProject => 'Choose project';

  @override
  String get eventSaved => 'Event saved';

  @override
  String get selectEventDate => 'Select date';

  @override
  String get taskDescriptionHint => 'Add a description...';

  @override
  String get taskStatusToDo => 'To Do';

  @override
  String get taskStatusDone => 'Done';

  @override
  String get taskStatusSkipped => 'Skipped';

  @override
  String get priority => 'Priority';

  @override
  String get priorityNone => 'No Priority';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get taskDate => 'Date';

  @override
  String get taskTime => 'Time';

  @override
  String get clearDate => 'Clear date';

  @override
  String get repeat => 'Repeat';

  @override
  String get editRepeatScope => 'Edit repeating item';

  @override
  String get deleteRepeatScope => 'Delete repeating item';

  @override
  String get thisOccurrence => 'This occurrence';

  @override
  String get thisOccurrenceDescription =>
      'Only the occurrence you opened is affected.';

  @override
  String get entireSeries => 'Entire series';

  @override
  String get entireSeriesDescription =>
      'Apply the action to the repeating series.';

  @override
  String get occurrenceDateTitleOnly =>
      'You can change this occurrence\'s title and date. Its time and other details come from the series.';

  @override
  String deleteItemConfirmation(String title) {
    return 'Delete $title?';
  }

  @override
  String deleteOccurrenceConfirmation(String title) {
    return 'Delete this occurrence of $title?';
  }

  @override
  String deleteSeriesConfirmation(String title) {
    return 'Delete the entire repeating series for $title?';
  }

  @override
  String get itemDeleted => 'Deleted';

  @override
  String get never => 'Never';

  @override
  String get everyDay => 'Every day';

  @override
  String get everyWeekday => 'Every weekday';

  @override
  String get everyWeek => 'Every week';

  @override
  String get everyMonth => 'Every month';

  @override
  String get everyYear => 'Every year';

  @override
  String get customRepeat => 'Custom';

  @override
  String get repeatType => 'Repeat Type';

  @override
  String get frequency => 'Frequency';

  @override
  String get every => 'Every';

  @override
  String get unit => 'Unit';

  @override
  String get day => 'Day';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get byDueDates => 'By Due Dates';

  @override
  String get byCompletionDate => 'By Completion Date';

  @override
  String get invalidRepeat => 'Enter an interval from 1 to 9999.';

  @override
  String repeatEveryDays(int count) {
    return 'Every $count days';
  }

  @override
  String repeatEveryWeeks(int count) {
    return 'Every $count weeks';
  }

  @override
  String repeatEveryMonths(int count) {
    return 'Every $count months';
  }

  @override
  String repeatEveryYears(int count) {
    return 'Every $count years';
  }

  @override
  String get undo => 'Undo';

  @override
  String get subtasks => 'Sub-tasks';

  @override
  String get noSubtasks => 'No sub-tasks yet';

  @override
  String get addSubtask => 'Add sub-task';

  @override
  String get captureFirst => 'Capture first, organize later.';

  @override
  String get inboxTaskDescription => 'To-dos and reminders';

  @override
  String get inboxNoteDescription => 'Ideas and thoughts';

  @override
  String get inboxFileDescription => 'PDFs, photos, docs';

  @override
  String get inboxLinkDescription => 'Articles and websites';

  @override
  String get inboxEventDescription => 'Plans and appointments';

  @override
  String get noInboxEvents => 'No events in your Inbox yet.';

  @override
  String get inboxEmptyMessage =>
      'Nothing here yet. Everything you capture waits in the Inbox until you move it into a project.';

  @override
  String get moveToProject => 'Move to Project';

  @override
  String moveItemConfirm(int count, String project) {
    return 'Move $count item to $project?';
  }

  @override
  String get inboxTasks => 'Tasks';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get overdue => 'Overdue';

  @override
  String get noDate => 'No date';

  @override
  String get allProjects => 'All projects';

  @override
  String get allAreas => 'All areas';

  @override
  String get allTypes => 'All types';

  @override
  String get allStatuses => 'All statuses';

  @override
  String get activeTasks => 'Active tasks';

  @override
  String get calendarFilters => 'Calendar filters';

  @override
  String get apply => 'Apply';

  @override
  String get anyPriority => 'Any priority';

  @override
  String get search => 'Search';

  @override
  String get searchTasks => 'Search tasks';

  @override
  String get noMatchingTasks => 'No tasks match these filters.';

  @override
  String get noMatchingUpcoming => 'No items match these filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noNotes => 'No notes yet';

  @override
  String get noFiles => 'No files yet';

  @override
  String get noLinks => 'No links yet';

  @override
  String get noUpcoming => 'Nothing upcoming yet';

  @override
  String get noInboxItems => 'Nothing in your Inbox yet';

  @override
  String get noCalendarItems => 'No scheduled items yet';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get reminders => 'Reminders';

  @override
  String reminderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders',
      one: '1 reminder',
    );
    return '$_temp0';
  }

  @override
  String get onTime => 'On time';

  @override
  String get fiveMinutesBefore => '5 min before';

  @override
  String get fifteenMinutesBefore => '15 min before';

  @override
  String get thirtyMinutesBefore => '30 min before';

  @override
  String get oneHourBefore => '1 hour before';

  @override
  String get oneDayBefore => '1 day before';

  @override
  String get customReminder => 'Custom...';

  @override
  String customReminderDuration(int days, int hours, int minutes) {
    return '$days d $hours h $minutes min before';
  }

  @override
  String reminderDaysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# days',
      one: '# day',
    );
    return '$_temp0';
  }

  @override
  String reminderHoursUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# hours',
      one: '# hour',
    );
    return '$_temp0';
  }

  @override
  String reminderMinutesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# minutes',
      one: '# minute',
    );
    return '$_temp0';
  }

  @override
  String reminderBefore(String duration) {
    return '$duration before';
  }

  @override
  String get days => 'Days';

  @override
  String get hours => 'Hours';

  @override
  String get minutes => 'Minutes';

  @override
  String get none => 'None';

  @override
  String get reminderPermissionTitle => 'Allow reminder notifications';

  @override
  String get reminderPermissionExplanation =>
      'Second Brain uses notifications and Android alarm access to alert you about scheduled tasks and events at the right time, including when the app is closed. You can still save reminders if you do not allow them.';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get notNow => 'Not now';

  @override
  String get reminderPermissionDenied =>
      'Your reminder is saved, but alerts are disabled. Allow notifications in system settings.';

  @override
  String get exactAlarmPermissionDenied =>
      'Notifications are allowed, but Android\'s Alarms & reminders access is off. Enable it so alerts can arrive on time.';

  @override
  String get reminderNotificationsUnavailable =>
      'This platform cannot send background notifications. Reminders can appear while the app is open.';

  @override
  String get webBackgroundAlertsUnavailable =>
      'Browsers cannot schedule background notifications. This reminder can alert only while Second Brain stays open.';

  @override
  String get notificationSettings => 'Notification settings';

  @override
  String get browserNotificationSettingsHint =>
      'Open this website\'s permissions from your browser\'s address bar or site settings, allow notifications, then reload Second Brain.';

  @override
  String reminderDue(String title) {
    return 'Reminder: $title';
  }

  @override
  String get open => 'Open';

  @override
  String get ok => 'OK';

  @override
  String get add => 'Add';

  @override
  String get addMenuTask => 'Task';

  @override
  String get addMenuNote => 'Note';

  @override
  String get addMenuFile => 'File';

  @override
  String get addMenuLink => 'Link';

  @override
  String get addMenuEvent => 'Event';

  @override
  String get systemLanguage => 'System language';

  @override
  String get english => 'English';

  @override
  String get persian => 'Persian';

  @override
  String get saveFailed => 'Could not save. Please try again.';

  @override
  String get loadFailed => 'Could not load local data.';

  @override
  String get nameRequired => 'Enter a name.';

  @override
  String get confirm => 'Confirm';

  @override
  String projectCount(int count) {
    return '$count projects';
  }

  @override
  String get library => 'Library';

  @override
  String get searchLibrary => 'Search notes, files, links, tags, or projects';

  @override
  String get libraryFilters => 'Library filters';

  @override
  String get includeArchived => 'Include archived projects';

  @override
  String get noLibraryResults => 'No items match these filters.';

  @override
  String get back => 'Back';

  @override
  String get sortBy => 'Sort by';

  @override
  String get recentlyUpdated => 'Recently updated';

  @override
  String get nameAscending => 'Name A–Z';

  @override
  String get largestFirst => 'Largest first';

  @override
  String get localData => 'Data';

  @override
  String get calendarDisplay => 'Calendar display';

  @override
  String get gregorianCalendar => 'Gregorian';

  @override
  String get showGregorianDates => 'Show Gregorian dates';

  @override
  String get hideGregorianDates => 'Hide Gregorian dates';

  @override
  String get jalaliCalendar => 'Jalali';

  @override
  String get appearanceAccessibility => 'Appearance & accessibility';

  @override
  String get theme => 'Theme';

  @override
  String get systemTheme => 'Use device setting';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get textSize => 'Text size';

  @override
  String get standardTextSize => 'Standard';

  @override
  String get largeTextSize => 'Large';

  @override
  String get largestTextSize => 'Largest';

  @override
  String get backupAndRestore => 'Backup and restore';

  @override
  String get backupRestoreDescription =>
      'Export your local workspace or restore a saved backup.';

  @override
  String get exportBackup => 'Export backup';

  @override
  String get exportBackupDescription =>
      'Save a versioned copy of your records and original files.';

  @override
  String get restoreBackup => 'Restore from backup';

  @override
  String get restoreBackupDescription =>
      'Validate a backup before replacing this local workspace.';

  @override
  String get backupEncryptionNotice =>
      'Backups are not encrypted. Anyone with the file can read its contents. Store it somewhere private.';

  @override
  String get latestBackup => 'Latest successful backup';

  @override
  String get backupDate => 'Backup date';

  @override
  String get backupFormatVersion => 'Format version';

  @override
  String get backupFileSize => 'Backup file size';

  @override
  String get backupOriginalFileBytes => 'Original file bytes';

  @override
  String get backupAreas => 'Areas';

  @override
  String get backupProjects => 'Projects';

  @override
  String get backupFolders => 'Folders';

  @override
  String get backupTags => 'Tags';

  @override
  String get backupTasks => 'Tasks';

  @override
  String get backupNotes => 'Notes';

  @override
  String get backupDrafts => 'Note drafts';

  @override
  String get backupFiles => 'Files';

  @override
  String get backupLinks => 'Links';

  @override
  String get backupEvents => 'Events';

  @override
  String get backupOccurrences => 'Repeat history';

  @override
  String get backupRelationships => 'Related-item links';

  @override
  String get saveBackup => 'Save backup';

  @override
  String get chooseBackupFile => 'Choose a backup file';

  @override
  String get replaceLocalData => 'Replace local data';

  @override
  String get replaceDataWarning =>
      'This replaces all records on this device. A separate safety copy will be saved first.';

  @override
  String get saveSafetyCopy => 'Save safety copy';

  @override
  String get safetyCopyCanceled =>
      'Restore canceled because the safety copy was not saved.';

  @override
  String get invalidBackupFile =>
      'This backup could not be validated. No local data was changed.';

  @override
  String get backupExported => 'Backup saved successfully.';

  @override
  String get backupRestored => 'Workspace restored successfully.';

  @override
  String get backupFailed =>
      'The backup operation could not be completed. If restore was interrupted, the previous workspace will be recovered when the app next opens.';
}
