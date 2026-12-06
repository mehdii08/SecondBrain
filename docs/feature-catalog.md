# Complete feature catalog

This catalog maps the **eventual functional product** to Brainee evidence independently of release boundaries. The [complete product specification](product-specification.md) defines SecondBrain behavior for every feature, including gaps in the reference. The last column tracks reference details not yet observed; it is not a request for one screenshot per row or a product-specification blocker. Implementation progress is tracked in the [development roadmap](development-roadmap.md).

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
| ORG-06 | Trip projects | **Described:** itinerary by day, packing list, places, documents, links, photos, notes, cover photo, countdown. **Implemented locally:** destination/date validation and countdown; place CRUD; dated itinerary references to Trip tasks, events, places, and notes with persistence, duplicate prevention, source deletion/undo handling, and backup v6. Older records/backups default to empty Trip places and itinerary. **Pending manual review:** persistence, date selection, opening/unlinking items, backup round-trip, and screenshots. | Exact Brainee Android screens; cover photo, packing list, and linking places to files/links. |
| ORG-07 | Journal projects | **Described:** dated entries, mood, photos, timeline, streak, charts. **Designed:** full behavior in the complete specification. | Exact Brainee Android screens. |
| ORG-08 | Project type switching | **Described:** General, Trip, and Journal types can be switched without deleting content. | Android transition UI and preservation rules. |

## 3. Tasks

| ID | Feature | Current evidence and behavior | Detail still open |
| --- | --- | --- | --- |
| TASK-01 | Quick capture | **Seen:** title, description, date, priority, folder, tags, files, links (`35630`, `35703`). | Required fields and validation. |
| TASK-02 | Detail and editing | **Seen:** title, description, status, priority, date, time, repeat, reminder count, tags, subtasks, related content (`35702`). | Save rules and full edit gestures. |
| TASK-03 | Status and completion | **Seen:** To Do, In Progress, Done, Skipped (`35714`); task rows have a completion circle. **Designed:** circle sets Done, with undo; subtasks remain independent. | Exact Brainee completion gesture. |
| TASK-04 | Priority | **Seen:** High, Medium, Low, No Priority (`35706`). | Sorting/filtering effects beyond Upcoming's priority filter. |
| TASK-05 | Due date and time | **Seen:** separate date and 24-hour time pickers (`35704`, `35705`). **Confirmed:** a dated Inbox task appears in Upcoming. | Separate start/scheduled date; date-only behavior and timezone rules. |
| TASK-06 | Repeat | **Seen:** Never, daily, weekdays, weekly, monthly, yearly, Custom (`35707`). Custom supports frequency and By Due Dates/By Completion Date (`35715`, `35716`). **User decision:** independent occurrences, series continues after completion, edit one occurrence or series. | Further Brainee custom-picker options. |
| TASK-07 | Reminders | **Seen:** None, on time, 5/15/30 minutes, 1 hour, 1 day before, or custom offset (`35708`, `35717`). **Described:** multiple reminders. | Multi-select flow, notifications, behavior when due date/time changes. |
| TASK-08 | Subtasks | **Seen:** task detail has Sub-tasks section and Add Sub-task (`35702`). **Described:** subtasks and checklists. | Nesting depth, ordering, progress, completion inheritance. |
| TASK-09 | Related content | **Seen:** task can show a file and URL link together; tabs include Notes, Events, Files, Links and Link existing (`35702`, `35711`, `35712`). **User decision:** many-to-many links across projects without duplicating content. | Exact Brainee link limits. |
| TASK-10 | Calendar placement | **Seen:** dated task on project time grid (`35640`); date-only Inbox task in the home Calendar all-day row and timed project task in its time grid (`35822`–`35825`). **Confirmed:** dated Inbox task in Upcoming. | Timed Inbox tasks, cross-date and recurring placement. |

## 4. Notes, files, links, and events

