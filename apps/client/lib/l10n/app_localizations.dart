// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Second Brain'**
  String get appName;

  /// No description provided for @projectsByArea.
  ///
  /// In en, this message translates to:
  /// **'Projects by Area'**
  String get projectsByArea;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Second Brain'**
  String get welcomeTitle;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'A calm home for everything you\'re working on — organized into Areas and Projects.'**
  String get welcomeDescription;

  /// No description provided for @areasInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Areas'**
  String get areasInfoTitle;

  /// No description provided for @areasInfoDescription.
  ///
  /// In en, this message translates to:
  /// **'Broad parts of your life like Work, Health, or Travel.'**
  String get areasInfoDescription;

  /// No description provided for @projectsInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsInfoTitle;

  /// No description provided for @projectsInfoDescription.
  ///
  /// In en, this message translates to:
  /// **'Goals that live inside an area, with their tasks, notes, and events.'**
  String get projectsInfoDescription;

  /// No description provided for @createFirstArea.
  ///
  /// In en, this message translates to:
  /// **'Create your first area'**
  String get createFirstArea;

  /// No description provided for @startByCreatingArea.
  ///
  /// In en, this message translates to:
  /// **'Start by creating your first area.'**
  String get startByCreatingArea;

  /// No description provided for @projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projects;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @inbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inbox;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @newNote.
  ///
  /// In en, this message translates to:
  /// **'New Note'**
  String get newNote;

  /// No description provided for @editNote.
  ///
  /// In en, this message translates to:
  /// **'Edit Note'**
  String get editNote;

  /// No description provided for @notePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write something...'**
  String get notePlaceholder;

  /// No description provided for @noteTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Add some text or an image before saving.'**
  String get noteTitleRequired;

  /// No description provided for @noNotesInProject.
  ///
  /// In en, this message translates to:
  /// **'No notes in this project'**
  String get noNotesInProject;

  /// No description provided for @noInboxNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes in your Inbox yet.'**
  String get noInboxNotes;

  /// No description provided for @discardNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardNoteTitle;

  /// No description provided for @discardNoteMessage.
  ///
  /// In en, this message translates to:
  /// **'Your note has unsaved changes.'**
  String get discardNoteMessage;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardChanges;

  /// No description provided for @noteDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get noteDraft;

  /// No description provided for @photoLibrary.
  ///
  /// In en, this message translates to:
  /// **'Photo Library'**
  String get photoLibrary;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @formatText.
  ///
  /// In en, this message translates to:
  /// **'Format text'**
  String get formatText;

  /// No description provided for @photoNote.
  ///
  /// In en, this message translates to:
  /// **'Photo note'**
  String get photoNote;

  /// No description provided for @attachmentFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add that image. Check that it is available and try again.'**
  String get attachmentFailed;

  /// No description provided for @fileImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add that file. Check that it is available and try again.'**
  String get fileImportFailed;

  /// No description provided for @uploadFiles.
  ///
  /// In en, this message translates to:
  /// **'Upload Files'**
  String get uploadFiles;

  /// No description provided for @useCamera.
  ///
  /// In en, this message translates to:
  /// **'Use the camera'**
  String get useCamera;

  /// No description provided for @choosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose from your photos'**
  String get choosePhotos;

  /// No description provided for @deviceFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get deviceFiles;

  /// No description provided for @pdfsAndDocuments.
  ///
  /// In en, this message translates to:
  /// **'PDFs and documents'**
  String get pdfsAndDocuments;

  /// No description provided for @newFile.
  ///
  /// In en, this message translates to:
  /// **'New File'**
  String get newFile;

  /// No description provided for @addLink.
  ///
  /// In en, this message translates to:
  /// **'Add Link'**
  String get addLink;

  /// No description provided for @editLink.
  ///
  /// In en, this message translates to:
  /// **'Edit Link'**
  String get editLink;

  /// No description provided for @linkUrl.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get linkUrl;

  /// No description provided for @pasteUrlHere.
  ///
  /// In en, this message translates to:
  /// **'Paste URL here'**
  String get pasteUrlHere;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @titleOptional.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get titleOptional;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @linkPreviewOptional.
  ///
  /// In en, this message translates to:
  /// **'Preview details are optional and depend on the website.'**
  String get linkPreviewOptional;

  /// No description provided for @linkPreviewReady.
  ///
  /// In en, this message translates to:
  /// **'Website preview details are available.'**
  String get linkPreviewReady;

  /// No description provided for @retryPreview.
  ///
  /// In en, this message translates to:
  /// **'Retry preview'**
  String get retryPreview;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @itemMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved'**
  String get itemMoved;

  /// No description provided for @invalidLinkUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid http or https URL.'**
  String get invalidLinkUrl;

  /// No description provided for @copyUrl.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get copyUrl;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'URL copied'**
  String get linkCopied;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this link.'**
  String get linkOpenFailed;

  /// No description provided for @linkDeleted.
  ///
  /// In en, this message translates to:
  /// **'Link deleted'**
  String get linkDeleted;

  /// No description provided for @deleteLinkConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete {title}?'**
  String deleteLinkConfirmation(String title);

  /// No description provided for @fileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This file is unavailable on this device.'**
  String get fileUnavailable;

  /// No description provided for @saveACopy.
  ///
  /// In en, this message translates to:
  /// **'Save a copy'**
  String get saveACopy;

  /// No description provided for @renameFile.
  ///
  /// In en, this message translates to:
  /// **'Rename file'**
  String get renameFile;

  /// No description provided for @fileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get fileName;

  /// No description provided for @folder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get folder;

  /// No description provided for @taskFolderInboxHint.
  ///
  /// In en, this message translates to:
  /// **'Move this task to a project to assign a folder.'**
  String get taskFolderInboxHint;

  /// No description provided for @taskFolderInherited.
  ///
  /// In en, this message translates to:
  /// **'{folder} (from parent task)'**
  String taskFolderInherited(String folder);

  /// No description provided for @taskFolderSeries.
  ///
  /// In en, this message translates to:
  /// **'{folder}. Edit the entire series to change the folder.'**
  String taskFolderSeries(String folder);

  /// No description provided for @selectFolder.
  ///
  /// In en, this message translates to:
  /// **'Select Folder'**
  String get selectFolder;

  /// No description provided for @projectRoot.
  ///
  /// In en, this message translates to:
  /// **'Project root'**
  String get projectRoot;

  /// No description provided for @unsorted.
  ///
  /// In en, this message translates to:
  /// **'Unsorted'**
  String get unsorted;

  /// No description provided for @straightIntoProject.
  ///
  /// In en, this message translates to:
  /// **'Straight into the project'**
  String get straightIntoProject;

  /// No description provided for @newFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get newFolder;

  /// No description provided for @manageFolders.
  ///
  /// In en, this message translates to:
  /// **'Manage folders'**
  String get manageFolders;

  /// No description provided for @noProjectFolders.
  ///
  /// In en, this message translates to:
  /// **'No folders yet'**
  String get noProjectFolders;

  /// No description provided for @exportProject.
  ///
  /// In en, this message translates to:
  /// **'Export project'**
  String get exportProject;

  /// No description provided for @exportProjectDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose folders and content to save as an offline, readable ZIP.'**
  String get exportProjectDescription;

  /// No description provided for @exportFolderSelection.
  ///
  /// In en, this message translates to:
  /// **'Folders to include'**
  String get exportFolderSelection;

  /// No description provided for @exportSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get exportSelectAll;

  /// No description provided for @exportClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get exportClearSelection;

  /// No description provided for @exportUnfiledItems.
  ///
  /// In en, this message translates to:
  /// **'Unfiled items'**
  String get exportUnfiledItems;

  /// No description provided for @exportTasksToInclude.
  ///
  /// In en, this message translates to:
  /// **'Tasks to include'**
  String get exportTasksToInclude;

  /// No description provided for @exportChooseTasksIndividually.
  ///
  /// In en, this message translates to:
  /// **'Choose tasks individually'**
  String get exportChooseTasksIndividually;

  /// No description provided for @exportContentTypes.
  ///
  /// In en, this message translates to:
  /// **'Content types'**
  String get exportContentTypes;

  /// No description provided for @exportIncludeRelated.
  ///
  /// In en, this message translates to:
  /// **'Include content related to included tasks'**
  String get exportIncludeRelated;

  /// No description provided for @exportIncludeRelatedDescription.
  ///
  /// In en, this message translates to:
  /// **'Related items are included once, even when stored elsewhere.'**
  String get exportIncludeRelatedDescription;

  /// No description provided for @exportIncludeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Include completed and skipped tasks'**
  String get exportIncludeCompleted;

  /// No description provided for @exportProjectAction.
  ///
  /// In en, this message translates to:
  /// **'Export ZIP'**
  String get exportProjectAction;

  /// No description provided for @exportProjectBusy.
  ///
  /// In en, this message translates to:
  /// **'Preparing export…'**
  String get exportProjectBusy;

  /// No description provided for @saveProjectExport.
  ///
  /// In en, this message translates to:
  /// **'Save project export'**
  String get saveProjectExport;

  /// No description provided for @projectExported.
  ///
  /// In en, this message translates to:
  /// **'Project export saved.'**
  String get projectExported;

  /// No description provided for @projectExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Project export could not be saved.'**
  String get projectExportFailed;

  /// No description provided for @projectExportMissingFiles.
  ///
  /// In en, this message translates to:
  /// **'Some selected files are missing from local storage. No export was saved.'**
  String get projectExportMissingFiles;

  /// No description provided for @projectExportNoFolders.
  ///
  /// In en, this message translates to:
  /// **'This project has no folders.'**
  String get projectExportNoFolders;

  /// No description provided for @exportedOn.
  ///
  /// In en, this message translates to:
  /// **'Exported on'**
  String get exportedOn;

  /// No description provided for @exportLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get exportLocation;

  /// No description provided for @exportRelatedContent.
  ///
  /// In en, this message translates to:
  /// **'Related content'**
  String get exportRelatedContent;

  /// No description provided for @exportDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get exportDraft;

  /// No description provided for @folderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderName;

  /// No description provided for @renameFolder.
  ///
  /// In en, this message translates to:
  /// **'Rename folder'**
  String get renameFolder;

  /// No description provided for @folderNameConflict.
  ///
  /// In en, this message translates to:
  /// **'Enter a name that is unique in this folder level.'**
  String get folderNameConflict;

  /// No description provided for @addSubfolder.
  ///
  /// In en, this message translates to:
  /// **'Add subfolder'**
  String get addSubfolder;

  /// No description provided for @moveFolder.
  ///
  /// In en, this message translates to:
  /// **'Move folder'**
  String get moveFolder;

  /// No description provided for @deleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Delete folder'**
  String get deleteFolder;

  /// No description provided for @deleteFolderMoveContents.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? Its tasks and child folders will be moved.'**
  String deleteFolderMoveContents(String name);

  /// No description provided for @moveToParentFolder.
  ///
  /// In en, this message translates to:
  /// **'Move contents to parent folder'**
  String get moveToParentFolder;

  /// No description provided for @moveToProjectRoot.
  ///
  /// In en, this message translates to:
  /// **'Move contents to project root'**
  String get moveToProjectRoot;

  /// No description provided for @folderDeleted.
  ///
  /// In en, this message translates to:
  /// **'Folder deleted; its contents were moved.'**
  String get folderDeleted;

  /// No description provided for @folderClearedOnMove.
  ///
  /// In en, this message translates to:
  /// **'Its folder assignment will be cleared because the destination project has different folders.'**
  String get folderClearedOnMove;

  /// No description provided for @folderMoveConflict.
  ///
  /// In en, this message translates to:
  /// **'That destination has a folder with the same name.'**
  String get folderMoveConflict;

  /// No description provided for @folderTaskCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tasks'**
  String folderTaskCount(int count);

  /// No description provided for @selectTags.
  ///
  /// In en, this message translates to:
  /// **'Select Tags'**
  String get selectTags;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @projectTags.
  ///
  /// In en, this message translates to:
  /// **'Project Tags'**
  String get projectTags;

  /// No description provided for @globalTags.
  ///
  /// In en, this message translates to:
  /// **'Global Tags'**
  String get globalTags;

  /// No description provided for @createProjectTag.
  ///
  /// In en, this message translates to:
  /// **'Create project tag'**
  String get createProjectTag;

  /// No description provided for @createGlobalTag.
  ///
  /// In en, this message translates to:
  /// **'Create global tag'**
  String get createGlobalTag;

  /// No description provided for @tagName.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagName;

  /// No description provided for @renameTag.
  ///
  /// In en, this message translates to:
  /// **'Rename tag'**
  String get renameTag;

  /// No description provided for @mergeTag.
  ///
  /// In en, this message translates to:
  /// **'Merge tag'**
  String get mergeTag;

  /// No description provided for @deleteTag.
  ///
  /// In en, this message translates to:
  /// **'Delete tag'**
  String get deleteTag;

  /// No description provided for @chooseTagToMerge.
  ///
  /// In en, this message translates to:
  /// **'Choose a tag to merge into'**
  String get chooseTagToMerge;

  /// No description provided for @projectTagMoveExplanation.
  ///
  /// In en, this message translates to:
  /// **'This item has tags from its current project. Choose what to do with them for the new project.'**
  String get projectTagMoveExplanation;

  /// No description provided for @convertProjectTags.
  ///
  /// In en, this message translates to:
  /// **'Convert to global tags'**
  String get convertProjectTags;

  /// No description provided for @removeProjectTags.
  ///
  /// In en, this message translates to:
  /// **'Remove project tags'**
  String get removeProjectTags;

  /// No description provided for @tagSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that tag. Check its name and try again.'**
  String get tagSaveFailed;

  /// No description provided for @relatedContent.
  ///
  /// In en, this message translates to:
  /// **'Related Content'**
  String get relatedContent;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @linkExisting.
  ///
  /// In en, this message translates to:
  /// **'Link existing'**
  String get linkExisting;

  /// No description provided for @createAndLink.
  ///
  /// In en, this message translates to:
  /// **'Create and link'**
  String get createAndLink;

  /// No description provided for @noRelatedItems.
  ///
  /// In en, this message translates to:
  /// **'No related items yet.'**
  String get noRelatedItems;

  /// No description provided for @searchRelatedItems.
  ///
  /// In en, this message translates to:
  /// **'Search items'**
  String get searchRelatedItems;

  /// No description provided for @removeRelationship.
  ///
  /// In en, this message translates to:
  /// **'Remove link'**
  String get removeRelationship;

  /// No description provided for @linkItems.
  ///
  /// In en, this message translates to:
  /// **'Link items'**
  String get linkItems;

  /// No description provided for @deleteTagConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? Tagged items will keep their content and lose only this tag.'**
  String deleteTagConfirmation(String name);

  /// No description provided for @fileRenamed.
  ///
  /// In en, this message translates to:
  /// **'File renamed'**
  String get fileRenamed;

  /// No description provided for @fileDeleted.
  ///
  /// In en, this message translates to:
  /// **'File deleted'**
  String get fileDeleted;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @deleteFileConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? This removes its stored bytes and note embeds. Notes with no other content will also be deleted.'**
  String deleteFileConfirmation(String name);

  /// No description provided for @fileStoredLocally.
  ///
  /// In en, this message translates to:
  /// **'{size} stored locally'**
  String fileStoredLocally(String size);

  /// No description provided for @noInboxFiles.
  ///
  /// In en, this message translates to:
  /// **'No files in your Inbox yet.'**
  String get noInboxFiles;

  /// No description provided for @noInboxLinks.
  ///
  /// In en, this message translates to:
  /// **'No links in your Inbox yet.'**
  String get noInboxLinks;

  /// No description provided for @moveToLocation.
  ///
  /// In en, this message translates to:
  /// **'Move to...'**
  String get moveToLocation;

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// No description provided for @inboxLocation.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inboxLocation;

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// No description provided for @links.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get links;

  /// No description provided for @unsortedProjects.
  ///
  /// In en, this message translates to:
  /// **'Unsorted projects'**
  String get unsortedProjects;

  /// No description provided for @newProjectInArea.
  ///
  /// In en, this message translates to:
  /// **'New project in {areaName} area'**
  String newProjectInArea(String areaName);

  /// No description provided for @noProjects.
  ///
  /// In en, this message translates to:
  /// **'No projects yet'**
  String get noProjects;

  /// No description provided for @createFirstProject.
  ///
  /// In en, this message translates to:
  /// **'Create a project to organize what matters to you.'**
  String get createFirstProject;

  /// No description provided for @addProject.
  ///
  /// In en, this message translates to:
  /// **'Add project'**
  String get addProject;

  /// No description provided for @newProject.
  ///
  /// In en, this message translates to:
  /// **'New Project'**
  String get newProject;

  /// No description provided for @editProject.
  ///
  /// In en, this message translates to:
  /// **'Edit Project'**
  String get editProject;

  /// No description provided for @newArea.
  ///
  /// In en, this message translates to:
  /// **'New Area'**
  String get newArea;

  /// No description provided for @editArea.
  ///
  /// In en, this message translates to:
  /// **'Edit Area'**
  String get editArea;

  /// No description provided for @project.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get project;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @noArea.
  ///
  /// In en, this message translates to:
  /// **'No area'**
  String get noArea;

  /// No description provided for @projectName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectName;

  /// No description provided for @areaName.
  ///
  /// In en, this message translates to:
  /// **'Area name'**
  String get areaName;

  /// No description provided for @projectTypes.
  ///
  /// In en, this message translates to:
  /// **'Project types'**
  String get projectTypes;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @trip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get trip;

  /// No description provided for @journal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get journal;

  /// No description provided for @generalDescription.
  ///
  /// In en, this message translates to:
  /// **'A flexible setup for anything'**
  String get generalDescription;

  /// No description provided for @tripDescription.
  ///
  /// In en, this message translates to:
  /// **'Plan and remember a journey'**
  String get tripDescription;

  /// No description provided for @tripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip details'**
  String get tripDetails;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @tripDateRangeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The end date must be on or after the start date.'**
  String get tripDateRangeInvalid;

  /// No description provided for @tripStartsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in {count} days'**
  String tripStartsIn(int count);

  /// No description provided for @tripStartsToday.
  ///
  /// In en, this message translates to:
  /// **'Starts today'**
  String get tripStartsToday;

  /// No description provided for @tripInProgress.
  ///
  /// In en, this message translates to:
  /// **'Trip is in progress'**
  String get tripInProgress;

  /// No description provided for @tripEnded.
  ///
  /// In en, this message translates to:
  /// **'Trip ended'**
  String get tripEnded;

  /// No description provided for @tripDatesNotSet.
  ///
  /// In en, this message translates to:
  /// **'Add trip dates in Edit Project.'**
  String get tripDatesNotSet;

  /// No description provided for @places.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get places;

  /// No description provided for @addPlace.
  ///
  /// In en, this message translates to:
  /// **'Add place'**
  String get addPlace;

  /// No description provided for @placeName.
  ///
  /// In en, this message translates to:
  /// **'Place name'**
  String get placeName;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @mapUrl.
  ///
  /// In en, this message translates to:
  /// **'Map URL'**
  String get mapUrl;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @placeNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get placeNotes;

  /// No description provided for @noPlacesYet.
  ///
  /// In en, this message translates to:
  /// **'No places yet. Add a place for this trip.'**
  String get noPlacesYet;

  /// No description provided for @invalidMapUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid HTTP or HTTPS map URL.'**
  String get invalidMapUrl;

  /// No description provided for @invalidCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Enter both valid latitude and longitude values.'**
  String get invalidCoordinates;

  /// No description provided for @expandSection.
  ///
  /// In en, this message translates to:
  /// **'Expand section'**
  String get expandSection;

  /// No description provided for @collapseSection.
  ///
  /// In en, this message translates to:
  /// **'Collapse section'**
  String get collapseSection;

  /// No description provided for @itinerary.
  ///
  /// In en, this message translates to:
  /// **'Itinerary'**
  String get itinerary;

  /// No description provided for @addToItinerary.
  ///
  /// In en, this message translates to:
  /// **'Add to itinerary'**
  String get addToItinerary;

  /// No description provided for @noItineraryItems.
  ///
  /// In en, this message translates to:
  /// **'No itinerary items yet. Add tasks, events, places, or notes by travel day.'**
  String get noItineraryItems;

  /// No description provided for @chooseItineraryItem.
  ///
  /// In en, this message translates to:
  /// **'Choose an item'**
  String get chooseItineraryItem;

  /// No description provided for @itineraryDate.
  ///
  /// In en, this message translates to:
  /// **'Travel day'**
  String get itineraryDate;

  /// No description provided for @noItineraryCandidates.
  ///
  /// In en, this message translates to:
  /// **'This Trip has no tasks, events, places, or notes to add yet.'**
  String get noItineraryCandidates;

  /// No description provided for @removeFromItinerary.
  ///
  /// In en, this message translates to:
  /// **'Remove from itinerary'**
  String get removeFromItinerary;

  /// No description provided for @removeItineraryItemConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Remove {item} from this travel day? The original item will stay in the Trip.'**
  String removeItineraryItemConfirmation(String item);

  /// No description provided for @itineraryAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'This item is already on that travel day.'**
  String get itineraryAlreadyAdded;

  /// No description provided for @journalDescription.
  ///
  /// In en, this message translates to:
  /// **'Write about the days that happened'**
  String get journalDescription;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @idea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get idea;

  /// No description provided for @planned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get planned;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgress;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDate;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @shade.
  ///
  /// In en, this message translates to:
  /// **'Shade'**
  String get shade;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteArea.
  ///
  /// In en, this message translates to:
  /// **'Delete area'**
  String get deleteArea;

  /// No description provided for @deleteAreaMessage.
  ///
  /// In en, this message translates to:
  /// **'Projects in this area will become independent.'**
  String get deleteAreaMessage;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @moveToArea.
  ///
  /// In en, this message translates to:
  /// **'Move to area'**
  String get moveToArea;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @archivedProjects.
  ///
  /// In en, this message translates to:
  /// **'Archived projects'**
  String get archivedProjects;

  /// No description provided for @noArchivedProjects.
  ///
  /// In en, this message translates to:
  /// **'No archived projects'**
  String get noArchivedProjects;

  /// No description provided for @projectDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete project?'**
  String get projectDeleteConfirmTitle;

  /// No description provided for @projectDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes “{projectName}” and its content. Tasks: {taskCount}; notes and drafts: {noteCount}; files: {fileCount}; links: {linkCount}; events: {eventCount}; places: {placeCount}. Related items outside this project will remain, but their links to it will be removed. This cannot be undone.'**
  String projectDeleteConfirmMessage(
    String projectName,
    int taskCount,
    int noteCount,
    int fileCount,
    int linkCount,
    int eventCount,
    int placeCount,
  );

  /// No description provided for @projectDeleteBackupFirst.
  ///
  /// In en, this message translates to:
  /// **'Back up first'**
  String get projectDeleteBackupFirst;

  /// No description provided for @projectDeletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get projectDeletePermanently;

  /// No description provided for @projectDeletedFileCleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'The project was deleted, but some local file data could not be removed.'**
  String get projectDeletedFileCleanupFailed;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get noTasks;

  /// No description provided for @noTasksInProject.
  ///
  /// In en, this message translates to:
  /// **'No tasks in this project'**
  String get noTasksInProject;

  /// No description provided for @noUnsortedTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks outside folders'**
  String get noUnsortedTasks;

  /// No description provided for @noTasksInFolder.
  ///
  /// In en, this message translates to:
  /// **'No tasks in this folder'**
  String get noTasksInFolder;

  /// No description provided for @noInboxTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks in your Inbox yet.'**
  String get noInboxTasks;

  /// No description provided for @noFilesInProject.
  ///
  /// In en, this message translates to:
  /// **'No files in this project'**
  String get noFilesInProject;

  /// No description provided for @noLinksInProject.
  ///
  /// In en, this message translates to:
  /// **'No links in this project'**
  String get noLinksInProject;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New Task'**
  String get newTask;

  /// No description provided for @createAndAddDetails.
  ///
  /// In en, this message translates to:
  /// **'Create & add details'**
  String get createAndAddDetails;

  /// No description provided for @sortTasks.
  ///
  /// In en, this message translates to:
  /// **'Sort tasks'**
  String get sortTasks;

  /// No description provided for @taskTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What needs to be done?'**
  String get taskTitleHint;

  /// No description provided for @newEvent.
  ///
  /// In en, this message translates to:
  /// **'New Event'**
  String get newEvent;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @dayView.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayView;

  /// No description provided for @threeDayView.
  ///
  /// In en, this message translates to:
  /// **'3-Day'**
  String get threeDayView;

  /// No description provided for @weekView.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get weekView;

  /// No description provided for @monthView.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthView;

  /// No description provided for @goToNow.
  ///
  /// In en, this message translates to:
  /// **'Go to now'**
  String get goToNow;

  /// No description provided for @calendarView.
  ///
  /// In en, this message translates to:
  /// **'Calendar view'**
  String get calendarView;

  /// No description provided for @eventTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s happening?'**
  String get eventTitleHint;

  /// No description provided for @eventDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a description...'**
  String get eventDescriptionHint;

  /// No description provided for @allDay.
  ///
  /// In en, this message translates to:
  /// **'All Day'**
  String get allDay;

  /// No description provided for @starts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get starts;

  /// No description provided for @ends.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get ends;

  /// No description provided for @eventEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The event must end after it starts.'**
  String get eventEndBeforeStart;

  /// No description provided for @chooseProject.
  ///
  /// In en, this message translates to:
  /// **'Choose project'**
  String get chooseProject;

  /// No description provided for @eventSaved.
  ///
  /// In en, this message translates to:
  /// **'Event saved'**
  String get eventSaved;

  /// No description provided for @selectEventDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectEventDate;

  /// No description provided for @taskDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a description...'**
  String get taskDescriptionHint;

  /// No description provided for @taskStatusToDo.
  ///
  /// In en, this message translates to:
  /// **'To Do'**
  String get taskStatusToDo;

  /// No description provided for @taskStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskStatusDone;

  /// No description provided for @taskStatusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get taskStatusSkipped;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @priorityNone.
  ///
  /// In en, this message translates to:
  /// **'No Priority'**
  String get priorityNone;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @taskDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get taskDate;

  /// No description provided for @taskTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get taskTime;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @editRepeatScope.
  ///
  /// In en, this message translates to:
  /// **'Edit repeating item'**
  String get editRepeatScope;

  /// No description provided for @deleteRepeatScope.
  ///
  /// In en, this message translates to:
  /// **'Delete repeating item'**
  String get deleteRepeatScope;

  /// No description provided for @thisOccurrence.
  ///
  /// In en, this message translates to:
  /// **'This occurrence'**
  String get thisOccurrence;

  /// No description provided for @thisOccurrenceDescription.
  ///
  /// In en, this message translates to:
  /// **'Only the occurrence you opened is affected.'**
  String get thisOccurrenceDescription;

  /// No description provided for @entireSeries.
  ///
  /// In en, this message translates to:
  /// **'Entire series'**
  String get entireSeries;

  /// No description provided for @entireSeriesDescription.
  ///
  /// In en, this message translates to:
  /// **'Apply the action to the repeating series.'**
  String get entireSeriesDescription;

  /// No description provided for @occurrenceDateTitleOnly.
  ///
  /// In en, this message translates to:
  /// **'You can change this occurrence\'s title and date. Its time and other details come from the series.'**
  String get occurrenceDateTitleOnly;

  /// No description provided for @deleteItemConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete {title}?'**
  String deleteItemConfirmation(String title);

  /// No description provided for @deleteOccurrenceConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete this occurrence of {title}?'**
  String deleteOccurrenceConfirmation(String title);

  /// No description provided for @deleteSeriesConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete the entire repeating series for {title}?'**
  String deleteSeriesConfirmation(String title);

  /// No description provided for @itemDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get itemDeleted;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @everyWeekday.
  ///
  /// In en, this message translates to:
  /// **'Every weekday'**
  String get everyWeekday;

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get everyWeek;

  /// No description provided for @everyMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get everyMonth;

  /// No description provided for @everyYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get everyYear;

  /// No description provided for @customRepeat.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customRepeat;

  /// No description provided for @repeatType.
  ///
  /// In en, this message translates to:
  /// **'Repeat Type'**
  String get repeatType;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @every.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get every;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @byDueDates.
  ///
  /// In en, this message translates to:
  /// **'By Due Dates'**
  String get byDueDates;

  /// No description provided for @byCompletionDate.
  ///
  /// In en, this message translates to:
  /// **'By Completion Date'**
  String get byCompletionDate;

  /// No description provided for @invalidRepeat.
  ///
  /// In en, this message translates to:
  /// **'Enter an interval from 1 to 9999.'**
  String get invalidRepeat;

  /// No description provided for @repeatEveryDays.
  ///
  /// In en, this message translates to:
  /// **'Every {count} days'**
  String repeatEveryDays(int count);

  /// No description provided for @repeatEveryWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every {count} weeks'**
  String repeatEveryWeeks(int count);

  /// No description provided for @repeatEveryMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {count} months'**
  String repeatEveryMonths(int count);

  /// No description provided for @repeatEveryYears.
  ///
  /// In en, this message translates to:
  /// **'Every {count} years'**
  String repeatEveryYears(int count);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @subtasks.
  ///
  /// In en, this message translates to:
  /// **'Sub-tasks'**
  String get subtasks;

  /// No description provided for @noSubtasks.
  ///
  /// In en, this message translates to:
  /// **'No sub-tasks yet'**
  String get noSubtasks;

  /// No description provided for @addSubtask.
  ///
  /// In en, this message translates to:
  /// **'Add sub-task'**
  String get addSubtask;

  /// No description provided for @captureFirst.
  ///
  /// In en, this message translates to:
  /// **'Capture first, organize later.'**
  String get captureFirst;

  /// No description provided for @inboxTaskDescription.
  ///
  /// In en, this message translates to:
  /// **'To-dos and reminders'**
  String get inboxTaskDescription;

  /// No description provided for @inboxNoteDescription.
  ///
  /// In en, this message translates to:
  /// **'Ideas and thoughts'**
  String get inboxNoteDescription;

  /// No description provided for @inboxFileDescription.
  ///
  /// In en, this message translates to:
  /// **'PDFs, photos, docs'**
  String get inboxFileDescription;

  /// No description provided for @inboxLinkDescription.
  ///
  /// In en, this message translates to:
  /// **'Articles and websites'**
  String get inboxLinkDescription;

  /// No description provided for @inboxEventDescription.
  ///
  /// In en, this message translates to:
  /// **'Plans and appointments'**
  String get inboxEventDescription;

  /// No description provided for @noInboxEvents.
  ///
  /// In en, this message translates to:
  /// **'No events in your Inbox yet.'**
  String get noInboxEvents;

  /// No description provided for @inboxEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Everything you capture waits in the Inbox until you move it into a project.'**
  String get inboxEmptyMessage;

  /// No description provided for @moveToProject.
  ///
  /// In en, this message translates to:
  /// **'Move to Project'**
  String get moveToProject;

  /// No description provided for @moveItemConfirm.
  ///
  /// In en, this message translates to:
  /// **'Move {count} item to {project}?'**
  String moveItemConfirm(int count, String project);

  /// No description provided for @inboxTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get inboxTasks;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// No description provided for @allProjects.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get allProjects;

  /// No description provided for @allAreas.
  ///
  /// In en, this message translates to:
  /// **'All areas'**
  String get allAreas;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get allStatuses;

  /// No description provided for @activeTasks.
  ///
  /// In en, this message translates to:
  /// **'Active tasks'**
  String get activeTasks;

  /// No description provided for @calendarFilters.
  ///
  /// In en, this message translates to:
  /// **'Calendar filters'**
  String get calendarFilters;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @anyPriority.
  ///
  /// In en, this message translates to:
  /// **'Any priority'**
  String get anyPriority;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchTasks.
  ///
  /// In en, this message translates to:
  /// **'Search tasks'**
  String get searchTasks;

  /// No description provided for @noMatchingTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks match these filters.'**
  String get noMatchingTasks;

  /// No description provided for @noMatchingUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No items match these filters.'**
  String get noMatchingUpcoming;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get noNotes;

  /// No description provided for @noFiles.
  ///
  /// In en, this message translates to:
  /// **'No files yet'**
  String get noFiles;

  /// No description provided for @noLinks.
  ///
  /// In en, this message translates to:
  /// **'No links yet'**
  String get noLinks;

  /// No description provided for @noUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Nothing upcoming yet'**
  String get noUpcoming;

  /// No description provided for @noInboxItems.
  ///
  /// In en, this message translates to:
  /// **'Nothing in your Inbox yet'**
  String get noInboxItems;

  /// No description provided for @noCalendarItems.
  ///
  /// In en, this message translates to:
  /// **'No scheduled items yet'**
  String get noCalendarItems;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @reminderCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 reminder} other{{count} reminders}}'**
  String reminderCount(int count);

  /// No description provided for @onTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get onTime;

  /// No description provided for @fiveMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'5 min before'**
  String get fiveMinutesBefore;

  /// No description provided for @fifteenMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'15 min before'**
  String get fifteenMinutesBefore;

  /// No description provided for @thirtyMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'30 min before'**
  String get thirtyMinutesBefore;

  /// No description provided for @oneHourBefore.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get oneHourBefore;

  /// No description provided for @oneDayBefore.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get oneDayBefore;

  /// No description provided for @customReminder.
  ///
  /// In en, this message translates to:
  /// **'Custom...'**
  String get customReminder;

  /// No description provided for @customReminderDuration.
  ///
  /// In en, this message translates to:
  /// **'{days} d {hours} h {minutes} min before'**
  String customReminderDuration(int days, int hours, int minutes);

  /// No description provided for @reminderDaysUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# day} other{# days}}'**
  String reminderDaysUnit(int count);

  /// No description provided for @reminderHoursUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# hour} other{# hours}}'**
  String reminderHoursUnit(int count);

  /// No description provided for @reminderMinutesUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# minute} other{# minutes}}'**
  String reminderMinutesUnit(int count);

  /// No description provided for @reminderBefore.
  ///
  /// In en, this message translates to:
  /// **'{duration} before'**
  String reminderBefore(String duration);

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @reminderPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow reminder notifications'**
  String get reminderPermissionTitle;

  /// No description provided for @reminderPermissionExplanation.
  ///
  /// In en, this message translates to:
  /// **'Second Brain uses notifications and Android alarm access to alert you about scheduled tasks and events at the right time, including when the app is closed. You can still save reminders if you do not allow them.'**
  String get reminderPermissionExplanation;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @reminderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Your reminder is saved, but alerts are disabled. Allow notifications in system settings.'**
  String get reminderPermissionDenied;

  /// No description provided for @exactAlarmPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are allowed, but Android\'s Alarms & reminders access is off. Enable it so alerts can arrive on time.'**
  String get exactAlarmPermissionDenied;

  /// No description provided for @reminderNotificationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This platform cannot send background notifications. Reminders can appear while the app is open.'**
  String get reminderNotificationsUnavailable;

  /// No description provided for @webBackgroundAlertsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Browsers cannot schedule background notifications. This reminder can alert only while Second Brain stays open.'**
  String get webBackgroundAlertsUnavailable;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettings;

  /// No description provided for @browserNotificationSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Open this website\'s permissions from your browser\'s address bar or site settings, allow notifications, then reload Second Brain.'**
  String get browserNotificationSettingsHint;

  /// No description provided for @reminderDue.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {title}'**
  String reminderDue(String title);

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addMenuTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get addMenuTask;

  /// No description provided for @addMenuNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get addMenuNote;

  /// No description provided for @addMenuFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get addMenuFile;

  /// No description provided for @addMenuLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get addMenuLink;

  /// No description provided for @addMenuEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get addMenuEvent;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get systemLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @persian.
  ///
  /// In en, this message translates to:
  /// **'Persian'**
  String get persian;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get saveFailed;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load local data.'**
  String get loadFailed;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get nameRequired;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @projectCount.
  ///
  /// In en, this message translates to:
  /// **'{count} projects'**
  String projectCount(int count);

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @searchLibrary.
  ///
  /// In en, this message translates to:
  /// **'Search notes, files, links, tags, or projects'**
  String get searchLibrary;

  /// No description provided for @libraryFilters.
  ///
  /// In en, this message translates to:
  /// **'Library filters'**
  String get libraryFilters;

  /// No description provided for @includeArchived.
  ///
  /// In en, this message translates to:
  /// **'Include archived projects'**
  String get includeArchived;

  /// No description provided for @noLibraryResults.
  ///
  /// In en, this message translates to:
  /// **'No items match these filters.'**
  String get noLibraryResults;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @recentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get recentlyUpdated;

  /// No description provided for @nameAscending.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get nameAscending;

  /// No description provided for @largestFirst.
  ///
  /// In en, this message translates to:
  /// **'Largest first'**
  String get largestFirst;

  /// No description provided for @localData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get localData;

  /// No description provided for @calendarDisplay.
  ///
  /// In en, this message translates to:
  /// **'Calendar display'**
  String get calendarDisplay;

  /// No description provided for @gregorianCalendar.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get gregorianCalendar;

  /// No description provided for @showGregorianDates.
  ///
  /// In en, this message translates to:
  /// **'Show Gregorian dates'**
  String get showGregorianDates;

  /// No description provided for @hideGregorianDates.
  ///
  /// In en, this message translates to:
  /// **'Hide Gregorian dates'**
  String get hideGregorianDates;

  /// No description provided for @jalaliCalendar.
  ///
  /// In en, this message translates to:
  /// **'Jalali'**
  String get jalaliCalendar;

  /// No description provided for @appearanceAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Appearance & accessibility'**
  String get appearanceAccessibility;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'Use device setting'**
  String get systemTheme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @standardTextSize.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standardTextSize;

  /// No description provided for @largeTextSize.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get largeTextSize;

  /// No description provided for @largestTextSize.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get largestTextSize;

  /// No description provided for @backupAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get backupAndRestore;

  /// No description provided for @backupRestoreDescription.
  ///
  /// In en, this message translates to:
  /// **'Export your local workspace or restore a saved backup.'**
  String get backupRestoreDescription;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get exportBackup;

  /// No description provided for @exportBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'Save a versioned copy of your records and original files.'**
  String get exportBackupDescription;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get restoreBackup;

  /// No description provided for @restoreBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'Validate a backup before replacing this local workspace.'**
  String get restoreBackupDescription;

  /// No description provided for @backupEncryptionNotice.
  ///
  /// In en, this message translates to:
  /// **'Backups are not encrypted. Anyone with the file can read its contents. Store it somewhere private.'**
  String get backupEncryptionNotice;

  /// No description provided for @latestBackup.
  ///
  /// In en, this message translates to:
  /// **'Latest successful backup'**
  String get latestBackup;

  /// No description provided for @backupDate.
  ///
  /// In en, this message translates to:
  /// **'Backup date'**
  String get backupDate;

  /// No description provided for @backupFormatVersion.
  ///
  /// In en, this message translates to:
  /// **'Format version'**
  String get backupFormatVersion;

  /// No description provided for @backupFileSize.
  ///
  /// In en, this message translates to:
  /// **'Backup file size'**
  String get backupFileSize;

  /// No description provided for @backupOriginalFileBytes.
  ///
  /// In en, this message translates to:
  /// **'Original file bytes'**
  String get backupOriginalFileBytes;

  /// No description provided for @backupAreas.
  ///
  /// In en, this message translates to:
  /// **'Areas'**
  String get backupAreas;

  /// No description provided for @backupProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get backupProjects;

  /// No description provided for @backupFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get backupFolders;

  /// No description provided for @backupTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get backupTags;

  /// No description provided for @backupTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get backupTasks;

  /// No description provided for @backupNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get backupNotes;

  /// No description provided for @backupDrafts.
  ///
  /// In en, this message translates to:
  /// **'Note drafts'**
  String get backupDrafts;

  /// No description provided for @backupFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get backupFiles;

  /// No description provided for @backupLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get backupLinks;

  /// No description provided for @backupEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get backupEvents;

  /// No description provided for @backupOccurrences.
  ///
  /// In en, this message translates to:
  /// **'Repeat history'**
  String get backupOccurrences;

  /// No description provided for @backupRelationships.
  ///
  /// In en, this message translates to:
  /// **'Related-item links'**
  String get backupRelationships;

  /// No description provided for @saveBackup.
  ///
  /// In en, this message translates to:
  /// **'Save backup'**
  String get saveBackup;

  /// No description provided for @chooseBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file'**
  String get chooseBackupFile;

  /// No description provided for @replaceLocalData.
  ///
  /// In en, this message translates to:
  /// **'Replace local data'**
  String get replaceLocalData;

  /// No description provided for @replaceDataWarning.
  ///
  /// In en, this message translates to:
  /// **'This replaces all records on this device. A separate safety copy will be saved first.'**
  String get replaceDataWarning;

  /// No description provided for @saveSafetyCopy.
  ///
  /// In en, this message translates to:
  /// **'Save safety copy'**
  String get saveSafetyCopy;

  /// No description provided for @safetyCopyCanceled.
  ///
  /// In en, this message translates to:
  /// **'Restore canceled because the safety copy was not saved.'**
  String get safetyCopyCanceled;

  /// No description provided for @invalidBackupFile.
  ///
  /// In en, this message translates to:
  /// **'This backup could not be validated. No local data was changed.'**
  String get invalidBackupFile;

  /// No description provided for @backupExported.
  ///
  /// In en, this message translates to:
  /// **'Backup saved successfully.'**
  String get backupExported;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Workspace restored successfully.'**
  String get backupRestored;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup operation could not be completed. If restore was interrupted, the previous workspace will be recovered when the app next opens.'**
  String get backupFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
