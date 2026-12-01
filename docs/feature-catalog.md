# Complete feature catalog

This catalog describes the **eventual functional product**, before any release phases are chosen. SecondBrain should closely follow the Brainee reference on Android and provide the same mobile-sized experience on web. A feature listed here is part of the target product unless the user later changes that decision; some exact interactions still need evidence.

**Evidence labels:** **Seen** = saved screenshot; **Confirmed** = user tested or decided it; **Described** = Brainee's [public site or store listing](reference-research.md); **Open** = precise behavior still needs inspection. Screenshot numbers resolve through the [index](screenshots/README.md).

## 1. Navigation and structure

| ID | Feature | Current evidence and behavior | Detail still open |
| --- | --- | --- | --- |
| NAV-01 | Home navigation | **Seen:** Projects, Upcoming, Inbox, Calendar (`35617`, `35671`, `35672`). | Screen restoration and back behavior. |
| NAV-02 | Project navigation | **Seen:** Tasks, Notes, Files, Links, Calendar (`35627`, `35636`–`35640`). Events are created from the add menu. | Whether the selected tab persists per project. |
| NAV-03 | Add menus | **Seen:** Home Projects offers Project/Area (`35621`); a project offers Task/Note/File/Link/Event (`35629`). | Context-sensitive add menus on other home tabs. |
| NAV-04 | Search and filters | **Seen:** Upcoming search and filter chips (`35671`); task-linked-item picker search (`35711`, `35712`). **Described:** search and tags across the app. | Search scope, sorting, and filter combinations. |

## 2. Areas, projects, and folders

| ID | Feature | Current evidence and behavior | Detail still open |
| --- | --- | --- | --- |
| ORG-01 | Areas | **Confirmed:** Areas group projects and represent life domains. **Seen:** collapsible groups with project counts and color/icon styling (`35617`). | Area creation/edit fields, reorder, delete behavior. |
| ORG-02 | Independent projects | **Confirmed:** A project may have no area and move between areas. **Seen:** Unsorted projects and `No area` choice (`35617`, `35623`). | Move and reorder gestures. |
| ORG-03 | Project creation | **Seen:** type selection, name, area, status, due date, icon, color, shade (`35622`–`35626`). Statuses: Idea, Planned, In Progress, Completed, Cancelled. | Validation, edit/delete, progress calculation. |
| ORG-04 | General projects | **Seen:** Tasks, Notes, Files, Links, Calendar tabs in a project. | Full empty and populated states for each tab. |
| ORG-05 | Nested folders | **Seen:** task folder picker offers Unsorted or Add folder (`35709`). **Described:** folders can nest and hold all five content types. | Folder creation, nesting, navigation, move, and delete screens. |
| ORG-06 | Trip projects | **Described:** itinerary by day, packing list, places, documents, links, photos, notes, cover photo, countdown. | Android screens, item rules, and specialized interactions. |
| ORG-07 | Journal projects | **Described:** dated entries, mood, photos, timeline, streak, charts. | Android screens and entry editing behavior. |
| ORG-08 | Project type switching | **Described:** General, Trip, and Journal types can be switched without deleting content. | Android transition UI and preservation rules. |

## 3. Tasks

| ID | Feature | Current evidence and behavior | Detail still open |
| --- | --- | --- | --- |
| TASK-01 | Quick capture | **Seen:** title, description, date, priority, folder, tags, files, links (`35630`, `35703`). | Required fields and validation. |
| TASK-02 | Detail and editing | **Seen:** title, description, status, priority, date, time, repeat, reminder count, tags, subtasks, related content (`35702`). | Save rules and full edit gestures. |
| TASK-03 | Status and completion | **Seen:** To Do, In Progress, Done, Skipped (`35714`); task rows have a completion circle. | Whether tapping the circle sets Done directly; undo behavior. |
| TASK-04 | Priority | **Seen:** High, Medium, Low, No Priority (`35706`). | Sorting/filtering effects beyond Upcoming's priority filter. |
| TASK-05 | Due date and time | **Seen:** separate date and 24-hour time pickers (`35704`, `35705`). **Confirmed:** a dated Inbox task appears in Upcoming. | Separate start/scheduled date; date-only behavior and timezone rules. |
| TASK-06 | Repeat | **Seen:** Never, daily, weekdays, weekly, monthly, yearly, Custom (`35707`). Custom supports frequency and By Due Dates/By Completion Date (`35715`, `35716`). | What completion/editing does to occurrences; custom options beyond visible picker. |
| TASK-07 | Reminders | **Seen:** None, on time, 5/15/30 minutes, 1 hour, 1 day before, or custom offset (`35708`, `35717`). **Described:** multiple reminders. | Multi-select flow, notifications, behavior when due date/time changes. |
| TASK-08 | Subtasks | **Seen:** task detail has Sub-tasks section and Add Sub-task (`35702`). **Described:** subtasks and checklists. | Nesting depth, ordering, progress, completion inheritance. |
| TASK-09 | Related content | **Seen:** task can show a file and URL link together; tabs include Notes, Events, Files, Links and Link existing (`35702`, `35711`, `35712`). | Same-type multiplicity, cross-project links, unlink behavior. |
| TASK-10 | Calendar placement | **Seen:** dated task on project time grid (`35640`). **Confirmed:** dated Inbox task in Upcoming. | Home Calendar treatment of Inbox tasks, all-day/date-only placement. |