| ID | Feature | Current evidence and behavior | Detail still open |
| --- | --- | --- | --- |
| NOTE-01 | Rich notes | **Seen:** full-screen editor, image/camera/format controls, project list (`35631`, `35636`). **Described:** headings, lists, checklists, code, images, links. | Editing toolbar, autosave, embedded-item storage, note title rules. |
| FILE-01 | File capture | **Seen:** camera, photo library, device files (`35632`); project storage usage and image tile (`35637`). **Described:** PDFs, thumbnails, compression. | File types/size limits, offline preview, rename, delete, export. |
| LINK-01 | Saved links | **Seen:** URL, optional title/description, paste action, project card (`35633`, `35638`). **Described:** fetched title, image, favicon. | Metadata failure/offline fallback, edit and opening behavior. |
| EVENT-01 | Event creation | **Seen:** title, description, all-day toggle, start/end date and time, repeat, reminders, color/shade (`35634`, `35635`), and Project placement defaulting to Inbox (`35831`). The placement picker lists Inbox, projects by area, and Unsorted projects (`35835`). **Confirmed:** placement can be changed before saving. **Described:** timezone-aware scheduling. | Destination selection completion, event detail/editing, recurrence exceptions, linked content. |
| EVENT-02 | Event placement | **Seen:** all-day items in Upcoming that appear to be events (`35671`). **Described:** project and home calendar placement. | Exact rendering and interactions on each calendar view. |

## 5. Inbox, Upcoming, and Calendar

| ID | Feature | Current evidence and behavior | Detail still open |
| --- | --- | --- | --- |
| INBOX-01 | Unassigned capture | **Seen:** Brainee has Tasks, Notes, Files, Links categories and empty state (`35672`, `35718`). **Confirmed:** Calendar creation defaults to Inbox, with an existing project selectable; dated Inbox tasks/events appear in Upcoming and Calendar. **SecondBrain decision:** add an Events card for unassigned events. | Other category list screens, event list details. |
| INBOX-02 | Move to Project | **Seen and confirmed:** long-press item → Move to… → project grouped by area → confirmation (`35723`–`35725`); applies to all Inbox item types. **User decision:** preserve identity, content, and relationships on move. | Exact Brainee folder destination and multi-select. |
| INBOX-03 | Item actions | **Seen:** Select, Move to…, Add to Task, Delete in long-press menu (`35723`). | Selection mode, Add to Task, delete confirmation/recovery. |
| UPC-01 | Timeline list | **Seen:** date sections, counts, task rows, all-day rows, project label (`35671`). **Described:** task and event list. | Overdue/no-date group behavior, recurring occurrence handling. |
| UPC-02 | Filters and search | **Seen:** project, area, type, and partly visible priority filter; search and add (`35671`). | Exact options, combination rules, saved filters. |
| CAL-01 | Project Calendar | **Seen:** time grid with dated task (`35640`). | Event display, alternate views, gesture rules. |
| CAL-02 | Home Calendar | **Seen:** view menu offers Day, 3-Day, Week, Month (`35823`); each layout captured (`35822`, `35824`–`35826`). **+** offers Task and Event (`35827`). Date-only Inbox task, timed project task, today-blue/selected-black markers, 3-Day gray range, selected column, and current-time line are visible (`35948`). Month continues into January. **Confirmed:** the other header icon scrolls date and time to now; Task/Event open their existing creation sheets and default to Inbox, with another project selectable (`35831`). | Selected-date/time prefill, filters, event and recurring-item rendering, navigation and drag/resize behavior. |

## 6. Cross-cutting capabilities

