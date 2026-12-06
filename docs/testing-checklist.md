# Local app test checklist

This checklist is for hands-on review of the features implemented in the local client through the current development roadmap. It uses test titles only so the developer can run several areas together and report the titles that pass or fail. All items are pending user review; analyzer/build success is not a substitute for checking app behavior. Android checks are paused at the user's request.

## App shell and language

- [ ] First launch with an empty workspace
- [ ] Centered phone-sized web app on a desktop browser
- [ ] Confirm Android launcher label and icon in English and Persian device locales
- [ ] Install the HTTPS web app from Android Chrome and confirm the Second Brain home-screen name, icon, and standalone launch
- [ ] Four home tabs and navigation between them
- [ ] Open the full Settings screen from Projects and return with Back
- [ ] Review Settings groups in light and dark themes, Persian, and at the largest text size
- [ ] Confirm Settings titles, values, and chevrons align correctly in Persian and mirror in English
- [ ] Change a preference and confirm its new value appears while Settings stays open
- [ ] Open Backup and restore and return to Settings
- [ ] English labels and layout
- [ ] Persian labels and right-to-left layout
- [ ] With fresh preferences, confirm Persian, Jalali, and Light are active
- [ ] Confirm Language offers Persian and English and hides System Language
- [ ] Choose Gregorian, then Jalali, and confirm date labels and month headings update
- [ ] Select a date in the Jalali picker and confirm the same Gregorian day is saved
- [ ] Switch calendar display back and confirm due dates, event times, reminders, and repeat dates are unchanged
- [ ] Review Jalali date selection and Calendar navigation at month/year boundaries
- [ ] Export/restore with Jalali selected and confirm the display preference is preserved
- [ ] Confirm the Theme row is hidden and previously saved themes are still applied
- [ ] Reopen the app and confirm explicit language and calendar choices persist
- [ ] Change text size to Large and Largest and confirm the layout remains usable across tabs and sheets
- [ ] Confirm app text size combines with the device's text-size setting
- [ ] Navigate the main tabs with a keyboard and confirm focus follows the visible reading order
- [ ] Use a screen reader on each home tab and confirm its localized name and selected state are announced
- [ ] Confirm task status is understandable from visible text and screen-reader labels without relying on color
- [ ] Export/restore a backup and confirm theme and text-size preferences are preserved
- [ ] Restore an older backup and confirm system theme and standard text size are used when preferences are absent
- [ ] Review light and dark palettes and accessible task-status cues in Persian right-to-left layout
- [ ] Data remains separate between Android and web installations

## Areas and Projects

- [ ] Welcome screen and Create your first area action
- [ ] Create and edit an Area
- [ ] Empty Area dashed New project action
- [ ] Area project-count + action with the selected Area prefilled
- [ ] Create a Project in an Area
- [ ] Create a Project with No area
- [ ] Projects grouped by Area and Unsorted projects
- [ ] Collapse and expand Area and Unsorted groups
- [ ] Project type, status, due date, icon, color, and shade
- [ ] Move and reorder Projects
- [ ] Delete an Area while keeping its Projects independent
- [ ] Archive and restore a Project
- [ ] Open the permanent-delete confirmation from beside Restore
- [ ] Cancel permanent project deletion and confirm the archived project and content remain
- [ ] Choose Back up first and confirm backup export opens before any deletion
- [ ] Permanently delete an archived project and verify the confirmation lists its content counts
- [ ] Confirm project folders, tags, tasks, notes/drafts, files, links, events, Trip places, repeat history, and itinerary entries are removed
- [ ] Confirm file bytes and note embeds owned by the deleted project are cleaned up
- [ ] Confirm unrelated Inbox/project records and the project's Area remain, with links to deleted content removed
- [ ] Confirm deleting the final project reveals the appropriate empty Projects state
- [ ] Review permanent project deletion confirmation and actions in Persian right-to-left layout
- [ ] Empty Project Tasks screen and New Task action
- [ ] Shared empty card for Project Notes, Files, and Links with the correct project in each add flow
- [ ] Project Calendar opens directly to the grid when there are no events
- [ ] Populated project and Inbox groups keep each type's empty-state color
- [ ] Each populated group plus opens only that group's creation flow

