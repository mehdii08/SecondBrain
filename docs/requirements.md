# Product requirements (working specification)

The goal is a Flutter application for Android and web that closely follows the supplied Brainee reference screens and behavior. The [complete feature catalog](feature-catalog.md) defines the eventual functional scope; this document summarizes product requirements. The [interaction specification](interaction-spec.md), [screen map](screen-map.md), and [open behavior checks](open-questions.md) carry the details and missing evidence. Release phases will be discussed only after the comprehensive documentation is reviewed.

## Areas and projects

- Create areas and projects from the Projects screen.
- Show projects grouped by area and independent projects under `Unsorted projects`.
- Expand and collapse area groups; show the project count for each group.
- Allow a project to be created without an area and moved into or out of an area later.
- Create a project with name, type, area, status, due date, icon, color, and shade. Match the reference form and status options.
- Show the available project types in the reference selector. Brainee's public descriptions outline specialized Trip and Journal views; their detailed behavior still needs documentation.

## Project workspace

- Open a project to see Tasks, Notes, Files, Links, and Calendar tabs.
- The project add menu creates a Task, Note, File, Link, or Event in that project.
- Show counts in section headers where the reference screens do.
- Keep project content associated with its project, with optional task association for notes, files, links, and events. Tasks, notes, files, and links may first exist without a project in Inbox.

## Tasks

- Create and complete tasks inside a project or Inbox.
- Capture a title, description, date, priority, folder, tags, files, and links through the quick task form shown.
- The task detail shows status, priority, separate date and time controls, repeat, reminders, subtasks, and related content. Match the options in [task workflow evidence](task-workflow.md).
- Task status options are To Do, In Progress, Done, and Skipped. Custom repeat can follow due dates or completion date; custom reminders use a day/hour/minute offset.
- Display a task's scheduled time, priority, and tags in the task list when present.
- Show dated tasks in the project calendar.
- Support subtasks, recurring tasks, and reminders to match the reference behavior. Confirm status rules, date semantics, custom recurrence settings, and attachment limits before implementation.

## Notes, files, links, and events

- Create and view project notes. The reference editor offers freeform text, images, camera input, and formatting controls.
- Add project files from camera, photo library, or device files; show previews and storage usage as in the reference.
- Save links with URL, optional title, and optional description. The reference offers URL metadata autofill.
- Create events with title, description, all-day setting, start/end date and time, repeat, reminders, color, and shade.
- Show project content in its matching tab. Cross-project collections were described but their UI location is not yet documented.

## Navigation and calendars

- Home navigation: Projects, Upcoming, Inbox, Calendar.
- Project navigation: Tasks, Notes, Files, Links, Calendar.
- The project calendar shows dated tasks on a time grid. Calendar behavior for events and the home calendar needs more evidence.

## Upcoming and Inbox

- Upcoming groups scheduled items by date across projects. Each date section shows a count, and rows identify their project.
- Upcoming offers project, area, and type filters in the reference screen. A further flag filter is partly visible. Search and an add action also appear in the toolbar.
- The screenshot shows a dated task and all-day rows that appear to be events. Brainee's App Store description confirms Upcoming lists tasks and events and mentions Overdue and No date groups. The user confirmed that an Inbox task with a due date appears in Upcoming. Exact handling of reminders and repeated occurrences still needs confirmation.
- Inbox is a capture space with Tasks, Notes, Files, and Links categories. Captured items can exist without a project and later be moved into one.
- The Inbox Tasks category has its own add action, as shown in `35718.jpg`.
- Long-press an Inbox item to access Move to…. Show a destination sheet with projects grouped by area, then confirm the move. The user verified this interaction applies to all Inbox item types. See [Inbox workflow evidence](inbox-workflow.md).
- Preserve the reference's `Capture first, organize later` purpose and empty-state message. Brainee's official site says items may stay in Inbox indefinitely.

## Platform and data

- Use one Flutter codebase, targeting Android first and web second.
- Read and write through data-source interfaces so local storage can be replaced or complemented by backend APIs later.
- Start with local data and no account flow. Design entity ownership and identifiers so future accounts and multi-user storage can be added without changing the product model.
- Store Android and web data locally and independently in the initial version. No cross-device sync or transfer is required yet.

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
- Features without enough interaction evidence remain in [open behavior checks](open-questions.md) until verified or explicitly designed for SecondBrain.
