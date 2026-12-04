# SecondBrain complete product specification

**Status:** Review draft for the complete intended product. This is a product contract, not a release plan or a choice of Flutter packages, database, or backend stack. Implementation order and progress are tracked in the [development roadmap](development-roadmap.md).

**Evidence legend:** **Reference** means visible in the [saved Brainee screenshots](screenshots/README.md) or its [public descriptions](reference-research.md). **User decision** means stated or accepted by the user. **SecondBrain rule** means a deliberate behavior specified here to close a reference gap. When reference and a SecondBrain rule differ, the SecondBrain rule defines our product.

## 1. Product and navigation

- **User decision:** The app is a private, flexible second brain for areas of life, projects, tasks, notes, files, links, and events. It must ultimately provide the complete functional feature set described here. Android is first, web second; the same Flutter application serves both. Initial data is local, with accounts and a backend later.
- **Reference:** Home has Projects, Upcoming, Inbox, and Calendar tabs. A General project has Tasks, Notes, Files, Links, and Calendar tabs. Keep these primary tabs and the visual structure shown in the screenshots.
- **SecondBrain rule:** Add a Library entry in the Projects screen header. It opens app-wide Notes, Files, and Links views with search and project/area filters, including items in Inbox. Opening a result goes to the same item record as its project or Inbox view. This fulfills the user's request for cross-project access while preserving the four home tabs.
- **SecondBrain rule:** A search action from the Library and Upcoming can search titles, descriptions, note text, link URLs, tags, and project names. Results show item type and home location. Search is local in the initial version and account-scoped later.
- **SecondBrain rule:** Preserve the selected home tab when navigating back from a detail or project. Detail sheets return to their source view. An item moved out of the current filtered view disappears from that list after the move, while remaining reachable in its new home.
- **Reference:** With no areas and no projects, the Projects tab shows the welcome screen in `35844`: settings at the top, a centered two-page icon, a welcome title and explanation, an Areas/Projects information card, a blue **Create your first area** button, a short prompt below, and the normal four-tab bottom bar. The Projects by Area title, Unsorted group, and header add menu are absent in this state. **SecondBrain rule:** Show this onboarding only while the local workspace has no area and no project record, including archived projects. The button opens the normal New Area form. After the first area is saved, show the regular Projects by Area list. If the user later removes every area and project, show onboarding again.

## 2. Common identity, placement, and relationships

- **User decision:** Each task, note, file, link, and event has one home location: one project or Inbox. `Inbox` is an unassigned placement, not a special project. Areas group projects and are optional for a project. Folders belong to one project and may nest.
- **User decision:** An item may link to multiple related items, including tasks in other projects. Linking does not copy or move either item. A related item can be opened from each relationship. Removing a relationship leaves both records intact.
- **SecondBrain rule:** All records have stable IDs, created/updated timestamps, and a type. Moving preserves ID, content, dates, tags, files, links, reminders, recurrence, and relationships. A folder assignment is cleared if moving to a project where that folder does not exist; the user sees this before confirming.
- **SecondBrain rule:** Item pickers show existing eligible records, search, multi-select where appropriate, and create-new actions. Prevent duplicate edges, self-links, and relationship cycles only where they would break hierarchy (for example a task cannot be its own subtask). Cross-project links display the linked item's project or Inbox label.
- **SecondBrain rule:** Project-scoped tags belong to one project; global tags can be used anywhere. Moving an item preserves global tags. If it has tags scoped to its old project, the move dialog offers to convert them to global tags or remove those tag assignments, defaulting to conversion. Tags are editable, mergeable, and deletable without deleting tagged content.

## 3. Areas, projects, and folders

