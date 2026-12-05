# Product requirements (working specification)

The goal is a Flutter application for Android and web that closely follows the supplied Brainee reference screens and behavior. The [complete product specification](product-specification.md) defines intended behavior, including explicit SecondBrain rules where the reference is silent; this document is a short requirements summary. The [feature catalog](feature-catalog.md), [interaction evidence](interaction-spec.md), and [screen map](screen-map.md) provide traceability. Release phases will be discussed only after documentation review.

## Areas and projects

- Create areas and projects from the Projects screen.
- Show projects grouped by area and independent projects under `Unsorted projects`.
- Expand and collapse area groups; show the project count for each group.
- Allow a project to be created without an area and moved into or out of an area later.
- Create a project with name, type, area, status, due date, icon, color, and shade. Match the reference form and status options.
- Show General, Trip, and Journal project types. Trip and Journal behavior is defined in the complete specification as SecondBrain design where screenshots are unavailable.

## Project workspace

- Open a project to see Tasks, Notes, Files, Links, and Calendar tabs.
- The project add menu creates a Task, Note, File, Link, or Event in that project.
- Show counts in section headers where the reference screens do.
- Keep project content associated with its project, with optional task association for notes, files, links, and events. Tasks, notes, files, links, and events may first exist without a project in Inbox; the user confirmed Calendar-created events save there.

## Tasks

- Create and complete tasks inside a project or Inbox.
- Capture a title, description, date, priority, folder, tags, files, and links through the quick task form shown.
- The task detail shows status, priority, separate date and time controls, repeat, reminders, subtasks, and related content. Match the options in [task workflow evidence](task-workflow.md).
- Task status options are To Do, In Progress, Done, and Skipped. Custom repeat can follow due dates or completion date; custom reminders use a day/hour/minute offset.
- Display a task's scheduled time, priority, and tags in the task list when present.
- Show dated tasks in the project calendar.
- Support subtasks, recurring tasks, and reminders as defined in the complete specification. Completing one recurring occurrence keeps the series active; due-date and completion-date rules calculate the next date differently.

## Notes, files, links, and events

- Create and view project notes. The reference editor offers freeform text, images, camera input, and formatting controls.
- Add project files from camera, photo library, or device files; show previews and storage usage as in the reference.
- Save links with URL, optional title, and optional description. The reference offers URL metadata autofill.
- Create events with title, description, all-day setting, start/end date and time, repeat, reminders, color, and shade.
- Show project content in its matching tab and assigned notes, files, and links in the app-wide Library, accessible from the Projects screen header.

## Navigation and calendars

- Home navigation: Projects, Upcoming, Inbox, Calendar.
- Project navigation: Tasks, Notes, Files, Links, Calendar.
- Provide app-wide access to notes, files, and links across projects through a Library entry in the Projects screen header, alongside project-specific tabs and unassigned Inbox views. Preserve the observed four home destinations.
- The project calendar shows dated tasks on a time grid. Whether it shares all home Calendar views needs more evidence.
- The home Calendar shows project tasks and dated Inbox tasks together. Date-only tasks occupy an all-day row; timed tasks appear in the time grid, as shown in `35822.jpg`.
- The home Calendar offers Day, 3-Day, Week, and Month layouts. Day, 3-Day, and Week show timed columns; Month shows compact entries in date cells and continues into the next month (`35823.jpg`–`35826.jpg`). Event rendering and navigation gestures follow the explicit SecondBrain rules in the complete specification.
- The home Calendar's go-to-now control scrolls both the date and time to the present position, as confirmed by the user.
- The home Calendar's add menu offers Task and Event (`35827.jpg`). Task opens the usual quick task sheet; Event opens the usual event sheet. Project placement defaults to Inbox and may be changed to an existing project before saving (`35831.jpg`). Dated items left in Inbox appear in Calendar and Upcoming but not Projects, as confirmed by the user.

## Upcoming and Inbox

- Upcoming groups scheduled items by date across projects. Each date section shows a count, and rows identify their project.
- Upcoming offers project, area, and type filters in the reference screen. A further flag filter is partly visible. Search and an add action also appear in the toolbar.
- The screenshot shows a dated task and all-day rows that appear to be events. Brainee's App Store description confirms Upcoming lists tasks and events and mentions Overdue and No date groups. The user confirmed that an Inbox task with a due date appears in Upcoming. SecondBrain's grouping, recurrence, and completion behavior follows the complete specification.
- Inbox is a capture space with Tasks, Notes, Files, Links, and **Events** cards in SecondBrain. The Brainee reference shows only the first four (`35672.jpg`); Events is an intentional SecondBrain addition so unassigned events can be found, created, opened, and moved to a project. Captured items can exist without a project and later be moved into one.
- The Inbox Tasks category has its own add action, as shown in `35718.jpg`.
- Long-press an Inbox item to access Move to…. Show a destination sheet with projects grouped by area, then confirm the move. The user verified this interaction applies to all Inbox item types. See [Inbox workflow evidence](inbox-workflow.md).
- Preserve the reference's `Capture first, organize later` purpose and empty-state message. Brainee's official site says items may stay in Inbox indefinitely.

## Reminders, languages, and backup

- Request notification permission when a reminder is first enabled and schedule local notifications for permitted alerts. Keep the task/event and reminder rule if permission is denied, with a clear disabled-alert state and settings link. Do not assume a particular Android scheduling API.
- Provide Persian and English UI, with Persian and right-to-left layout as the default. Jalali date display is the default and Gregorian remains available. Display preferences do not change stored dates or reminder schedules.
- Provide full export/import of local records and original file bytes on Android and web. Validate imports before replacing local data, preserve a recoverable safety copy, and leave the workspace unchanged on import failure.

## Platform and data

- Use one Flutter codebase, targeting Android first and web second.
- Read and write through data-source interfaces so local storage can be replaced or complemented by backend APIs later.
- Start with local data and no account flow. Design entity ownership and identifiers so future accounts and multi-user storage can be added without changing the product model.
- Store Android and web data locally and independently in the initial version. There is no automatic cross-device sync; the user can transfer a full backup manually.

## Web presentation

- On a phone browser, let the application fill the available screen like the Android layout.
- On a desktop browser, center a mobile-sized application canvas on an otherwise empty, neutral background.
- Use a phone-like target proportion of approximately 9:19.5, up to about 430 by 932 logical pixels. Scale the canvas down as needed to fit smaller browser windows; content inside it should remain scrollable.
- Keep the same mobile navigation and screen composition on web. A separate desktop layout is outside the current scope.

## Review criteria

- Every implemented screen should be compared with its saved Android reference screenshot for layout, type scale, colors, icons, and interaction states.
- Area/project moves and Inbox-to-project moves should preserve the content and its stable identity.
- Local data must survive closing and reopening the app or browser on the same installation.
- Android and web may contain different local data until backend sync is developed.
- Features without enough reference interaction evidence follow the explicitly labeled SecondBrain rules in the [complete specification](product-specification.md). [Open behavior checks](open-questions.md) track reference-only uncertainties and future refinements, not an endless screenshot gate.