| ID | Feature | Current evidence and behavior | Detail still open |
| --- | --- | --- | --- |
| CROSS-01 | Tags | **Seen:** project and global tag sections, creation actions (`35710`). **Described:** cross-project tagging. | Tag fields, colors, rename/delete, filter behavior. |
| CROSS-02 | Linked Items | **Seen:** related-content section and file/link pickers (`35702`, `35711`, `35712`). **Described:** links among different content types. | Allowed pairs, direction, cross-project links, many-to-many limits. |
| CROSS-03 | Reorder and multi-select | **Described:** drag/reorder and multi-select. **Seen:** Select in an Inbox item menu. | Exact screens, selection actions, constraints. |
| CROSS-04 | Quick capture and sharing | **Described:** Android share-sheet import, app-icon quick actions, text/link/photo/PDF capture. | Android entry points, destination selection, browser equivalent. |
| CROSS-05 | Widgets and notifications | **Described:** upcoming widget and reminders. **User confirmation:** reminders request permission and schedule local alarm-like notifications; exact Android API unknown. **Designed:** denied-permission and web fallback states. | Exact Brainee widget UI. |
| CROSS-06 | Theme and accessibility | **Described:** light/dark mode and font scaling. **Seen:** light mode screenshots. **Implemented locally:** system/light/dark modes, three persisted text sizes, shared adaptive page/surface/muted-text colors, reading-order focus traversal, labeled/selected home navigation semantics, and visible task-status text. Backup v3 includes these preferences and reads older archives with defaults. | Hands-on dark/light contrast, screen-reader/focus behavior, and large-text layout review; exact Brainee dark theme visuals. |
| CROSS-07 | Search | **Seen:** Upcoming search and linked-item picker search. **Described:** local search. | Global search entry point, indexed fields, result UI. |
| CROSS-08 | Backup, import, export | **User decision:** full portable local export/import including file bytes before backend accounts. **Implemented locally:** versioned unencrypted `.sbbackup` export/import with SHA-256 integrity checks, validation, explicit replacement, saved safety copies, and crash recovery. | Brainee's backup behavior, if any. |
| CROSS-09 | Language and calendars | **User decision:** Persian and Jalali are the defaults. English and Gregorian stay available in Settings. System Language is temporarily hidden. **Implemented locally:** saved calendar preference, calendar-aware date pickers and labels. Jalali selection converts to the same stored Gregorian local day. Backup v2 preserves the preference while reading v1 as Gregorian. | Hands-on date-picker, translated date labels, week/month navigation, and date/recurrence stability review. |
| CROSS-10 | Global Library | **User intent:** notes, files, and links accessible across projects. **Designed:** Library entry on Projects screen with scoped tabs, filters, and search. | Whether Brainee has an equivalent global view. |
| CROSS-11 | Project content export | **User decision:** Export from a project, select nested folders and Unfiled items, choose content types, optionally select tasks individually, include linked task content even from other locations, and create an offline human-readable ZIP with original files. **Implemented locally:** selection screen, localized offline HTML, one-hop related content, original attachment bytes, and per-task selection scoped to selected folders. | Hands-on folder/task selection, relationship coverage, generated HTML, and Android/web save behavior. |

## 7. SecondBrain-specific platform and account direction

- **Confirmed:** One Flutter codebase, Android first and web second. The web uses a mobile-sized centered app canvas on desktop browsers.
- **Confirmed:** Initially, each Android or web installation has separate local data. The application uses data-source boundaries so later APIs can replace or complement local persistence.
- **Confirmed:** Accounts and multi-user support come with the later backend. Authentication, API contracts, sync, conflict handling, and remote file storage remain documentation topics before backend development.
- **Designed:** Initial local backups are portable between Android and web. Later accounts import local data explicitly and provide private workspaces; collaboration is outside the current product contract.
- **Excluded from the product contract:** Brainee's subscription tiers and plan limits.

## Documentation rule

This catalog is a scope and evidence map, not a progress tracker. The [complete product specification](product-specification.md) resolves intended SecondBrain behavior where Brainee evidence is incomplete. Remaining [behavior checks](open-questions.md) are reference-only or technical refinements. The [development roadmap](development-roadmap.md) defines implementation order and tracks verified work.