| Object | Creation and fields | Lists, actions, and lifecycle |
| --- | --- | --- |
| Area | **Reference:** name, icon, color; areas group projects. **SecondBrain rule:** name required, unique within a local workspace only as a display preference, not an identity constraint. | Expand/collapse, rename, restyle, reorder, and move projects in or out. **User decision:** deleting an area makes its projects independent; show the project count and confirm before removal. |
| Project | **Reference:** choose General, Trip, or Journal; name, optional area, Idea/Planned/In Progress/Completed/Cancelled status, optional due date, icon, color, and shade. Name required. | Open, edit, move between areas, reorder, change type, and archive. **User decision:** archive is restorable and hides the project from active lists by default. Permanent deletion is separate and explicit. |
| Folder | **Reference description:** folders nest and contain tasks, notes, events, files, and links. **SecondBrain rule:** name required and parent folder optional, always within one project. | Create, rename, move within a project, reorder, and delete. Folder deletion offers to move its contents to the parent or project root; never silently deletes them. |

- **SecondBrain rule:** Folder names are unique among siblings in the same project, ignoring letter case. Moving a folder into itself or one of its descendants is rejected. Deleting a folder moves its child folders and contained items to the selected parent or project root and offers undo when the local changes can be restored.
- **SecondBrain rule:** Project content editors expose a folder selector; `Unsorted` means the project root. Content rows identify their assigned folder. Inbox items cannot have a project folder. Moving an assigned item to a different project warns that its folder assignment will be cleared, since folder IDs belong to one project.

- **Reference:** Projects by Area shows an Unsorted projects group and tinted area cards with counts. The project form allows No area. Project status is separate from task status.
- **Reference:** An area with zero projects shows a zero count and a dashed **New project in [area] area** action (`35864`). The empty Unsorted group is omitted when at least one area exists. **SecondBrain rule:** This action opens New Project with the area preselected; collapsing the area hides the action.
- **SecondBrain rule:** A project's progress fraction is completed non-skipped top-level tasks divided by all non-skipped top-level tasks, counting each recurring series once by its current occurrence. Show no percentage if there are no eligible tasks. Project status is changed explicitly; progress does not silently change it.
- **SecondBrain rule:** Switching General, Trip, and Journal changes the available specialized views without deleting shared content. Data belonging to a specialized view remains stored if another type is selected and reappears if switched back. Confirm the type change and describe this preservation.
- **SecondBrain rule:** Archived projects and their content remain searchable only when the user enables an Archived filter. Reminders from archived projects are paused; restoring resumes future reminders. Permanent deletion requires typed or clearly labeled confirmation and removes the project, folders, content, media, and relationships after offering a full backup.

## 4. Tasks and subtasks

- **Reference:** Quick task capture has title, description, date, priority, folder, tags, files, and links (`35630`, `35703`). Detail has To Do/In Progress/Done/Skipped, date, time, repeat, reminders, tags, subtasks, and related content (`35702`). Priority is High, Medium, Low, or No Priority (`35706`).
- **Reference:** An empty project's Tasks tab shows the white explanation card and blue **New Task** button in `35865`. The button opens task capture in that project. Once a task is saved, the empty card is replaced by the task list.
- **SecondBrain rule:** Title is required. Description, due date/time, priority, folder, tags, icon, and color are optional. A new task starts To Do with No Priority. Its icon/color inherit its project by default but may be overridden, honoring the user's original task-field description. An Inbox task uses the neutral default appearance.
- **SecondBrain rule:** Tapping the completion circle sets Done for the current task or recurring occurrence. The status menu can set To Do, In Progress, Done, or Skipped. Undo is offered immediately. Done/Skipped tasks remain accessible through a Completed filter and search. Setting Done does not automatically complete subtasks; the parent detail shows any unfinished subtasks.
- **SecondBrain rule:** Subtasks have title, status, optional due date, priority, and reminder. They are one level deep under a parent task, may be reordered, and can be moved to another parent or promoted to a top-level task. Parent and subtask completion are independent. Deleting a parent offers to promote or delete its subtasks.
- **SecondBrain rule:** A task can have no due date, a date only, or a date plus local time. No separate start date is needed for a task; events cover time ranges. Date-only tasks appear in an all-day Calendar row. Timed tasks appear in the time grid. Their original project or Inbox placement is shown in Upcoming and detail.
- **SecondBrain rule:** Deleting a task requires confirmation and offers undo. A task with linked items removes the relationships but does not delete the linked records. A task with a recurring series follows the recurrence deletion choices below.

