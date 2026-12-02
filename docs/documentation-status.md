# Documentation status

This is a documentation tracker, not a development plan. The [complete product specification](product-specification.md) and [review summary](review-summary.md) are ready for product review. Implementation order and progress are tracked in the [development roadmap](development-roadmap.md); release boundaries remain undecided.

The user accepted the consequential decisions in [documentation closure](documentation-closure.md). This table is an audit of reference coverage, not a sequence of screenshot requests or a blocker to reviewing the full specification.

## Coverage by evidence level

| Area | Current documentation | Brainee reference detail still unobserved |
| --- | --- | --- |
| Areas and General projects | Grouping, optional area, project form, status, icon/color, navigation are captured. | Area create/edit/delete; project edit/move/delete; reorder and progress calculation. |
| Tasks | Quick add, detail, status/priority/date/time/repeat/reminder pickers, tags, subtasks, related-content sections are captured. | Completion/status behavior; recurring occurrence lifecycle; subtask editing; same-type/cross-project links; date-only behavior. |
| Inbox and Upcoming | Brainee capture categories, dated Inbox task in Upcoming, long-press move flow, filters/date groups are captured. Calendar creation defaults to Inbox or can target a project. SecondBrain adds an Events card for unassigned events. | Events card list/actions design, multi-select, Add to Task, field preservation, overdue/no-date groups, recurring occurrence ordering. |
| Notes | Editor entry, image/camera/format controls, project list are captured; public descriptions list rich formatting. | Formatting toolbar and editor states; note detail/edit; embedding and linked content. |
| Files | Upload sources, project file tile, storage display are captured; public descriptions cover previews/compression. | File detail, preview, supported formats, rename/move/delete, size and failure states. |
| Links | URL/title/description form and project card are captured; metadata preview is described. | Invalid/offline URL, metadata fallback/refresh, opening/editing. |
| Events | Creation form fields are captured; recurrence/reminders/timezones are described. | Event detail/editing, repeat exceptions, Calendar rendering, validation. |
| Calendar | Project time grid and home Day, 3-Day, Week, Month menu/layouts are captured. Home views show a date-only Inbox task, timed project task, selected day, and current-time line; the user confirmed go-to-now behavior. The + menu offers Task/Event using the usual forms, with Inbox as default placement and existing projects selectable. | Selected-date/time prefill, events and recurring items, filtering, navigation/gesture behavior, project view options. |
| Folders, tags, linked items | Folder selector, project/global tag selector, linked-item pickers are captured. | Folder hierarchy screens, tag edit/management, link direction/limits and cross-project behavior. |
| Trip and Journal | Project types and public feature descriptions are captured. | Specialized Android screens and full flows. |
| Capture, widgets, themes, settings | Some public feature descriptions are captured. | Android share flow, app-icon quick actions, widget, dark mode, settings, accessibility states. |
| Web, language, backup, backend | Flutter Android/web direction, English/Persian with optional Jalali, full local backup, and later private accounts are specified. | Concrete storage, notification, API, and sync technology are later technical choices. |

## Review checklist

The review draft should be checked against each eventual feature in the [feature catalog](feature-catalog.md) for:

1. A clear purpose and entry point.
2. Its fields, states, and visible actions described.
3. Creation, editing, movement, completion/deletion, and empty/error behavior described where relevant.
4. Relationships with projects, folders, tasks, Inbox, Upcoming, and Calendar specified.
5. Evidence from a screenshot or direct app observation, or an explicitly labeled SecondBrain design rule for behavior Brainee does not reveal.

These are covered by the [complete product specification](product-specification.md) and its linked evidence documents. [Behavior checks](open-questions.md) record reference-only uncertainties and future refinements; they do not each block documentation review. The user may request corrections before documentation is signed off and development phases are discussed.
