# Domain model (review draft)

This is the conceptual model for SecondBrain. It records relationships needed by the [complete product specification](product-specification.md); it is not a database schema. Reference-only uncertainties are not blockers when the specification states a SecondBrain rule. See [product decisions](decisions.md) and [Brainee research](reference-research.md).

## Structure

```mermaid
erDiagram
    AREA o|--o{ PROJECT : groups
    PROJECT ||--o{ FOLDER : contains
    FOLDER o|--o{ FOLDER : nests
    PROJECT o|--o{ TASK : contains
    PROJECT o|--o{ NOTE : contains
    PROJECT o|--o{ FILE_ITEM : contains
    NOTE o{--o{ FILE_ITEM : embeds
    PROJECT o|--o{ LINK_ITEM : contains
    PROJECT o|--o{ EVENT : contains
    TASK o|--o{ TASK : subtasks
    TASK ||--o{ TASK_OCCURRENCE : repeats_as
    TASK ||--o{ OCCURRENCE_EXCEPTION : overrides
    EVENT ||--o{ OCCURRENCE_EXCEPTION : overrides
    PROJECT ||--o{ JOURNAL_ENTRY : journals
    PROJECT ||--o{ TRIP_PLACE : trip_places
    PROJECT ||--o{ PACKING_ITEM : packing
    TASK o{--o{ TAG : labels
    NOTE o{--o{ TAG : labels
    FILE_ITEM o{--o{ TAG : labels
    LINK_ITEM o{--o{ TAG : labels
    EVENT o{--o{ TAG : labels
    CONTENT_ITEM o{--o{ CONTENT_ITEM : related_to
```

An optional Project relationship on Task, Note, File, Link, or Event represents an unassigned item in Inbox. `CONTENT_ITEM` is a conceptual union of those five types. A related-item edge refers to two typed, stable item IDs; it is symmetric, unique, and independent of placement. The diagram does not show folders on every content type to keep it readable.

## Entities

| Entity | Core properties and relationships |
| --- | --- |
| Area | Stable ID, name, icon/color, display order; groups zero or more projects. |
| Project | Stable ID, name, optional area ID, type (General/Trip/Journal), status, optional due date, icon, color/shade, display order, and saved task-list sort mode. Trip projects also have optional destination and start/end dates (`YYYY-MM-DD`, Gregorian local dates); these fields remain stored when changing project type. |
| Folder | Stable ID, project ID, optional parent folder ID, name unique among sibling folders without regard to letter case, sibling display order, and timestamps. Folders can nest within one project and hold the five content types. |
| Task | Stable ID, optional project ID (Inbox when absent), optional folder ID, optional parent task ID, title, description, status (To Do/In Progress/Done/Skipped), due date and optional time, priority, icon/color/shade appearance, tags, repeat setting, sibling display order, and zero or more reminder offsets in minutes before the due time. SecondBrain uses no separate task start date. |
| Task occurrence | A projected instance keyed by series task ID and original scheduled local date. It carries effective status/date/title values, combining the task series with any occurrence exception. |
| Note | Stable ID, optional project ID, optional folder ID, plain-text projection for title/preview, rich editor document, embedded attachment IDs, and created/updated timestamps. Existing plain-text notes continue to open and are upgraded when saved through the rich editor. |
| Note draft | Temporary editor state keyed by the future/saved note ID, with optional project and folder IDs, plain-text projection, rich editor document, embedded attachment IDs, and timestamps. Saving promotes it to a Note; discarding removes only the draft. |
| File | Stable ID, optional project ID, optional folder ID, file metadata, preview metadata, tags, and a reference to separately stored bytes. A file can be embedded in a note while remaining a first-class file record. |
| Link | Stable ID, optional project ID, optional folder ID, normalized HTTP(S) URL, optional user title/description, best-effort fetched title/description/image/favicon, tags, and timestamps. User-entered text takes display precedence over fetched metadata; the host name and link icon are the fallback. |
| Event | Stable ID, optional project ID (Calendar-created events save to Inbox when absent), optional folder ID, title, description, start/end date and time, all-day state, repeat, zero or more reminder offsets in minutes before the event start, color/shade, tags. |
| Event occurrence | A projected instance keyed by event series ID and original scheduled start date. Duration, times, placement, and appearance come from the event series; an occurrence may override its displayed date or title. |
| Occurrence exception | Stable ID derived from item kind, series ID, and original occurrence date. It stores task status/completion date, task/event date/title overrides, or an occurrence deletion tombstone without duplicating the series record. |
| Tag | Stable ID, name, color, display order, and timestamps; either project-scoped or global. A content item stores zero or more tag IDs. |
| Item relationship | A typed many-to-many connection between two items, such as a task and note or file and event. It may cross projects and does not change item ownership. Duplicate and self-links are disallowed. |
| Reminder | An alert offset tied to a task or event. Zero means at the due/start time; positive whole minutes mean that many minutes before. Duplicate offsets on one item are removed. |
| Repeat rule | A recurring schedule for a task or event. Task recurrence may be based on due date or completion date. |
| Journal entry | Stable ID, project ID, local date, rich content, optional mood and photos; many entries may share a date. |
| Trip place | Stable ID, Trip project ID, name, optional address/map URL and paired latitude/longitude coordinates, notes, display order, and timestamps. |
| Trip itinerary entry | Stable ID, Trip project ID, Gregorian travel date, typed reference to a task, event, place, or saved note, display order, and creation timestamp. The referenced record is not copied. A record can appear on multiple dates but only once per date; removing the entry does not delete the record. |
| Packing item | Stable ID, project ID, title, optional quantity/category, checked state, and display order. |
| Backup manifest | Version, created timestamp, record counts, file manifest, and integrity information for portable export/import. This is a transfer artifact, not an ordinary project item. |