### Repeating tasks and events

- **Reference:** Task repeat choices are Never, every day, weekday, week, month, year, and Custom. Custom shows frequency and By Due Dates/By Completion Date (`35707`, `35715`, `35716`). Reminders may be multiple. Events also have repeat controls.
- **User decision:** Repeating tasks have a series and distinct occurrences. Completing one occurrence leaves the series active. For **By Due Dates**, scheduled occurrences follow the rule's calendar dates even when an earlier occurrence is overdue. For **By Completion Date**, the next due date is calculated from the completion date of the current occurrence.
- **SecondBrain rule:** The list and calendar display occurrences, not duplicate task records. Each occurrence has its own Done/Skipped/active state and can have an exception to its date or title. A series edit offers **This occurrence** or **Entire series**; an entire-series edit changes current and future occurrences while preserving completed history. Deleting offers the same scope choice. An occurrence skipped under completion-based repeat advances the series from the skip date so it does not stall.
- **SecondBrain rule:** Monthly recurrence anchored on a day absent from a shorter month uses that month's last day; yearly Feb 29 uses Feb 28 in non-leap years. Timezone changes preserve the intended local clock time in the rule's timezone. Upcoming and Calendar derive from the same recurrence engine, avoiding duplicate display for one occurrence.

### Reminders and local notifications

- **Reference and user confirmation:** Setting one or several reminders requests notification permission and schedules local notifications. The user receives an alarm-like phone notification. The visible choices include on time, 5/15/30 minutes before, 1 hour, 1 day before, and a custom days/hours/minutes offset (`35708`, `35717`). The underlying Android scheduling API is not known and is not specified here.
- **SecondBrain rule:** Request permission when the first notification reminder is enabled, with a short explanation. Saving the task/event does not depend on permission. If permission is denied, keep the reminder rule but mark alerts as disabled and provide a route to system settings; do not claim a notification will fire.
- **SecondBrain rule:** With permission, schedule notifications locally for future task/event occurrences, update them after edits/moves/completion, and restore schedules after restart or device reboot where the platform permits. An alert identifies the item, scheduled time, and home project/Inbox. Opening it opens the item. Multiple offsets produce separate alerts and duplicate offsets are deduplicated.
- **SecondBrain rule:** On Android, show a prominent notification with sound/vibration when the OS and user settings permit; opening it opens the item editor. Avoid promising full-screen alarm behavior or exact delivery. On web, use browser notifications only while the app is open and permission/platform support exist. Browsers cannot deliver scheduled notifications in the background; if unsupported or denied, show reminders in-app and clearly label that background alerts are unavailable. A date-only task or all-day event reminder uses 09:00 in the device's local time zone.

## 5. Notes, files, saved links, and events

