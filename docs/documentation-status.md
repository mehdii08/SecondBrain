# Documentation status

This is a documentation tracker, not a development plan. The user wants a comprehensive, detailed description of the eventual full product before release phases or code are discussed.

## Coverage by evidence level

| Area | Current documentation | Evidence still needed for a complete interaction spec |
| --- | --- | --- |
| Areas and General projects | Grouping, optional area, project form, status, icon/color, navigation are captured. | Area create/edit/delete; project edit/move/delete; reorder and progress calculation. |
| Tasks | Quick add, detail, status/priority/date/time/repeat/reminder pickers, tags, subtasks, related-content sections are captured. | Completion/status behavior; recurring occurrence lifecycle; subtask editing; same-type/cross-project links; date-only behavior. |
| Inbox and Upcoming | Capture categories, dated Inbox task in Upcoming, long-press move flow, filters/date groups are captured. | Multi-select, Add to Task, field preservation, overdue/no-date groups, recurring occurrence ordering. |
| Notes | Editor entry, image/camera/format controls, project list are captured; public descriptions list rich formatting. | Formatting toolbar and editor states; note detail/edit; embedding and linked content. |
| Files | Upload sources, project file tile, storage display are captured; public descriptions cover previews/compression. | File detail, preview, supported formats, rename/move/delete, size and failure states. |
| Links | URL/title/description form and project card are captured; metadata preview is described. | Invalid/offline URL, metadata fallback/refresh, opening/editing. |
| Events | Creation form fields are captured; recurrence/reminders/timezones are described. | Event detail/editing, repeat exceptions, Calendar rendering, validation. |
| Calendar | One project time-grid with a task is captured; public descriptions list multiple views and drag gestures. | Home Calendar, other views, events, all-day lane, Inbox-task inclusion, gesture behavior. |
| Folders, tags, linked items | Folder selector, project/global tag selector, linked-item pickers are captured. | Folder hierarchy screens, tag edit/management, link direction/limits and cross-project behavior. |
| Trip and Journal | Project types and public feature descriptions are captured. | Specialized Android screens and full flows. |
| Capture, widgets, themes, settings | Some public feature descriptions are captured. | Android share flow, app-icon quick actions, widget, dark mode, settings, accessibility states. |
| Web and backend direction | User decisions and conceptual boundaries are documented. | Technical choices and later account/API/sync details, to decide after product behavior is fully documented. |

## Documentation sign-off criteria

Before development phases are chosen, each eventual feature in the [feature catalog](feature-catalog.md) should have:

1. A clear purpose and entry point.
2. Its fields, states, and visible actions described.
3. Creation, editing, movement, completion/deletion, and empty/error behavior described where relevant.
4. Relationships with projects, folders, tasks, Inbox, Upcoming, and Calendar specified.
5. Evidence from a screenshot, direct app observation, or an explicit SecondBrain design decision for behavior Brainee does not reveal.

Open items are recorded in [behavior checks](open-questions.md). The working requirements and domain model may evolve as evidence arrives; this tracker prevents an unknown interaction from silently becoming an assumed requirement.