## Relationship rules

- A project belongs to zero or one area. Moving it between areas changes its grouping without replacing the project or its content.
- A folder belongs to one project. Its parent folder, when present, belongs to the same project. Sibling names are unique without regard to letter case; order is scoped to the parent folder.
- Tasks, notes, files, links, and events may have no project while in Inbox. The user confirmed that Calendar creation defaults to Inbox and can target an existing project. SecondBrain will allow an unassigned event to remain in Inbox and expose it through an Events card.
- Assigning an Inbox item to a project preserves its identity, content, dates, attachments, and relationships. This is an accepted SecondBrain rule, whether or not Brainee implements it exactly.
- Each content item has one home location. Related-item connections are many-to-many and may cross projects; a link between items does not move or duplicate either item.
- A file record and its bytes are separate concepts. Notes embed files by stable ID; removing an embed does not delete the file record or bytes. The local storage contract has platform implementations for app-private Android files and browser-persistent IndexedDB blobs, leaving room for a future remote store.
- Future accounts add ownership to these records. The initial local version has one local data space per installation; Android and web do not automatically sync. Full portable backup can transfer data manually.

## Field groups and meaning

This list makes the domain vocabulary explicit without committing to a database schema or Dart field names.

### Identity and placement

- Every area, project, folder, and content item needs a stable identifier. Moving an item changes placement, not identity.
- A project has zero or one `area` relationship. This expresses `No area` and supports moving a project between areas.
- A task, note, file, link, or event has either a project placement or an Inbox placement. Inbox is a view of unassigned items, not a special project. SecondBrain adds an Events card for unassigned events, unlike the Brainee landing screen.
- A content item placed in a folder still belongs to that folder's project. `Unsorted` within a project means no folder relationship.
- Display order matters for areas, projects, folders, tasks, and other ordered lists. Project tasks persist manual sibling order; each project also persists whether its Tasks list is sorted newest first. Folder drag reordering is restricted to siblings, while explicit Move changes a folder's parent.

### State and dates

