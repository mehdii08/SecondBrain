# Behavior checks before implementation

The documentation is sufficient to plan the product and domain boundaries. These checks are for interactions that public descriptions and current screenshots do not define precisely. They can be answered by inspecting Brainee as the relevant screen is prepared for development.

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
3. Is there a Kanban board in the current app? The initial description mentioned one, but neither screenshots nor official descriptions show it.
4. Is there an app-wide collection of notes, files, and links already assigned to projects, or only project tabs and Inbox?

## Later feature detail

1. Which Trip and Journal features should SecondBrain include, and when?
2. What calendar views and drag operations are present in the Android app version being used?
3. Should quick capture, Android share-sheet import, widgets, dark mode, and import/export be part of the eventual feature set?

## Resolved decisions

- Android is first, web second; desktop web centers the mobile UI.
- Android and web keep separate local data until the backend exists.
- Accounts and multi-user support come with the later backend.
- Inbox items may remain unassigned indefinitely, according to Brainee's official site.
