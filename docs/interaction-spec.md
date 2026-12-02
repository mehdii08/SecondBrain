# Interaction specification

This document records observed Brainee interaction flows. It is intentionally explicit about steps not shown in the reference; **Open** here means Brainee evidence is missing, not that SecondBrain lacks a rule. The intended behavior is defined in the [complete product specification](product-specification.md). **Seen** means the interaction is visible in a saved screenshot; **Confirmed** means the user tested it; **Described** means it appears in the [Brainee public descriptions](reference-research.md). Screenshot files are listed in the [index](screenshots/README.md).

## Shared interaction patterns

- Top-right plus buttons open context-specific creation menus. The Projects screen offers Project and Area (`35621`); a project offers Task, Note, File, Link, Event (`35629`).
- Creation and selection forms commonly appear as bottom sheets with a drag handle, close control, centered title, and blue circular confirmation button (`35622`–`35624`, `35707`–`35712`).
- Date selection uses a calendar dialog with month navigation and Cancel/OK (`35625`, `35704`). Time selection uses a 24-hour clock dialog in the observed device setting (`35705`).
- Some actions use an additional confirmation dialog: moving an Inbox item to a project does (`35725`). No general rule for destructive actions has yet been observed.

## Areas and projects

### Browse projects

1. Open the Projects home tab.
2. View independent projects under **Unsorted projects** and area-owned projects under their area headers (`35617`).
3. Use header chevrons to expand or collapse groups; count pills show project counts.
4. Open a project row to enter its project workspace (`35627`).

**Open:** project ordering, drag gestures, project long-press menu, and how area creation/editing works.

### Create a project

1. Tap plus on the Projects screen and choose Project (`35621`).
2. Choose a type. General, Trip, and Journal are available; more types are marked Coming soon in the reference (`35622`).
3. Enter project name and choose No area or an existing area (`35623`).
4. Choose status from Idea, Planned, In Progress, Completed, Cancelled (`35624`). Optionally choose a due date (`35625`).
5. Choose an icon (`35626`), color, and shade (`35623`).
6. Tap the blue confirmation control to save.

**Open:** required-field validation, default icon/color, what the save action does when name is empty, project edit and delete flows, and type-specific follow-up forms.

## Task lifecycle

### Add a task

1. From a project Tasks tab or its add menu, open the quick task sheet (`35630`, `35703`). Inbox Tasks also has an Add Task action (`35718`).
2. Enter title and optional description. The quick sheet exposes Date, Priority, Folder, Tags, Files, and Links actions.
3. Date and time use separate pickers (`35704`, `35705`). Priority choices are High, Medium, Low, No Priority (`35706`).
4. A project folder picker offers Unsorted for direct placement or Add folder (`35709`). Tag selection separates Project Tags and Global Tags (`35710`).
5. File and link actions can select existing items or create new ones inside a `Link Items` picker (`35711`, `35712`).
6. Tap the blue arrow action to create the task.

**Open:** title validation, exactly when the time control appears, and whether the creation form can set repeat/reminders before the task is saved.

### View or edit a task

1. Tap a task row to open the detail sheet (`35702`).
2. The sheet shows completion control, title, description, status, priority, date, time, repeat, reminder count, and tags.
3. Open status choices To Do, In Progress, Done, Skipped (`35714`). Open repeat choices Never, Every day, Every weekday, Every week, Every month, Every year, Custom (`35707`).
4. Custom Repeat chooses **By Due Dates** or **By Completion Date** and every N days/weeks/months in the visible frequency picker (`35715`, `35716`).
5. Open reminder choices None, On time, 5/15/30 minutes before, 1 hour before, 1 day before, or Custom (`35708`). Custom reminder sets an offset in days, hours, and minutes (`35717`).
6. Expand Sub-tasks and use Add Sub-task. Expand Related Content, filter by All/Notes/Events/Files/Links, or use Link existing (`35702`).

**Open:** save timing, completion versus Done status, repeat occurrence behavior, multiple reminder selection, subtask controls, and same-type link limits. See [task workflow evidence](task-workflow.md).

## Inbox lifecycle

### Capture and find an item