- Project type has at least General, Trip, Journal. Project status has Idea, Planned, In Progress, Completed, Cancelled.
- Task status has To Do, In Progress, Done, Skipped. Priority has High, Medium, Low, No Priority. The visible completion circle and Done status need one consistent rule.
- A task has an optional due date and optional time. SecondBrain does not add a separate task start date; events represent time ranges. Recurring tasks have one series and independently tracked occurrences.
- Occurrence exceptions keep the original generated date as their stable key. A moved occurrence retains that key while its displayed date changes. Completion-date recurrence advances from the saved local completion date, avoiding a timezone conversion that would shift it to another day.
- An event has start and end date/time plus an all-day flag. SecondBrain requires the end to follow the start; Brainee's exact validation UI is unobserved.
- Task and event recurrence need a rule, frequency, and occurrence behavior. Task custom repeat supports By Due Dates and By Completion Date. Reminders use preset or custom offsets relative to the relevant date/time.

### Content and relationships

- Notes store both rich content and a plain-text projection for previews and search. The current editor serializes rich content as a Quill Delta document and stores attachment IDs in the note record; older text-only rows are read as plain text.
- Interrupted editor drafts store the same rich document and attachment IDs separately from the saved note. Saving promotes the draft and removes it; discarding removes only the draft.
- Files store metadata (name, MIME type, byte size) separately from bytes. Local capture supports camera, photo library, and device files. Images and PDFs have in-app previews; other formats show metadata and can be saved as a copy. Project and Inbox Files lists show their stored-byte total. Rename, move, delete, and undo are implemented locally. Deleting a file also removes its embeds from notes and removes image-only notes that become empty; undo restores the file and affected notes/drafts. Capacity estimates, large-import progress, and richer preview types remain future work.
- Links have a validated HTTP(S) URL, optional editable title and description, and optional fetched preview metadata such as title, description, image, and favicon. Metadata can be unavailable offline or when a browser blocks cross-origin requests; saving the URL and host/icon fallback does not depend on a preview.
- Tags are persisted in their own store. A project tag must match the item's project; a global tag may be assigned anywhere. Inbox items can only use global tags. Tag names are unique without regard to case inside their scope. Rename changes the shared tag label; merge replaces assignments with a same-scope tag; deletion removes assignments while preserving the tagged records and their content.
- When an item moves between project scopes, global tags remain assigned. The user can convert old project tags to same-named global tags (reusing an existing global tag where possible) or remove those assignments. Moving an Inbox item into a project does not require conversion because Inbox items cannot have project-scoped tags.
- Related content is a many-to-many relationship between existing items, distinct from placing them in the same project. Each edge stores both item types and stable IDs, so it remains intact when either item moves between Inbox and projects. Task details can link to notes, files, links, or events across projects; one item can be linked from multiple tasks. Duplicate/self links are disallowed. Removing an edge leaves both records intact; deleting an endpoint removes its edges, and supported delete/undo flows restore them.

## Derived views

- **Projects by Area** groups projects by their optional area and shows counts (`35617`).
- **Inbox** lists unassigned tasks, notes, files, links, and events in SecondBrain. The Events card is an intentional addition to the Brainee reference. The user confirmed the Move to Project flow for the original visible Inbox item kinds; SecondBrain will provide it for events too.
- **Library** combines notes, files, and links across projects and Inbox without duplicating them.
- **Upcoming** combines dated task occurrences and events by date. Inbox items are included. Overdue and No date groups follow the complete specification.
- **Project Calendar** places dated project tasks/events in a project-scoped calendar. **Home Calendar** combines projects and Inbox: the captured three-day view places a date-only Inbox task in an all-day row and a timed project task in the time grid (`35822`). The complete specification defines filters and event placement.
- **File storage usage** is shown as the total bytes in the current Inbox or project Files list. A cross-platform available-capacity estimate is still open; byte usage counts a file once at its home location.

## Reference-only questions and technical details

- Brainee's route for moving an Inbox event after saving is not shown; SecondBrain uses the Inbox Events card.
- The exact local database schema, file format, and backup container are technical choices for implementation. They must preserve the identity, relationships, and safety rules above.
- Brainee's precise folder and related-item limits remain unobserved; the SecondBrain rules in the complete specification govern those features.