| Type | Content and creation | Detail, errors, and recovery |
| --- | --- | --- |
| Note | **Reference:** full-screen editor with text, image, camera, and formatting controls (`35631`). **SecondBrain rule:** rich text supports headings, paragraphs, bold/italic/underline/strike, lists, checklists, quotes, code, links, and embedded images; the first nonempty text line supplies the list title unless the user enters an explicit title. | Save through the visible check action; keep a local draft while editing and recover it after interruption. X on a changed draft offers Keep editing, Save, or Discard. Images remain part of the note but also use file storage; remove an embedded image without deleting an independently linked file. |
| File | **Reference:** capture by camera, photo library, or device file; project Files shows thumbnails and storage usage (`35632`, `35637`). **SecondBrain rule:** keep original bytes and metadata, show image/PDF previews when supported, allow rename, open, share/export, move, link, and delete. | Show upload/copy progress, type, size, and a fallback icon if preview cannot be generated. A failed import leaves no half-created file record; retry is available. If bytes are missing, preserve metadata with a clear repair/remove state. Storage usage counts stored bytes once even if the file is linked many times. The initial local client imports one image or device file at a time, previews images and PDFs in-app, and saves an exported copy through the platform/browser picker; other formats show metadata and a save-copy action. File deletion removes the embedded image from notes and deletes otherwise-empty image-only notes; deletion can be undone locally. The current Files list reports its stored-byte total; a device/browser capacity estimate remains open because a consistent cross-platform value has not been selected. |
| Link | **Reference:** URL, optional title/description, paste action, and a preview card (`35633`, `35638`). **SecondBrain rule:** require a valid http/https URL; title/description may be edited independently of fetched metadata. | Save immediately even offline with a fallback domain/icon. Fetch title, image, favicon, and description best-effort; metadata failure never blocks saving. Browser cross-origin policy may prevent fetching some sites, so keep the fallback and allow Retry preview. Provide Open externally, Copy URL, Edit, Move, Link, and Delete. Reject unsupported or malformed URLs before opening. |
| Event | **Reference:** title/description, all-day, start/end date and time, repeat, reminders, color/shade (`35634`, `35635`). Home Calendar creation defaults Project placement to Inbox and offers existing projects (`35831`, `35835`). | **SecondBrain rule:** title and start/end are required; end must follow start. All-day events use inclusive displayed dates and do not require clock times. Timed events retain a timezone. Allow edit, duplicate, move, link, and delete. Event recurrence edits offer one occurrence or series. Events have no Done status; cancellation is a separate state that can be shown or hidden. |

- **User decision:** Notes, files, links, and events may exist independently within a project or Inbox and may also be linked to tasks. A link is a relationship, not ownership. The same saved file or URL may be linked from several tasks without copying it.
- **SecondBrain rule:** Deleting a note, file, link, or event removes relationships and its own stored content. Deleting a file also deletes its bytes only after confirmation; exporting or backing it up is offered when appropriate. All deletion actions show undo when locally reversible.
- **SecondBrain rule:** File and note size limits are determined by available device/browser storage rather than an artificial plan limit. Before a large import, show required space when known. A failed storage operation never removes the original user file.

## 6. Inbox, Library, Upcoming, and Calendar

### Inbox

- **Reference:** Inbox offers Tasks, Notes, Files, and Links capture cards with a “Capture first, organize later” purpose (`35672`). Items may remain unassigned. Long-press offers Select, Move to…, Add to Task, and Delete; Move to Project shows Inbox and projects grouped by area and confirms the move (`35723`–`35725`).
- **User decision:** Add an **Events** card to SecondBrain's Inbox. Each card opens a list of only unassigned items of that type, with count, search, add, open/edit, select, move, link-to-task, and delete actions. The added card follows the reference card styling. An Inbox event still appears in Calendar and Upcoming; those are views of one event, not copies.
- **SecondBrain rule:** Multi-select supports Move, Link to Task when eligible, and Delete with item counts. A move to a project preserves item identity and related content. Project selection uses the grouped picker; folder selection may follow when relevant. Confirmation describes the destination and any project-tag conversion. Undo is available after a move.
- **SecondBrain rule:** An empty category shows its add action and a concise empty message. An Inbox item without a date remains in Inbox and Library/search but does not occupy a timed Calendar slot. An Inbox task with a due date or event with a start date appears in Upcoming regardless of project assignment.

### Library and search

- **User decision:** Notes, Files, and Links assigned to projects must be accessible across projects. **SecondBrain rule:** the Library has three tabs for these types, project/area/Inbox filters, type-specific sorting, search, and an item count. Each result shows its home location. Library actions modify the original record.
- **SecondBrain rule:** Search is case-insensitive and finds titles, visible note text, descriptions, URLs, tags, project/area names, and file names. Results can be filtered by type, area, project, date, and status where relevant. Archived content is excluded unless explicitly enabled. Empty and no-result states distinguish no data from no matches.

