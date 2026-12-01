# Behavior checks before implementation

The documentation is sufficient to plan the product and domain boundaries. These checks are for interactions that public descriptions and current screenshots do not define precisely. They can be answered by inspecting Brainee as the relevant screen is prepared for development.

## Task workflow

1. What fields and actions appear when opening an existing task? Capture the detail and edit views, including subtasks and linked items.
2. Are a task's scheduled date/time and due date separate? What does each put on the Calendar and Upcoming list?
3. How do repeat rules and multiple reminders work? What happens when a recurring task is completed or edited?
4. Is a task's icon or color editable, or are those project/event properties only?

## Inbox and Upcoming

1. Does a dated task still in Inbox appear in Upcoming and the home Calendar?
2. How is an Inbox item moved into a project or folder? Does it keep the same date, tags, links, and attachments?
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
