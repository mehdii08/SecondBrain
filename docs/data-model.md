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

## Model questions

- A task with a due date can remain in Inbox and appear in Upcoming, confirmed by the user. Can an event exist in Inbox?
- Are task start date, due date, scheduled time, and reminders distinct fields?
- What are the exact allowed cross-item links and attachment limits?
- Do all five content types live in folders in the Android version shown?
- Does deleting or moving a project cascade, archive, or reassign its content?