## Trip projects

- [ ] Create a Trip with destination and future start/end dates
- [ ] Trip dates allow an end date equal to the start date
- [ ] Reject a Trip end date before its start date
- [ ] Clear either Trip date and save
- [ ] Show Trip destination and dates in Project Tasks
- [ ] Show the correct countdown, starts-today, in-progress, and ended states
- [ ] Display Trip dates according to the selected Gregorian/Jalali setting
- [ ] Reopen the app and confirm Trip metadata persists
- [ ] Switch a Trip to General and back, confirming metadata is retained
- [ ] Export/restore a backup and confirm Trip metadata is preserved
- [ ] Restore an older backup and confirm missing Trip metadata defaults to empty
- [ ] Create a Trip place with an address and notes
- [ ] Add a valid map URL and open it from the Places section
- [ ] Save both coordinates and reject incomplete or out-of-range values
- [ ] Reject a map URL that is not HTTP or HTTPS
- [ ] Edit a place and confirm it remains in the same Trip
- [ ] Delete a place after confirmation
- [ ] Collapse and expand the Places section
- [ ] Switch the Trip to General and back, confirming its places remain stored
- [ ] Export/restore a backup and confirm Trip places are preserved
- [ ] Restore a backup without Trip places and confirm it imports as an empty list
- [ ] Add an existing Trip task to an itinerary day and open it from the itinerary
- [ ] Add an existing Trip event, place, and note to itinerary days
- [ ] Confirm an item cannot be added twice to the same day but can appear on another day
- [ ] Confirm the date picker follows Gregorian/Jalali display and respects optional Trip date bounds
- [ ] Remove an itinerary reference and confirm the original item remains in the Trip
- [ ] Delete a referenced item and undo; confirm its itinerary entries are removed and restored with it
- [ ] Delete a place referenced by the itinerary and undo; confirm the place and its day links return
- [ ] Reopen the app and confirm itinerary entries persist
- [ ] Export/restore a backup and confirm itinerary references are preserved
- [ ] Restore a backup without itinerary records and confirm it imports with an empty itinerary
- [ ] Switch a Trip to General and back, confirming itinerary entries remain stored

## Project folders

- [ ] Open Manage folders from a Project
- [ ] Create a root folder and a nested subfolder
- [ ] Reject a duplicate folder name at the same level
- [ ] Rename a folder
- [ ] Move a folder under another folder
- [ ] Prevent moving a folder into itself or one of its descendants
- [ ] Reorder folders among siblings
- [ ] Confirm unfiled tasks appear in the first Tasks group and filed tasks appear in their own folder groups
- [ ] Confirm empty folders and subfolders show separate named empty cards
- [ ] Create a task from a populated or empty folder group and confirm its folder is preselected
- [ ] Assign a task to a folder from task capture
- [ ] Find the labeled Folder row near the top of the task editor and save an assignment
- [ ] Move a parent task to another folder and confirm its subtasks follow
- [ ] Confirm the Folder row explains the project requirement in Inbox and series placement for a single occurrence
- [ ] Change a task back to Unsorted within its Project
- [ ] See the folder name on a task row
- [ ] Delete a folder and move tasks/child folders to its parent
- [ ] Delete a folder and move tasks/child folders to the Project root
- [ ] Undo folder deletion and restore its contents
- [ ] Confirm folder assignment persists after web reload
- [ ] Confirm Inbox tasks cannot be placed in Project folders
- [ ] Review the folder picker against `35709.jpg`
- [ ] Assign a note to a folder, save, reopen it, and confirm the folder name is shown
- [ ] Assign a file during capture and change its folder from the file actions
- [ ] Assign a link and event to folders, then reopen each editor and confirm the selection
- [ ] Delete a folder containing a task, note/draft, file, link, and event; confirm all move to the chosen destination
- [ ] Undo that folder deletion and confirm every content type returns to the deleted folder
- [ ] Move a folder-assigned file or link to another project and confirm the warning and folder clearing

## Project content export