## 4. Notes, files, links, and events

| ID | Feature | Current evidence and behavior | Detail still open |
| --- | --- | --- | --- |
| NOTE-01 | Rich notes | **Seen:** full-screen editor, image/camera/format controls, project list (`35631`, `35636`). **Described:** headings, lists, checklists, code, images, links. | Editing toolbar, autosave, embedded-item storage, note title rules. |
| FILE-01 | File capture | **Seen:** camera, photo library, device files (`35632`); project storage usage and image tile (`35637`). **Described:** PDFs, thumbnails, compression. | File types/size limits, offline preview, rename, delete, export. |
| LINK-01 | Saved links | **Seen:** URL, optional title/description, paste action, project card (`35633`, `35638`). **Described:** fetched title, image, favicon. | Metadata failure/offline fallback, edit and opening behavior. |
| EVENT-01 | Event creation | **Seen:** title, description, all-day toggle, start/end date and time, repeat, reminders, color and shade (`35634`, `35635`). **Described:** timezone-aware scheduling. | Event detail/editing, recurrence exceptions, linked content. |
| EVENT-02 | Event placement | **Seen:** all-day items in Upcoming that appear to be events (`35671`). **Described:** project and home calendar placement. | Exact rendering and interactions on each calendar view. |

## 5. Inbox, Upcoming, and Calendar

| ID | Feature | Current evidence and behavior | Detail still open |
| --- | --- | --- | --- |
| INBOX-01 | Unassigned capture | **Seen:** Tasks, Notes, Files, Links categories and empty state (`35672`, `35718`). **Confirmed:** items may remain unassigned; dated Inbox tasks appear in Upcoming. | Other category list screens. |
| INBOX-02 | Move to Project | **Seen and confirmed:** long-press item → Move to… → project grouped by area → confirmation (`35723`–`35725`); applies to all Inbox item types. | Folder destination, multi-select, field preservation. |
| INBOX-03 | Item actions | **Seen:** Select, Move to…, Add to Task, Delete in long-press menu (`35723`). | Selection mode, Add to Task, delete confirmation/recovery. |
| UPC-01 | Timeline list | **Seen:** date sections, counts, task rows, all-day rows, project label (`35671`). **Described:** task and event list. | Overdue/no-date group behavior, recurring occurrence handling. |
| UPC-02 | Filters and search | **Seen:** project, area, type, and partly visible priority filter; search and add (`35671`). | Exact options, combination rules, saved filters. |
| CAL-01 | Project Calendar | **Seen:** time grid with dated task (`35640`). | Event display, alternate views, gesture rules. |
| CAL-02 | Home Calendar | **Seen:** home navigation tab only. **Described:** app-wide calendar with Day, 3-Day, Week, Month and possibly Year views. | Screenshots, filters, Inbox item placement, drag/resize behavior. |

## 6. Cross-cutting capabilities

| ID | Feature | Current evidence and behavior | Detail still open |
| --- | --- | --- | --- |
| CROSS-01 | Tags | **Seen:** project and global tag sections, creation actions (`35710`). **Described:** cross-project tagging. | Tag fields, colors, rename/delete, filter behavior. |
| CROSS-02 | Linked Items | **Seen:** related-content section and file/link pickers (`35702`, `35711`, `35712`). **Described:** links among different content types. | Allowed pairs, direction, cross-project links, many-to-many limits. |
| CROSS-03 | Reorder and multi-select | **Described:** drag/reorder and multi-select. **Seen:** Select in an Inbox item menu. | Exact screens, selection actions, constraints. |
| CROSS-04 | Quick capture and sharing | **Described:** Android share-sheet import, app-icon quick actions, text/link/photo/PDF capture. | Android entry points, destination selection, browser equivalent. |
| CROSS-05 | Widgets and notifications | **Described:** upcoming widget and reminders. | Android widget UI, actions, notification permissions and behavior. |
| CROSS-06 | Theme and accessibility | **Described:** light/dark mode and font scaling. **Seen:** light mode screenshots. | Dark theme visuals, large-text layouts. |
| CROSS-07 | Search | **Seen:** Upcoming search and linked-item picker search. **Described:** local search. | Global search entry point, indexed fields, result UI. |
| CROSS-08 | Backup, import, export | **Open:** behavior has not been established by the current screenshots or research. | Whether these are part of the reference app and the intended product. |

## 7. SecondBrain-specific platform and account direction

- **Confirmed:** One Flutter codebase, Android first and web second. The web uses a mobile-sized centered app canvas on desktop browsers.
- **Confirmed:** Initially, each Android or web installation has separate local data. The application uses data-source boundaries so later APIs can replace or complement local persistence.
- **Confirmed:** Accounts and multi-user support come with the later backend. Authentication, API contracts, sync, conflict handling, and remote file storage remain documentation topics before backend development.
- **Open:** Commercial behavior (plan limits and subscriptions) is documented as part of Brainee's reference, but has not been chosen for SecondBrain.

## Documentation rule

This catalog is a scope and evidence map, not a phase plan. Precise behavior that is open here belongs in [open behavior checks](open-questions.md) and should be resolved in the documentation before its implementation is specified. The user will discuss release phases after the comprehensive documentation is reviewed.
