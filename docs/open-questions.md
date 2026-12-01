# Behavior checks for documentation

These are interactions that public descriptions and current screenshots do not define precisely. Resolve them through Brainee inspection or an explicit SecondBrain design decision before finalizing the comprehensive documentation. Development phases will be discussed after the documentation is reviewed.

## Task workflow

1. How does the completion control relate to Done status? The status menu is now documented.
2. Is there a separate start or scheduled date in addition to the task's due date? The screenshots show separate date and time pickers, but not a second kind of date.
3. What happens when a recurring task is completed or edited? Custom repeat type/frequency and custom reminder offsets are now documented.
4. How are subtasks edited and completed, and can a task have multiple linked items of the same type?
5. Is a task's icon or color editable, or are those project/event properties only?

## Inbox and Upcoming

1. Does a dated Inbox task also appear in the home Calendar? The user confirmed it appears in Upcoming.
2. Can an Inbox item be moved into a folder, and does moving keep the same date, tags, links, and attachments? The project move flow is now documented.
3. Where do overdue and undated tasks appear in Upcoming, and which events/occurrences are shown?

## Organization and navigation

1. How are nested folders created and navigated? Can all content types be placed in them in the Android app?
2. How are records linked to one another? Can links be many-to-many across projects?
3. Is there an app-wide collection of notes, files, and links already assigned to projects, or only project tabs and Inbox?
4. What fields and actions are available when creating, editing, reordering, or deleting an area?
5. How are projects edited, moved between areas, reordered, archived, or deleted? What happens to their content?
6. How is a project's progress ring or completion fraction calculated?

## Notes, files, and links

1. What formatting controls and content blocks does the Android note editor expose? How are title, autosave, embedded images, and linked items handled?
2. What file formats, size limits, preview actions, rename/move/delete actions, and failure states exist?
3. What happens when a link URL is invalid, offline, or has no metadata? How are a saved link's title/description and preview updated?

## Events and Calendar

1. How are events edited, completed or cancelled, deleted, and linked to other items?
2. What happens when an event ends before it starts, spans multiple days, repeats, or crosses time zones?
3. Which views exist in the Android home and project Calendars? How are tasks, events, all-day entries, and Inbox tasks displayed?
4. What drag-to-create, move, or resize interactions are available, and what confirmation/undo behavior follows them?

## Later feature detail

1. What are the detailed Trip and Journal screens and interactions in the Android app? The eventual product is intended to include the full functional feature set.
2. What are the exact quick-capture, Android share-sheet, widget, and dark-mode interactions? Is import/export present in the reference app?
3. What app-wide search, sorting, multi-select, drag reorder, and settings screens exist?
4. Should free-plan limits, premium subscriptions, or other reference-app commercial behavior be included? This is separate from documenting the functional features.

## Resolved decisions

- Android is first, web second; desktop web centers the mobile UI.
- Android and web keep separate local data until the backend exists.
- Accounts and multi-user support come with the later backend.
- Inbox items may remain unassigned indefinitely, according to Brainee's official site.