- [ ] Open Export from the project overflow menu and confirm all folders and Unfiled items start selected
- [ ] Select and clear nested folders; confirm parent checkbox shows partial selection when only some descendants are selected
- [ ] Select Unfiled items independently of folders
- [ ] Turn each content type on and off and confirm only selected types appear in the export
- [ ] Confirm completed and skipped tasks are included by default and can be excluded
- [ ] Include related content for a task when the related note, file, link, or event lives in another folder, project, or Inbox
- [ ] Link one item to multiple included tasks and confirm the export contains that item once and references it from each task
- [ ] Export notes with embedded files and confirm attachments open from the offline HTML
- [ ] Confirm external saved links remain clickable and the export does not fetch remote page content
- [ ] Confirm missing local file bytes prevent export and do not produce a partial ZIP
- [ ] Open the ZIP's index.html offline and review task hierarchy, dates, folder paths, related content, and attachments in English and Persian/Jalali
- [ ] Save the project ZIP on Android and download it on web; confirm source records are unchanged

## Tags

- [ ] Create a project tag and confirm it is available only in that project
- [ ] Create a global tag and confirm it is available in Inbox and every project
- [ ] Add multiple tags to a task, reopen it, and confirm assignments persist
- [ ] Add tags to a note and recoverable draft, save/reopen, and confirm assignments persist
- [ ] Add tags to a file during capture and edit tags from its actions
- [ ] Add tags to a link and event, save/reopen, and confirm assignments persist
- [ ] Confirm selected tags are visible on content rows/cards
- [ ] Rename a tag and confirm assigned content displays the new name
- [ ] Merge two project tags and confirm every assigned item uses the destination tag
- [ ] Merge two global tags and confirm every assigned item uses the destination tag
- [ ] Reject a duplicate tag name in the same scope while allowing it in another scope
- [ ] Delete a tag and confirm tagged records and content remain
- [ ] Move a project-tagged event, file, or link and convert its project tags to global tags
- [ ] Move a project-tagged event, file, or link and remove its project-tag assignments
- [ ] Cancel project-tag conversion/removal and confirm the item stays in its current project
- [ ] Confirm Inbox items cannot select project-scoped tags
- [ ] Review tag picker and move choices in English and Persian

## Related content

- [ ] Open a task's Related Content panel and see the All/Notes/Events/Files/Links tabs with per-type counts
- [ ] Search existing items by title or project/Inbox location
- [ ] Link multiple existing notes, events, files, and links from different projects and Inbox to one task
- [ ] Create and link a note, event, file, and saved link from their task tabs
- [ ] Choose each content type from Create and link on the All tab
- [ ] Confirm newly linked content appears after save and belongs to the task's project or Inbox
- [ ] Cancel Create and link and confirm no relationship is added
- [ ] Link one saved file to tasks in two different projects without creating a copy
- [ ] Confirm the picker hides the source task and already-related items
- [ ] Open each related item from the task detail panel
- [ ] Remove one relationship and confirm both items remain available
- [ ] Move a linked item between Inbox and a project and confirm the relationship remains
- [ ] Delete a linked item, undo, and confirm the relationship is restored
- [ ] Delete a file that removes an image-only note and confirm undo restores the file, note, and their relationships
- [ ] Confirm related-item data persists after web reload
- [ ] Review the task Related Content panel against `35702.jpg`

## Tasks and task details

- [ ] Create a task in a Project
- [ ] Quick-create a task with title and description
- [ ] Edit a task title and description
- [ ] Set and change task status
- [ ] Set and change task priority
- [ ] Set a date-only due date
- [ ] Set and change a due time
- [ ] Complete a task and undo completion
- [ ] Create and edit one-level subtasks
- [ ] Complete a subtask independently of its parent
- [ ] Persist task details after restarting or reloading the app

## Notes

