# Domain model (draft)

This is the conceptual model for SecondBrain. It records relationships needed by the product; it is not a database schema. Fields marked **to verify** need a task or item detail screen before implementation. See [product decisions](decisions.md) and [Brainee research](reference-research.md).

## Structure

```mermaid
erDiagram
    AREA o|--o{ PROJECT : groups
    PROJECT ||--o{ FOLDER : contains
    FOLDER o|--o{ FOLDER : nests
    PROJECT o|--o{ TASK : contains
    PROJECT o|--o{ NOTE : contains
    PROJECT o|--o{ FILE_ITEM : contains
    PROJECT o|--o{ LINK_ITEM : contains
    PROJECT o|--o{ EVENT : contains
    TASK o|--o{ TASK : subtasks
    TASK o{--o{ TAG : labels
    NOTE o{--o{ TAG : labels
    FILE_ITEM o{--o{ TAG : labels
    LINK_ITEM o{--o{ TAG : labels
    EVENT o{--o{ TAG : labels
```

An optional Project relationship on Task, Note, File, or Link represents an item captured in Inbox. The diagram does not show folders or cross-item links on every content type to keep it readable.

## Entities

| Entity | Core properties and relationships |
| --- | --- |
| Area | Stable ID, name, icon/color, display order; groups zero or more projects. |
| Project | Stable ID, name, optional area ID, type (General/Trip/Journal), status, optional due date, icon, color/shade, display order. |
| Folder | Stable ID, project ID, optional parent folder ID, name, display order. Reference descriptions say folders can nest and hold the five content types. |
| Task | Stable ID, optional project ID (Inbox when absent), optional folder ID, optional parent task ID, title, description, status (To Do/In Progress/Done/Skipped), due date and optional time, priority, tags, repeat setting, and reminders. Any separate start/scheduled date is **to verify**. |
| Note | Stable ID, optional project ID, optional folder ID, rich content, tags. The editor supports text and embedded media. |
| File | Stable ID, optional project ID, optional folder ID, file metadata, preview metadata, tags, and a reference to stored bytes. |
| Link | Stable ID, optional project ID, optional folder ID, URL, optional title/description, preview image/favicon metadata, tags. |
| Event | Stable ID, project ID **to verify as required**, optional folder ID, title, description, start/end date and time, all-day state, repeat, reminders, color/shade, tags. |
| Tag | Stable ID, label and appearance; either project-scoped or global, as shown by the tag picker. |
| Item relationship | A typed connection between two items, such as a task and note or file and event. Its direction, limits, and allowed type pairs are **to verify**. |
| Reminder | An alert tied to a task or event, with a scheduled time or offset. Multiple reminders are described for tasks. |
| Repeat rule | A recurring schedule for a task or event. Task recurrence may be based on due date or completion date. |

## Relationship rules

- A project belongs to zero or one area. Moving it between areas changes its grouping without replacing the project or its content.
- A folder belongs to one project. Its parent folder, when present, belongs to the same project.
- Tasks, notes, files, and links may have no project while in Inbox. The user's intent and Brainee's description allow them to stay there indefinitely.
- Assigning an Inbox item to a project should preserve its identity and content. This is a proposed rule to make `Move to Project` predictable; verify the exact UI behavior in Brainee.
- Project content may exist independently and may also link to a task. A link between items does not move either item.
- A file record and its bytes are separate concepts. This keeps Android storage, browser storage, and a future remote file store behind the same application-facing operations.
- Future accounts add ownership to these records. The initial local version has one local data space per installation; Android and web do not sync.

## Field groups and meaning

This list makes the domain vocabulary explicit without committing to a database schema or Dart field names.

### Identity and placement

- Every area, project, folder, and content item needs a stable identifier. Moving an item changes placement, not identity.
- A project has zero or one `area` relationship. This expresses `No area` and supports moving a project between areas.
- A task, note, file, or link has either a project placement or an Inbox placement. Inbox is a view of unassigned items, not a special project. An event's Inbox eligibility remains open.
- A content item placed in a folder still belongs to that folder's project. `Unsorted` within a project means no folder relationship.
- Display order matters for areas, projects, folders, and lists because Brainee publicly describes drag reordering. The exact ordering rules need inspection.

### State and dates

- Project type has at least General, Trip, Journal. Project status has Idea, Planned, In Progress, Completed, Cancelled.
- Task status has To Do, In Progress, Done, Skipped. Priority has High, Medium, Low, No Priority. The visible completion circle and Done status need one consistent rule.
- A task has a due date with optional time in the observed form. The existence of a separate start/scheduled date remains open.
- An event has start and end date/time plus an all-day flag. Its end should follow its start in a coherent design, but the reference validation behavior is not yet documented.
- Task and event recurrence need a rule, frequency, and occurrence behavior. Task custom repeat supports By Due Dates and By Completion Date. Reminders use preset or custom offsets relative to the relevant date/time.

### Content and relationships

- Notes store rich content rather than only a plain text string. Exact editor document structure is a technical choice to make after the formatting behavior is documented.
- Files need metadata (name, type, byte size, preview details) and a separate reference to stored bytes. The preview and storage-usage UI depend on this metadata.
- Links have URL, optional title and description, and optional fetched preview metadata such as image and favicon. Metadata can be unavailable while offline; exact fallback UI is open.
- Tags have project or global scope. A content item may have multiple tags; exact per-type limits are not shown.
- Related content is a relationship between existing items, distinct from placing them in the same project. At least one task can relate to a file and a link simultaneously; allowed type pairs and same-type multiplicity are open.

## Derived views

- **Projects by Area** groups projects by their optional area and shows counts (`35617`).
- **Inbox** lists unassigned tasks, notes, files, and links. The user confirmed items may be moved to a project and that the same move flow applies to all four kinds.
- **Upcoming** combines dated tasks and events by date. The user confirmed that a dated task still in Inbox appears there.
- **Project Calendar** places dated tasks on a time grid. The home Calendar is expected to combine projects, but its exact filters and Inbox treatment are open.
- **Project progress** and **file storage usage** are displayed in reference screens or public descriptions; their calculation rules are open.

## Model questions

- A task with a due date can remain in Inbox and appear in Upcoming, confirmed by the user. Can an event exist in Inbox?
- Are task start date, due date, scheduled time, and reminders distinct fields?
- What are the exact allowed cross-item links and attachment limits?
- Do all five content types live in folders in the Android version shown?
- Does deleting or moving a project cascade, archive, or reassign its content?