### Upcoming

- **Reference:** Upcoming groups dated items under day headings with counts, task/event rows, project labels, search, and project/area/type/priority filters (`35671`). A dated Inbox task appears there, as the user verified.
- **SecondBrain rule:** Show overdue active tasks first under Overdue, then Today and future dates in chronological order. Date-only tasks and all-day events show All Day; timed items sort by time, then title. Undated tasks live in a No date group after dated sections. Completed/Skipped tasks and cancelled events are hidden by default and accessible through a status filter.
- **SecondBrain rule:** Recurring items show each due occurrence once. Rows identify Inbox or the owning project. Priority filtering applies to tasks; event rows remain available when the type filter includes events. Search and filters combine with logical AND; Clear filters restores the full list. Counts reflect the visible filtered rows.

### Home and project Calendar

- **Reference:** Home Calendar offers Day, 3-Day, Week, and Month (`35822`–`35826`), a go-to-now control that moves date and time to now (user verified), and + for Task or Event (`35827`). The first three views have a date strip, all-day row, timed grid, selected-day tint, and current-time line. The timed grid spans all 24 hours, from 00:00 through 23:59, with inset spacing above the first row and below the final row. Today is marked blue; a selected non-today date is black. In 3-Day view the selected date and following two days have a light gray rounded band (`35948`). Month uses a Monday-first grid and can scroll into following months. The home view includes Inbox and project records.
- **SecondBrain rule:** The same four view modes are available in a project Calendar, scoped to that project. Home Calendar has optional project, area, type, and status filters; project Calendar has type/status filters. Switching views preserves the selected date and filters. Go to now selects today and scrolls the time grid to the current time; in Month it scrolls to the current month and highlights today.
- **SecondBrain rule:** A date-only task and all-day event occupy an all-day row. Timed tasks appear as compact entries at their due time. Timed events span their start-to-end interval; overlapping events sit side by side. Multi-day events span dates in Month and all-day rows. Tasks and events open their original detail on tap.
- **SecondBrain rule:** Tapping a date in the top strip selects it. Swiping horizontally changes the visible date window; vertical scrolling changes visible hours. Tapping a Month date opens Day view for that date. Long-pressing empty time opens Task/Event choice with the selected date/time filled. Dragging a timed item proposes a new time/date; resizing an event proposes a new end. Show a confirmation or Undo after a change. Accessibility controls offer equivalent edit actions without dragging.
- **SecondBrain rule:** Header + opens the reference Task/Event creation sheets. Placement defaults to Inbox from home and to the current project from a project Calendar; it may be changed. When launched from a selected date, prefill that date. For a selected hour slot, prefill its time; otherwise choose the next whole hour for a new timed event. These defaults are editable before saving.

## 7. Specialized project types

These are complete-target functional designs based on Brainee's public descriptions. Detailed screens were not supplied, so the rules below are **SecondBrain designs**, not claims about exact Brainee UI.

### Trip

- A Trip project retains all standard project content and adds a cover photo, destination, optional start/end dates, and a countdown to start. Date range validation requires end on or after start.
- Itinerary groups existing tasks, events, places, and saved notes by a selected travel day. Entries are typed references to the original records, so editing the original is reflected in the itinerary and removing the itinerary reference leaves the original item intact. An item can appear on multiple days but only once per day. New entries are chosen from the Trip's saved content; the day picker uses the optional Trip date range when present. Deleting a referenced record removes its itinerary entries, and undoing that deletion restores them. Itinerary dates and references remain stored if the project type changes.
- A place has a name, optional address or map link, coordinates, notes, and related files/links. Places can be added to one or more travel days through itinerary references.
- Packing list uses checkable items with optional quantity/category and progress. Documents, photos, links, and notes use the same underlying file/link/note records as General projects. A Trip may be switched to General or Journal without losing these records or its specialized data.