1. Open the Inbox home tab, then choose Tasks, Notes, Files, or Links (`35672`).
2. Create an item in that category without assigning a project. The official site says it can remain in Inbox indefinitely.
3. A task given a due date appears in Upcoming even while in Inbox, as the user verified.
4. From the home Calendar, Task and Event use their usual creation sheets. Project placement defaults to Inbox and can be changed to an existing project (`35831`). An item saved in Inbox appears in Calendar and Upcoming when dated, not in Projects. Brainee's Inbox home screen only shows Tasks, Notes, Files, and Links; SecondBrain adds an Events card for unassigned events.

### Move an item into a project

1. Long-press an Inbox item (`35723`).
2. Tap Move to… in the context menu. Other visible options are Select, Add to Task, and Delete.
3. Choose a project in the bottom sheet. It groups destinations by area and has Unsorted projects (`35724`).
4. Confirm the named destination and item count in the confirmation dialog (`35725`).
5. The item appears in the chosen project, according to the user's observation. This works for all Inbox item types.

**Open:** multi-select, folder destinations, whether item metadata and links are preserved, and Add to Task behavior. See [Inbox workflow evidence](inbox-workflow.md).

## Project content creation

### Note

Open New Note from a project. Enter freeform content in the full-screen editor. The bottom toolbar has image, camera, and formatting actions (`35631`). **Described:** headings, lists, checklists, code, images, and links. **Open:** complete formatting toolbar, title derivation, autosave, and linked-item actions.

### File

Choose File from a project. Upload Files offers Take Photo, Photo Library, and Files (`35632`). The Files tab shows a thumbnail and storage usage (`35637`). **Open:** supported formats, progress/error states, preview, move, and removal.

### Link

Choose Link from a project. Paste or enter a URL; title and description are optional (`35633`). The reference says those fields may fill from the URL. The Links tab displays a preview card (`35638`). **Open:** invalid URL, offline fallback, metadata refresh, and edit behavior.

### Event

Choose Event from a project or from home Calendar +. Enter title and optional description, toggle All Day, set start/end date and time, repeat, reminders, color and shade (`35634`, `35635`). On the Calendar route, Project placement defaults to Inbox (`35831`). Tapping that row opens the Move to Project sheet with Inbox, projects grouped by area, and Unsorted projects (`35835`); choose an existing project to change placement. **Open:** whether choosing a destination closes the sheet immediately or asks for confirmation, validation when end precedes start, time-zone selection, recurrence exceptions, and edit/delete screens.

## Planning surfaces

### Upcoming

Open Upcoming from the home bar. Rows are grouped under dated headings with counts, show the item's project, and include tasks and apparent all-day events (`35671`). Project, area, type, and priority filters, search, and add are visible or publicly described. **Confirmed:** dated Inbox tasks appear here. **Open:** overdue/no-date groups, recurring occurrence presentation, ordering within dates, and completion behavior from this list.

### Project and home Calendar

The project Calendar displays a time grid with a dated task (`35640`). The home Calendar view menu (`35823`) offers Day, 3-Day, Week, and Month, with 3-Day checked in the captured state. Selecting a view changes the layout (`35822`, `35824`–`35826`). The first three show a date strip, all-day row, time grid, selected date, and current-time line; Day has one wide column, 3-Day has three, and Week has seven. The Month view has a Monday-first grid and continues into the following month. A date-only Inbox task and a timed project task appear in the home Calendar, confirming Inbox tasks can appear on both Upcoming and Calendar. **Confirmed by the user:** the other header icon scrolls both date and time to now. Tapping **+** shows Task and Event choices (`35827`) and opens their usual creation sheets. Project placement defaults to Inbox and can be changed to an existing project (`35831`). See [calendar workflow evidence](calendar-workflow.md). **Open:** selected date/time prefill, navigation and gesture details, event and recurring-item rendering, and project Calendar view options.

## Specialized project types and quick capture

Brainee publicly describes Trip and Journal project views, share-sheet import, app-icon quick actions, widgets, search, theme switching, drag reorder, and multi-select. The saved screenshots do not yet define their full flows. They are tracked in the [feature catalog](feature-catalog.md) and [open behavior checks](open-questions.md) rather than assigned to development phases.