- [ ] Create a note in a Project
- [ ] Create an Inbox note from the Inbox Notes card
- [ ] Derive the note list title from the first non-empty line
- [ ] Edit and save a Project note
- [ ] Edit and save an Inbox note
- [ ] Keep editing, save, or discard a changed note from the close action
- [ ] Recover an unfinished note draft after app restart or web reload
- [ ] Show note count, title, and preview in the Project Notes list
- [ ] Show unsaved new drafts in the correct Project or Inbox Notes list
- [ ] Move an Inbox note to a Project with confirmation
- [ ] Preserve the note ID and content after moving it
- [ ] Delete a note from a Project or Inbox with confirmation
- [ ] Undo a note deletion from a Project or Inbox
- [ ] English and Persian note editor layout
- [ ] Apply and reopen heading, bold, italic, underline, and strike formatting
- [ ] Apply and reopen bullet, numbered, and checklist formatting
- [ ] Apply and reopen quote and code block formatting
- [ ] Add and reopen a link in rich note text
- [ ] Pick a photo from the gallery and embed it in a note
- [ ] Capture a photo with the camera and embed it in a note
- [ ] Reopen a rich note and confirm its image remains visible
- [ ] Recover rich formatting and image embeds from a draft after restart or reload
- [ ] Save an image-only note and see the localized photo-note title
- [ ] Move a note with an image from Inbox to a Project and confirm the image remains visible

## Files

- [ ] Open the Project Files tab and view the empty state
- [ ] Add a photo from the camera to a Project
- [ ] Add a photo from the photo library to a Project
- [ ] Import a PDF or document from device files
- [ ] Preview an image and zoom it
- [ ] Preview a PDF and scroll between pages
- [ ] View metadata and save a copy of an unsupported file type
- [ ] Rename a file and confirm it remains available after reload
- [ ] Check the Files list's stored-byte total
- [ ] Move a file from Inbox to a Project with confirmation
- [ ] Move a file from a Project to Inbox
- [ ] Delete a standalone file and undo the deletion
- [ ] Delete a file embedded in a text note and confirm the image is removed
- [ ] Delete the only image in an image-only note and undo the deletion
- [ ] Confirm local file bytes persist after web reload
- [ ] Review the Project Files layout against `35637.jpg`
- [ ] Review the Inbox Files card and list against `35672.jpg`

## Links

- [ ] Open the Project Links tab and view the empty state
- [ ] Open Inbox Links from its capture card
- [ ] Add a valid URL from a Project
- [ ] Add a valid URL to Inbox using Paste
- [ ] Reject malformed URLs and unsupported schemes
- [ ] Fetch title/description/image/favicon metadata when the site permits it
- [ ] Save a link without preview metadata while offline or when browser CORS blocks the fetch
- [ ] Edit user title and description independently of preview details
- [ ] Retry fetching preview metadata
- [ ] Open a saved URL externally
- [ ] Copy a saved URL
- [ ] Move a link from Inbox to a Project and undo the move
- [ ] Move a link from a Project to Inbox
- [ ] Delete a link and undo the deletion
- [ ] Confirm link records persist after web reload
- [ ] Review the Add Link sheet against `35633.jpg`
- [ ] Review the Project Links card against `35638.jpg`

## Library

- [ ] Open the Library from the Projects header when the workspace has no areas or projects
- [ ] Open the Library from the Projects header in a populated workspace
- [ ] See Notes, Files, and Links tabs with counts
- [ ] Find Inbox and cross-project Notes, Files, and Links with their home location shown
- [ ] Search note title and body text
- [ ] Search file name and type
- [ ] Search link title, URL, and description
- [ ] Search by tag, project name, and area name
- [ ] Filter by all projects, Inbox, and one project
- [ ] Filter by all areas, No area, and one area
- [ ] Combine project and area filters and clear them
- [ ] Confirm archived-project content is hidden by default and appears when Include archived projects is enabled
- [ ] Sort each tab by Recently updated and Name A–Z
- [ ] Sort Files by Largest first
- [ ] Open a Library note and confirm edits affect the same Project/Inbox note
- [ ] Open a Library file preview and confirm it is the original stored file
- [ ] Open and edit a Library link without creating a duplicate
- [ ] Create a note, file, and link from Library and confirm each starts in Inbox
- [ ] Confirm Library still shows the same saved records after app reload
- [ ] Review Library search, filter, result, and empty states in English and Persian

## Backup and restore