### Journal

- A Journal project retains standard content and adds dated entries with rich text, optional mood, photos, and linked items. Entries are ordered newest first in a timeline; a Calendar view opens entries on a date.
- Mood uses one user-selected value per entry from an editable small set. A daily streak counts consecutive local calendar dates with at least one saved entry. Multiple entries on one date count once. Missing a date breaks the active streak; past streak history is preserved.
- Charts summarize entry frequency and mood over a selectable period without implying medical interpretation. Deleting an entry updates counts and charts. Switching project type preserves entries and returns them when Journal is restored.

## 8. Capture, utility, and accessibility

- **Reference descriptions:** Android share-sheet import, app-icon quick actions, a widget, tags, dark theme, and multi-select are part of the intended full functional target.
- **SecondBrain rule:** Android sharing accepts text, URLs, images, PDFs, and supported files. It opens a small capture sheet with detected type, optional title, and Inbox/project destination; cancellation returns to the source app without saving. App-icon shortcuts open quick Task, Note, and Link capture. A home widget shows the next dated tasks/events and opens the app or a selected item; actions require a valid local workspace.
- **SecondBrain rule:** Light and dark themes use equivalent hierarchy, contrast, status colors, and selection states. Respect system theme by default and allow manual light/dark override. Settings offer standard, large, and largest text sizes while preserving the operating system's own text scaling. Screen-reader labels include the action and selected state; keyboard focus follows visual reading order. Status and priority remain identifiable through text, icon/shape, or semantics and never rely on color alone.
- **User decision:** English is the primary language and Persian/Farsi is the second. **SecondBrain rule:** all first-party UI strings, validation, notification text, and accessibility labels are localized. Persian uses right-to-left layout, mirrored navigation where appropriate, and locale-aware text input. User content is never translated automatically. Language can follow the system or be chosen independently.
- **User decision:** Gregorian date display is the default in both languages; Jalali display is optional and selected in Settings. **SecondBrain rule:** date storage uses calendar-independent instants or local dates. Changing the display calendar or language does not alter due dates, event times, recurrence, or reminders. Date pickers, month headings, day labels, and formatted dates follow the chosen display calendar; selecting a Jalali date resolves to the same underlying day. Monthly/yearly recurrence uses Gregorian calendar intervals even when dates are displayed in Jalali; a distinct Jalali recurrence rule is outside the current product contract. Timezone and 12/24-hour settings are independent.

## 9. Local data, backup, and later accounts

- **User decision:** Initial Android and web installations each keep their own local data. The app works without an account or network for core records, search, Calendar, and reminders where the platform supports them. There is no automatic Android-web sync before the backend.
- **User decision:** Full local export/import is required before backend accounts exist. **SecondBrain rule:** an export includes all active and archived areas, projects, folders, content, recurrence and reminder rules, item relationships, tags, journal/trip data, language/calendar/appearance preferences, settings needed to interpret dates, and original file bytes. The export is a portable, versioned backup that can be imported on Android or web. Show date, version, item counts, and size before export/import.
- **SecondBrain rule:** Export writes to a user-chosen destination and reports success only after the complete file is available. Import validates format and integrity before modifying local data. Restore into a populated workspace requires explicit **Replace local data** confirmation; create a recoverable safety copy first. A failed or interrupted import leaves the existing workspace unchanged. Password protection may be offered, but the app must clearly state when an export is unencrypted.
- **SecondBrain rule:** Deleting local app data or browser storage may remove the only copy if no backup exists. The Settings data section shows the latest successful backup date and a clear Export action. No subscription or cloud account is required to export or import.
- **User decision:** A later backend adds accounts and multiple private user workspaces. **SecondBrain rule:** registration/sign-in/sign-out, account recovery, and account deletion must be documented before backend development. When a user first signs in, offer to upload their existing local workspace, keep it local, or cancel. Never silently replace local content. Future sync must queue offline edits, surface unrecoverable conflicts, and preserve a retrievable copy of conflicting content. Shared projects and real-time collaboration are outside the current product contract.
- **Architecture constraint:** UI and application actions depend on repository, file storage, reminder, and backup contracts, not concrete local or remote implementations. Stable IDs and explicit ownership make account migration possible. Specific packages, database, API shape, authentication provider, and backend stack remain technical choices for later.

