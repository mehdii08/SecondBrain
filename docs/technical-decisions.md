# Client technical decisions

These decisions implement the [product specification](product-specification.md) through the [development roadmap](development-roadmap.md). They are local-client choices, not backend commitments.

## First local version

| Concern | Decision | Reason and boundary |
| --- | --- | --- |
| Framework | Flutter 3.50.1 through FVM | One Android-first client with a mobile-sized web presentation. |
| UI state | Flutter `ChangeNotifier` controllers | The first slice has a small shared state surface. Controllers expose domain actions and notify views after repository writes. More specialized state can be introduced when tasks, calendar projections, and sync need it. |
| Navigation | Flutter `Navigator` and `MaterialPageRoute`; bottom-tab state stays in the home shell | Project detail is a route; the home tabs retain their state. The navigation layer does not depend on database records. |
| Structured local data | Sembast stores on Android and Sembast web storage in the browser | Both support the same repository implementation. Android opens an app-documents database file; web uses IndexedDB through `sembast_web`. Data remains separate per installation until backup or later sync exists. |
| Schema changes | Open with an explicit database version; implement each future version change in `onVersionChanged` | Version 1 introduced area, project, and settings stores; Sembast creates additive stores on first use. Version 2 adds nullable recurrence metadata to tasks and events. Previous rows load with no recurrence rule and retain stable IDs; no rewrite is needed. Old task rows also load through defaults for new fields and their `isDone` value maps to task status. Reject opening a newer database with older code. Future migrations must transform records without changing stable IDs and should be checked against prior-version data. A portable safety copy belongs to the backup milestone. |
| Recurrence | Store an optional rule on the task or event series record; keep generated dates calendar based and anchored to the original date | The shared date generator handles daily, weekday, weekly, monthly, yearly, and custom intervals. It clamps month-end dates and leap days to the last valid day. Events use scheduled-date recurrence; completion-date recurrence is task-only. Occurrence states, exceptions, and edit scopes are a separate in-progress layer so the series record is not duplicated as each occurrence. |
| Identifiers and dates | UUID v4 IDs; UTC creation/update timestamps; project and task due dates as `YYYY-MM-DD`, task local time as `HH:mm` | Identity survives moves and archive/restore. Date-only values have no timezone or locale interpretation in storage. Display language and the later Jalali option only affect rendering. A task time requires a date. |
| Localization | Flutter generated ARB localizations, English and Persian | Locale is stored as a preference or follows the device; Flutter supplies right-to-left layout for Persian. Gregorian display remains the default. |
| File bytes | Separate `FileStorage` contract from structured record repositories | For the file milestone, store bytes in app-private storage on Android and browser persistent storage on web. Keep metadata and stable IDs in the structured store. Select and test a browser byte-storage implementation when file limits and import/export flows are implemented; do not put large bytes in area/project records. |
| Future API | Repository interfaces and domain models are the client-facing boundary | A remote repository can be added after backend ownership, migration, and sync rules are designed. The first client requires no account or network. |

## Current limits

- The local client persists areas, projects, tasks, events, and language settings. Task records hold status, priority, optional due date/time, appearance, and nullable project placement; tasks and events now have optional recurrence-rule fields. Recurrence selectors and occurrence projections are not built yet. Notes, files, links, and reminders remain later roadmap items.
- The project Tasks tab has basic title/description capture and completion; the other project content tabs remain empty navigation surfaces for later milestones.
- Project reordering currently writes each position sequentially. Before introducing multi-device sync, make order changes an explicit batch operation with conflict behavior.