- [ ] Open Backup and restore from Settings in English and Persian
- [ ] Export an empty workspace and confirm the `.sbbackup` file is saved
- [ ] Export a populated workspace and confirm all record counts, date, format version, and file size are shown
- [ ] Confirm the export contains archived projects, recurrence history, relationships, language preference, and original file bytes
- [ ] Restore a backup into an empty web workspace
- [ ] Restore a backup between web and Android and confirm stable IDs and original media
- [ ] Confirm the app rejects an unsupported format version before changing local data
- [ ] Confirm the app rejects a modified or truncated backup before changing local data
- [ ] Confirm broken project, folder, tag, attachment, or relationship references reject the backup
- [ ] Confirm replacing a populated workspace requires explicit confirmation
- [ ] Confirm the current workspace safety copy must be saved before replacement
- [ ] Cancel saving the safety copy and confirm the existing workspace remains unchanged
- [ ] Restore after saving a safety copy and confirm the selected backup replaces local records
- [ ] Confirm the selected backup language preference is restored
- [ ] Confirm the latest successful backup date updates after export and restore
- [ ] Confirm a failed restore keeps the original records and attachment bytes recoverable
- [ ] Interrupt the app during restore and confirm the previous workspace is recovered on next launch
- [ ] Confirm the backup warning clearly states that files are unencrypted
- [ ] Confirm date-only values and timed events retain their stored Gregorian dates and timezone offsets
- [ ] Review backup and restore layout and long-record summaries in English and Persian

## Inbox and moving items

- [ ] Inbox landing cards and empty state
- [ ] Shared empty card for all five Inbox categories and the correct capture action for each
- [ ] Match each empty state's color to its Inbox card across projects, Library, and views filtered to one type in both themes
- [ ] Inbox home and category app bar plus buttons open Task, Note, File, Link, and Event
- [ ] Upcoming and Library plus buttons open the same menu and save to Inbox, including with a project filter active
- [ ] Project app bar plus opens the five-option menu and saves each type to that project
- [ ] Projects tab keeps its Area and Project menu in both welcome and populated states
- [ ] Add a first item or remove the last item and confirm the empty card updates
- [ ] Create an Inbox task
- [ ] Open and edit an Inbox task
- [ ] Long-press an Inbox task to open item actions
- [ ] Select a destination Project in Move to Project
- [ ] Confirm or cancel moving an Inbox item
- [ ] Preserve task identity, due date, priority, and recurrence when moving
- [ ] Keep an Inbox task out of Projects until it is moved
- [ ] Inbox Events card and event list
- [ ] Move an Inbox event to a Project
- [ ] Inbox Links card and saved-link list
- [ ] Move an Inbox link to a Project and preserve its ID and URL

## Upcoming

- [ ] Upcoming date groups for tasks and events
- [ ] Overdue, Today, future-date, and No date task groups
- [ ] Inbox and Project labels on dated items
- [ ] Project and Area filters
- [ ] Priority and content-type filters
- [ ] Search and combined filters
- [ ] Complete or edit an Upcoming task
- [ ] Open an Upcoming event

## Calendar

- [ ] Home Calendar Day view
- [ ] Home Calendar 3-Day view
- [ ] Home Calendar Week view
- [ ] Home Calendar Month view
- [ ] Horizontal date navigation and vertical time-grid scrolling
- [ ] Date strip selection, today marker, and non-today selection marker
- [ ] Selected-date range band in 3-Day view
- [ ] One continuous 3-Day band in Persian with Jalali dates and in English with Gregorian dates
- [ ] 3-Day band and grid show the same three dates across a week boundary
- [ ] Jalali Day, 3-Day, and Week open with Gregorian dates hidden and the toolbar icon toggles them
- [ ] All-day row and timed task/event placement
- [ ] Full 00:00–23:59 time grid with top and bottom inset
- [ ] Calendar grid and current-time marker display 24-hour time in English and Persian
- [ ] Current-time line and Go to now date/time positioning
- [ ] Home Calendar project, Area, type, and status filters
- [ ] Calendar plus opens Task, Note, File, Link, and Event in home and project views
- [ ] Create a task from Calendar with selected date and project placement
- [ ] Create an event from Calendar with selected date and project placement
- [ ] Event title, description, all-day schedule, start/end validation, color, and placement
- [ ] Change either date in a new or edited event and confirm both dates update to the same day
- [ ] Confirm a late-night new event still defaults to one day and a valid time range
- [ ] Confirm a previous multiday event keeps its dates when editing its title and uses one day when either date is changed
- [ ] Project Calendar views and project-default item placement
- [ ] Open and edit an item from Calendar