## 10. Standard states and validation

The following are **SecondBrain rules** for every applicable screen, including features whose reference error screens were unavailable.

| State or action | Required behavior |
| --- | --- |
| Empty | Explain what belongs here and show a direct create/capture action. Inbox category lists, project tabs, Library, search, Upcoming, and specialized views each have distinct empty text. |
| Loading | Show progress without blocking navigation unnecessarily. File imports, previews, metadata fetches, backup, and future sync report stage and completion or failure. |
| Invalid form | Preserve entered content, identify the field, explain the fix, and focus it. Titles cannot be blank; event end must follow start; URL must be valid; recurrence must have a positive interval. |
| Offline | Local records remain editable. Link metadata, remote pages, account actions, and future sync show a retryable offline state. A saved link can lack a preview. |
| Storage failure | Do not claim a save succeeded. Keep the draft and original source file, show the error, and offer Retry or Export where possible. |
| Permission denied | Keep the reminder or capture intent visible, explain the missing permission, and link to device/browser settings. Core tasks and events still save. |
| Destructive action | Name the affected area/project/items and count. Offer Cancel and a clearly labeled action. Reversible actions expose Undo; permanent project deletion and workspace replacement require stronger confirmation. |
| Concurrent change later | When account sync is added, do not silently discard local edits. Surface conflicts with both versions available for recovery. |

- Date-only items use the selected display calendar for labels, but their saved date remains stable across language and timezone changes. Timed events retain timezone context; display them in the viewer's timezone with the original timezone accessible in detail.
- A repeated action or retry must not create duplicate items, relationships, reminders, or imported files. Use the same stable record after a move or edit. Derived lists such as Upcoming, Library, and Calendar read from the same underlying records.
- Counts, progress, storage usage, and badges update after create, edit, move, archive, completion, import, and delete. Filters never alter underlying records.

## 11. Review and acceptance scenarios

The complete specification is ready for development planning when these scenarios can be traced through the domain model, screens, and rules above:

1. Create Work and Personal areas, create a project with no area, move it into Work and back, archive and restore it, then delete an area without losing its projects.
2. Capture a dated task, a note, a file, a link, and an event in Inbox. Verify dated items appear in Upcoming/Calendar, all items remain in their Inbox cards, and moving any item to a project preserves its identity and relationships.
3. Link one file to two tasks in different projects. Open it from either task and from Library. Unlink it from one task without removing it from the other or its home project.
4. Complete a due-date recurring occurrence and a completion-date recurring occurrence. Verify their next dates differ according to their rules and that completed history remains visible.
5. Deny notification permission, save a reminder, grant permission later, and verify alert state and local scheduling recover without losing the task or event.
6. View the same dated Inbox and project records in Upcoming and the four Calendar layouts. Switch language and Gregorian/Jalali display without changing stored dates or recurrence.
7. Create Trip itinerary and packing content and Journal entries, then switch project types and back without losing shared or specialized data.
8. Export a full local backup including file bytes, restore it on the other supported platform, and verify IDs, links, archived projects, recurrence, and media survive. A failed import must leave the existing workspace intact.
9. At later account introduction, preserve existing local data through an explicit migration choice and keep private workspaces separated by account.

The [feature catalog](feature-catalog.md) remains the evidence inventory, [screen map](screen-map.md) and [visual reference](visual-reference.md) remain the appearance guide, and [domain model](data-model.md) records entity relationships. This specification gives the intended behavior where the reference is silent. Review feedback may change a SecondBrain rule; record that change here and in the [development roadmap](development-roadmap.md).