## Recurrence

- [ ] Never, daily, weekday, weekly, monthly, and yearly repeat choices
- [ ] Custom repeat frequency and interval
- [ ] By Due Dates and By Completion Date task repeat types
- [ ] Event repeat by scheduled dates
- [ ] Month-end and leap-day recurrence dates
- [ ] Recurring task occurrence projection in Project Tasks and Upcoming
- [ ] Recurring task and event occurrence projection in Calendar
- [ ] Complete and undo one recurring task occurrence
- [ ] Edit This occurrence and Entire series
- [ ] Delete This occurrence and Entire series
- [ ] Undo occurrence and series deletion
- [ ] Preserve completed history and occurrence exceptions after editing a series
- [ ] Recurrence state after app restart or web reload

## Local reminders

- [ ] Select preset and custom reminder offsets for a task
- [ ] Select preset and custom reminder offsets for an event
- [ ] Event editor shows every configured reminder and supports editing or removing them individually
- [ ] Opening an existing event editor leaves the keyboard closed; creating a new event may focus its title
- [ ] Custom reminder labels omit zero-valued units (for example, `7 minutes before`, `2 hours before`, or `1 day before`) in English and Persian
- [ ] On Android, the first reminder tap opens the Android system notification permission prompt directly
- [ ] On web, review the first-use notification permission explanation and browser request
- [ ] On Android 12+, exact Alarms & reminders access request and denied-state settings action
- [ ] Grant Android permissions after saving a reminder and confirm the saved reminder is scheduled without editing it again
- [ ] Save an item when notification permission is denied
- [ ] Reminder status and settings route after permission denial
- [ ] Android local alert at the configured reminder time
- [ ] Android reminder uses the device's timezone and fires on time with the app backgrounded/closed
- [ ] Android reminder is restored after device reboot
- [ ] Notification tap opens the related item
- [ ] Reminder rescheduling after item edit, move, completion, or recurrence update
- [ ] Reminder state and pending alert recovery after app restart or device reboot
- [ ] Web in-app reminder fallback when scheduled browser alerts are unavailable

## Exported issue regression checks (2026-12-06)

These are local fixes from `Second-Brain-export.zip`. Check them on the phone/web build before closing the issue batch. App-size reduction is intentionally excluded from this batch.

- [ ] Create a folder from Manage folders and confirm the sheet closes without a Flutter error
- [ ] Select an Area in the project editor and confirm its selected mark does not cover the Area icon
- [ ] Confirm Manage folders shows a clear add-folder button and that it opens folder creation
- [ ] Create a task with the same available fields as editing, then use Create & add details to add subtasks and related content
- [ ] Delete a task and confirm its Undo message disappears after a few seconds; show a second message and confirm it replaces the first
- [ ] Type a long task title and confirm it wraps onto multiple lines in the editor and task row
- [ ] Open the file capture sheet on a short screen and confirm all source options are reachable without overflow
- [ ] Open a task for editing and confirm the keyboard stays closed; create a task and confirm the title field gets focus
- [ ] Export a project with individual task selection and confirm only selected tasks, plus explicitly included related content, appear
- [ ] On Android, select an event reminder and confirm notification permission is requested; after granting it, confirm the event alert is scheduled
- [ ] Change a project's task sort order, leave and reopen the project, and confirm the selection persists
- [ ] Collapse and expand a folder in Manage folders and in the project Tasks tab
- [ ] Create a tag from task details and confirm the sheet remains usable without a Flutter error
- [ ] Drag tasks within a folder and folders among siblings, then leave and reopen the project to confirm order persists
- [ ] Confirm delete/completion Undo messages and other snackbars replace previous messages and expire after a few seconds throughout the app

## Later roadmap scope (not part of this local review yet)

- Device/browser storage-capacity estimate and large-file progress UI
- Expanded preview formats for files that are not images or PDFs
- Remove a note image embed without deleting its independent file record
- Optional Jalali date display
- Accessibility settings and theme options
- Trip and Journal project types
- Android share-sheet capture and widget
- Backend accounts and synchronization
