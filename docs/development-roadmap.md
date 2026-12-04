# SecondBrain development roadmap

This is the progress tracker and implementation order for building the [complete product specification](product-specification.md). It is not a set of release-date commitments. A checked item means the work is implemented **and verified**, not merely started. All unchecked items remain in the intended scope. Android is the first target; the same Flutter client also runs on web. Backend accounts and sync follow the local version.

## Current status

- **Completed:** Product documentation and reference archive; Flutter Android/web scaffold; automated GitHub Pages pipeline; local Milestone 1 area/project creation, editing, and organization actions.
- **Current focus:** Milestone 4 local Notes, Files, and Links. Notes and Files flows are implemented; saved Links now have local capture, project/Inbox lists, metadata fallback, and item actions. `fvm flutter analyze`, `fvm flutter build web`, and `git diff --check` pass. Hands-on review remains; Android checks are paused at the user's request.
- **Next:** Complete hands-on review of saved Links, then continue with folders/tags, cross-content relationships, and Library. Backend accounts and APIs stay in the later milestone; these features use the local data source.
- **Review loop:** Feedback on the product specification can change future steps. Record a change in the specification and this roadmap together.

## How to maintain this roadmap

1. Keep one current milestone above. Mark a task `[x]` only after its behavior is checked on the relevant platform. If a task spans multiple commits, leave it unchecked until the stated result works.
2. With each completed implementation change, update this file in the same commit: check the finished task, adjust the current focus, and append a short entry to the progress log with the verification performed. For partial work, record what is in progress without checking it.
3. Keep the product specification as the behavior contract. If a design or scope decision changes, update the relevant specification and roadmap entries before or with the code.
4. Each milestone closes with an Android check, a web check, and a visual comparison against the saved screenshots where a reference exists. Remote push or deployment requires the user's approval; until then, run and review the local web build. The checklist records any platform limitation explicitly.

## 0. Completed preparation

- [x] Document the complete intended product, decisions, data model, flows, and acceptance scenarios in `docs/`. The specification remains open to review corrections.
- [x] Save the supplied screenshots in `docs/screenshots/` and index them for implementation.
- [x] Create `apps/client/` for Android and web, pinned to Flutter 3.50.1 with FVM.
- [x] Add a GitHub Actions pipeline that analyzes, builds, and deploys the Flutter web client to [GitHub Pages](https://mehdii08.github.io/SecondBrain/).
- [x] Create this tracked roadmap and link it from the documentation index.

## 1. Foundation and Projects by Area — hands-on review pending

**Result:** A locally persistent Projects screen that matches the reference structure and works on Android and web.

- [x] Record the initial technical choices for state management, navigation, structured local storage, file storage, and migrations, including Android/web support and the later API boundary. Browser file-byte implementation is selected in Milestone 4.
- [x] Establish the app shell: four home tabs, route/back behavior, phone-sized centered canvas on desktop web, and full-width phone layout.
- [x] Define shared visual tokens and widgets for the reference background, typography, icons, rounded surfaces, chips, sheets, and bottom navigation.
- [x] Set up English and Persian localization with right-to-left layout support; keep dates stored independently of display language and calendar.
- [x] Define stable domain IDs, timestamps, repository contracts, and a persistent local implementation with schema/version migration handling.
- [x] Build the Projects by Area list with expandable groups, Unsorted projects, counts, empty states, and add actions.
- [x] Build area and project create/edit flows, including project type, optional area, status, due date, icon, color, and shade.
- [x] Implement moving and reordering projects, area deletion that leaves projects independent, and project archive/restore. Keep permanent deletion separate and explicit.
- [x] Publish the current Projects by Area and initial project Tasks build to GitHub Pages.
- [ ] Complete hands-on review of persistence after restart, the accepted project/area scenario in specification §11, English/Persian layout, Android behavior, web layout, and screenshot fidelity.

## 2. Tasks, Inbox, and Upcoming — current local work

**Result:** A task can be captured in a project or Inbox, edited and completed, moved without losing its identity, and found by date in Upcoming.

- [x] Implement task records and repository actions for title, description, status, priority, due date/time, appearance, and placement.
- [ ] Build project Tasks list, quick capture sheet, task detail sheet, editing, validation, completion, and undo.
- [ ] Add subtasks and the documented parent/child completion behavior.
- [ ] Build Inbox landing and Tasks list, including capture and Move to Project with confirmation and identity preservation.
- [ ] Build Upcoming date groups for tasks, including Inbox tasks, overdue/no-date rules, counts, and basic filters.
- [ ] Verify task and Inbox flows on Android and web, persistence after restart, and visual fidelity; publish the web build.

## 3. Events, Calendar, recurrence, and reminders

**Result:** Tasks and events share consistent Upcoming and Calendar projections, including repeat rules and local reminder behavior.

- [ ] Implement event records, all-day and timed creation/editing, start/end validation, color, and Inbox/project placement.
- [ ] Add events to Upcoming and to the Inbox Events category. Web behavior is verified locally; Android verification remains.
- [ ] Build home and project Calendar in Day, 3-Day, Week, and Month views, with the selected date, all-day row, time grid, current-time line, and return-to-now action. Home and project views plus home project/area/type/status filters and project type/status filters are implemented and checked on web. Android verification and full visual/interaction review remain; Android checks are paused at the user's request.
- [ ] Implement task and event repeat rules and occurrence behavior:
  - [ ] Persist optional series rules and calculate calendar dates for daily, weekday, weekly, monthly, yearly, and custom intervals, including month-end and leap-day clamping.
  - [ ] Add the documented repeat choices to task/event editors; completion-date basis is available for tasks, while events repeat by scheduled dates.
  - [ ] Project occurrences consistently in Upcoming and Calendar; keep occurrence status and date/title exceptions separate from the series record.
  - [ ] Offer This occurrence / Entire series choices for recurring-item edits and deletion, preserving completed history.
- [ ] Implement reminder rules and permission-aware local notifications on Android, with the documented browser capability/fallback behavior. Code and bilingual picker are in place; Android scheduling/tap/reboot and browser permission/foreground fallback still need hands-on verification.
- [ ] Verify date-only and timed placement, recurrence history, permission denial/recovery, language/calendar display stability, and the Calendar reference layouts; publish the web build.

## 4. Notes, files, links, and organization

**Result:** Every content type can live in Inbox or a project, move safely, and be found through its project or the app-wide Library.

- [ ] Implement note editing and rich content, including the documented formatting and embedded media behavior. Rich-text editing uses a structured Quill Delta alongside a plain-text projection; drafts persist that content, and image/camera capture creates local file records with local bytes referenced from the note. Project/Inbox lists, move, and delete-with-undo flows are implemented; hands-on formatting, capture, persistence, and visual review remain pending.
- [ ] Implement file metadata and separate byte storage, Android/browser capture, preview, export, and storage usage. Metadata and bytes use app-private Android files and browser IndexedDB. Camera, photo-library, and device-file imports, Project/Inbox lists, image/PDF preview, rename, move, save-copy export, delete/undo, note-embed cleanup, and stored-byte totals are implemented in code; hands-on review remains pending. Available-capacity estimates and large-import progress remain open.
- [ ] Implement saved links with title/description, preview metadata when available, and offline fallback. Local capture/edit/open/copy/move/delete and Project/Inbox lists are implemented; analyzer/build and hands-on review remain.
- [ ] Complete Inbox Notes, Files, Links, and Events lists and Move to Project for every content type. Notes, Files, and Links lists/moves are implemented in code; Inbox multi-select, search, and Add to Task remain.
- [ ] Implement nested project folders, project/global tags, reorder actions, and multi-select where specified.
- [ ] Implement many-to-many related-item links across projects without duplicating or moving records.
- [ ] Build the app-wide Library for Notes, Files, and Links, plus search and filters across supported fields.
- [ ] Verify the cross-project related-content and Inbox move scenarios, file-byte persistence, Android/web behavior, and visual fidelity. Publish only after the user approves remote deployment.

## 5. Backup, settings, and accessibility

**Result:** Local data is portable and recoverable; language, display calendar, theme, and accessibility settings work throughout the app.

- [ ] Implement a versioned full export containing records, relationships, settings needed to read dates, and original file bytes.
- [ ] Implement validated Android/web import with a safety copy, explicit replacement confirmation, and no data loss on failure.
- [ ] Complete English/Persian strings and right-to-left behavior; add optional Jalali display while keeping stored dates and Gregorian recurrence stable.
- [ ] Add light/dark/system theme settings, text scaling, screen-reader labels, focus order, and non-color state cues.
- [ ] Verify cross-platform backup restore, invalid-import recovery, date stability, accessibility, and Android/web presentation; publish the web build.

## 6. Specialized projects and Android capture

**Result:** Trip and Journal work on the shared project model, and Android capture entry points work without duplicating content.

- [ ] Build Trip cover, destination, countdown, places, itinerary, packing list, and linked standard content.
- [ ] Build Journal entries, mood, photos, timeline, Calendar access, streaks, and charts.
- [ ] Implement switching General/Trip/Journal types without deleting shared or specialized data.
- [ ] Add Android share-sheet capture, app-icon quick actions, and an Upcoming widget; document the appropriate web equivalents or limitations.
- [ ] Verify specialized-data preservation, Android capture, web behavior, and the full local-product acceptance scenarios; publish the web build.

## 7. Backend and multiple users — later

**Result:** Accounts provide separate private workspaces and optional synchronization while preserving existing local data.

- [ ] Specify and review backend API, authentication/account recovery, ownership, file storage, local-data migration, and sync/conflict behavior before choosing the backend stack.
- [ ] Create the backend service in its own repository folder and implement private user workspaces and account lifecycle.
- [ ] Add a remote data source behind the existing client contracts and explicit choices to upload, retain, or cancel migration of local data.
- [ ] Implement offline edit queueing, sync, conflict recovery, and remote media transfer without silent data replacement.
- [ ] Verify account isolation, migration, offline recovery, Android/web behavior, and end-to-end acceptance scenarios.

## Progress log

| Date (Asia/Tehran) | Change | Verification |
| --- | --- | --- |
| 2026-12-02 | Product specification and screenshot archive prepared. | Documentation index and reference files reviewed. |
| 2026-12-02 | Flutter client scaffolded for Android and web. | `fvm flutter analyze` and `fvm flutter doctor` passed. |
| 2026-12-02 | GitHub Pages pipeline and initial web build published. | [Workflow run succeeded](https://github.com/mehdii08/SecondBrain/actions/runs/46892348692); [live starter screen](https://mehdii08.github.io/SecondBrain/) opened. |
| 2026-12-02 | Development roadmap created; Milestone 1 selected as current focus. | Checked against the complete specification and feature catalog. |
| 2026-12-02 | First Milestone 1 slice: local area/project storage, app shell, shared UI, English/Persian layout, Projects groups, creation/edit screens, and organization actions. | Six automated tests passed locally; Android debug APK and Pages-path web build succeeded. Created a project on Android and verified it after app restart; created one in the local web build and verified it after reload. Compared Projects and creation sheets with saved references. [Pages deployment succeeded](https://github.com/mehdii08/SecondBrain/actions/runs/46902452483), and the [published Projects screen](https://mehdii08.github.io/SecondBrain/) opened. Full Milestone 1 verification remains open. |
| 2026-12-02 | Archived `35844.jpg` and added the empty Projects welcome state, localized in English and Persian. The first-area button leads to the existing area editor; saving an area reveals Projects by Area. | Analyzer, six tests, Android debug build, and Pages-path web build passed. Compared the final 393×852 web render with the reference and opened the New Area sheet from its button. [Pages deployment succeeded](https://github.com/mehdii08/SecondBrain/actions/runs/46938817045), and the [published welcome screen](https://mehdii08.github.io/SecondBrain/) opened. |
| 2026-12-02 | Archived `35864.jpg` and `35865.jpg`. Added the dashed project action inside an empty area and the empty project Tasks card. Started the task milestone with local title/description capture, a task row, completion toggle, and persistence. | Flutter analyzer and seven tests passed; Android debug and Pages-path web builds succeeded locally. Opened both empty states in the local web preview, created a task, and verified it after reload. These changes remain local pending user approval to push and deploy; the complete task milestone remains unchecked. |
| 2026-12-02 | Completed local Milestone 1 verification of the area/project editors and organization actions. Checked the create/edit and move/reorder/archive/restore checklist steps. | Ten local tests passed, including the accepted area/project identity and deletion flow, editor access, and reorder menus. Launched the current Android build on the emulator and visually checked Projects by Area. The previous local web preview covered empty states, creation, and persistence after reload. Final publication remains unchecked under the user's push/deploy hold. |
| 2026-12-02 | Expanded the task record and Sembast repository to support Inbox placement, four statuses, four priorities, due date/time, inherited or overridden appearance, and identity-preserving updates. Older basic task rows still load through a completion-status fallback. | Twelve tests passed, including Inbox moves, invalid schedules, old-row compatibility, and metadata after reopening the local database. Flutter analysis, Pages-path web build, and Android debug build passed locally. A previously saved web task loaded in the new build; its completion state persisted after reload. The task editor, Inbox, and Upcoming checklist steps remain open. No push or deployment was performed. |
| 2026-12-02 | Pushed the three local client commits through `f749769` and published the current Flutter web build. | [Pages workflow #6 succeeded](https://github.com/mehdii08/SecondBrain/actions/runs/46948846167) for `f749769`; the [published app](https://mehdii08.github.io/SecondBrain/) opened with the centered mobile layout. Hands-on feature review remains open. |
| 2026-12-03 | Added a + action beside the project count for non-empty area groups. It opens the existing project type/create flow with that area preselected. | Implementation and roadmap update recorded locally; awaiting user review. Not pushed or deployed. |
| 2026-12-03 | Expanded project Tasks with task editing, localized status and priority controls, due date/time pickers, visible task metadata, and completion undo. Quick capture now saves those task fields. | English and Persian localization code was regenerated and edited Dart files were formatted. Awaiting user hands-on review; no tests or builds run. Changes remain local and are not deployed. |
| 2026-12-03 | Fixed two compile errors found while starting the updated client: imported the task domain type and used the supported list tile interaction API. | `fvm flutter analyze` completed with no issues. No build/test or publishing performed. |
| 2026-12-03 | Added one-level subtasks to task records and the task editor. Subtasks inherit their parent's project/Inbox placement, can be edited and completed independently, and cannot themselves have subtasks. | English and Persian strings generated, Dart formatted, and `fvm flutter analyze` passed. Awaiting hands-on behavior review; no tests/builds run. Not pushed or deployed. |
| 2026-12-03 | Built the Inbox landing with screenshot-based task/note/file/link cards, the Tasks category, Inbox task capture/edit/completion, long-press Move to Project, grouped project picker, and move confirmation. Moving a parent keeps its subtasks together and preserves record IDs. | English and Persian strings generated, Dart formatted, and `fvm flutter analyze` passed. Compared structure and interactions against `35672.jpg`, `35718.jpg`, and `35723.jpg`–`35725.jpg` during implementation. Awaiting hands-on screen review; no tests/builds run. Not pushed or deployed. |
| 2026-12-03 | Replaced the Upcoming placeholder with task groups for Overdue, Today, future dates, and No date. Added project, area, priority, and text search filters, visible row counts, Inbox/project labels, task editing, quick capture, and completion undo. | English and Persian strings generated, Dart formatted, and `fvm flutter analyze` passed. Grouping and filter rules follow product specification §6 and the dated Inbox task reference `35671.jpg`. Awaiting hands-on review; no tests/builds run. Not pushed or deployed. |
| 2026-12-03 | Added the top-right create menu to the empty Projects welcome screen, with Project and Area choices. Project creation starts with No area selected. | Existing project type and editor flow reused. Awaiting hands-on review; no tests/builds run. Not pushed or deployed. |
| 2026-12-03 | Added local event records with all-day and timed schedules, validation, color, optional project/Inbox placement, timezone offset storage, and a bilingual create/edit sheet. The Calendar tab now opens Task or Event capture and lists saved events for editing. | English/Persian strings generated, Dart formatted, and `fvm flutter analyze` passed. No tests or app builds run; runtime behavior and screenshot fidelity await hands-on review. No push or deployment performed. |
| 2026-12-03 | Matched Calendar `+` to the Projects `+` context menu. It offers Task and Event as direct menu choices; Event opens the event editor. | Dart formatted and `fvm flutter analyze` passed. Awaiting user confirmation in the running app. No push or deployment performed. |
| 2026-12-03 | Replaced the temporary Calendar event list with Day, 3-Day, Week, and Month layouts. Added the date strip, all-day row, timed grid, current-time line, go-to-now, month navigation, localized view menu, task/event rendering, and tap-to-edit. | `fvm flutter analyze` and `fvm flutter build web` passed. Android runtime and screenshot comparison remain unverified; no tests, push, or deployment performed. |
| 2026-12-03 | Fixed Calendar column sizing to use the app body's constrained width, eliminating the reported 70 px overflow. Horizontal swipes anywhere over the calendar now page dates while vertical scrolling retains the hour position. | `fvm flutter analyze` passed. Ran the web client at its 430 px content width: no overflow appeared and a horizontal swipe changed the selected date. Full screenshot comparison and Android verification remain open. No push or deployment performed. |
| 2026-12-03 | Archived `35948.jpg` and refined Calendar reference styling: today uses a blue circle, selected non-today uses black, and 3-Day view marks its visible range with a light gray band. Added a lower grid inset and shifted hour labels below the top grid edge. | `fvm flutter analyze` and `fvm flutter build web` passed. Checked the local web preview at phone width, including a non-today selection; the color markers, range band, hour labels, and bottom inset were visible without clipping. Android review remains open. No push or deployment performed. |
| 2026-12-03 | Expanded the Calendar time grid from 06:00–23:00 to all 24 hourly slots, 00:00–23:59. Added spacing above the first row and below the final row. | `fvm flutter analyze` and `fvm flutter build web` passed. In the local phone-width web preview, verified the midnight row, the full 23:00–23:59 row, and both grid insets. No tests, push, or deployment performed. |
| 2026-12-03 | Added Events to the Inbox landing and Events category, and included dated events in Upcoming alongside tasks. Inbox events can be created, opened, edited, and moved to a project. | `fvm flutter analyze` and `fvm flutter build web` passed. In a separate local web origin, created an event and verified that it appeared in Upcoming and Inbox → Events. Android verification remains open. No tests, push, or deployment performed. |
| 2026-12-03 | Connected each project's Calendar tab to the shared Day, 3-Day, Week, and Month calendar, scoped to that project. Task and Event creation from a project Calendar default to the project. | `fvm flutter analyze` and `fvm flutter build web` passed. In a separate local web origin, created a project, opened its Calendar, verified the calendar layout, and confirmed the Event sheet selected that project by default; the saved event appeared in the project Calendar. Type/status filters and Android verification remain open. No tests, push, or deployment performed. |
| 2026-12-03 | Added Calendar filters for project (including Inbox), area (including No area), content type, and task status on the home Calendar; project Calendar supports type and task-status filters within its project. | `fvm flutter analyze` and `fvm flutter build web` passed. In the local web preview, created a sample event, confirmed it rendered with Events selected, and opened the filter sheet plus area and status choices. Android checks skipped at the user's request. No tests, push, or deployment performed. |
| 2026-12-03 | Started recurrence foundation: added optional repeat-rule fields to task/event records and a shared Gregorian date generator for presets and custom intervals. Bumped the local schema to version 2; records without a repeat field default to no rule. | `fvm flutter analyze` and `fvm flutter build web` passed. Repeat controls, occurrence history/projections, and recurrence behavior review remain open; no browser migration smoke check was performed for this data-only slice. No tests, push, or deployment performed. |
| 2026-12-03 | Added repeat selection to task and event editors. Tasks offer Never, daily, weekdays, weekly, monthly, yearly, and custom intervals with due-date/completion-date basis; events use scheduled-date recurrence only. Selected rules are saved on create and edit, and clearing a task due date clears its repeat rule. Subtasks do not expose recurrence. | English/Persian strings generated; `fvm flutter analyze` and `fvm flutter build web` passed. Picker interaction and save/reopen behavior await local hands-on review. Android checks skipped at the user's request. No tests, push, or deployment performed. |
| 2026-12-03 | Added schema version 3 occurrence exceptions and projections for recurring tasks/events in Upcoming and Calendar. Recurring task status is stored per scheduled occurrence; completion-based series advance from the saved local completion date. Event occurrences retain series duration and times. | `fvm flutter analyze`, `fvm flutter build web`, and `git diff --check` passed. Hands-on projection and persistence review remain pending. No tests or Android checks run; no push or deployment performed. Series edit/delete scopes remain open. |
| 2026-12-03 | Aligned Project Tasks with recurring occurrences: recurring series rows show their next active occurrence, and completing or undoing it updates only that occurrence, matching Upcoming behavior. Editing still opens the series editor; occurrence-specific edit/delete scopes remain open. | `fvm flutter analyze` and `fvm flutter build web` passed. Hands-on repeat/completion/persistence review remains pending. No tests or Android checks run; no push or deployment performed. |
| 2026-12-03 | Added This occurrence / Entire series edit choices when opening a recurring task or event instance from Project Tasks, Inbox, Upcoming, or Calendar. Single-occurrence edits override title/date; task/event series deletion and individual-occurrence tombstones have confirmation and undo. Bumped schema to version 4 for deletion tombstones. | `fvm flutter analyze`, `fvm flutter build web`, and `git diff --check` passed. Hands-on editing, deletion, undo, repeat, and persistence review remains open. No tests or Android checks run; no push or deployment performed. |
| 2026-12-03 | Created a title-only hands-on test checklist covering the implemented local client from first launch through recurrence and identifying later roadmap scope. | Documentation reviewed against the product specification and roadmap. Items remain pending user review; Android checks remain paused. |
| 2026-12-03 | Implemented local reminder offsets for tasks/events, a bilingual multi-reminder picker with custom durations and permission flow, Android notification scheduling and tap-to-open, and a foreground-only browser notification/in-app fallback. Added schema v5 migration and Android notification/boot receiver declarations. Created a separate title-only test checklist spanning the work completed so far. | `fvm flutter analyze`, `fvm flutter build web`, and `git diff --check` passed. Android runtime behavior and browser permission/foreground reminder behavior remain pending hands-on checks; no tests, Android build, push, or deployment performed. The Flutter web build required adding `flutter_web_plugins` as an SDK dependency. |
| 2026-12-03 | Added local text-note records and recoverable editor drafts (schema v6), a bilingual full-screen note editor, title/preview lists in Project Notes and Inbox Notes, and Inbox note move plus Inbox/Project delete-with-undo actions. Saving promotes the draft; closing changed content offers Keep editing, Save, or Discard. | `fvm flutter analyze`, `fvm flutter build web`, and `git diff --check` passed. Hands-on editor, recovery, move, deletion, and screenshot review remain pending. No tests or Android checks run; not pushed or deployed. |
| 2026-12-03 | Replaced the text-only Notes editor with structured rich-text editing and a formatting sheet. Added local gallery/camera image capture, stable file records and local bytes, embedded file-ID rendering, and schema v7 additive fields so existing text notes/drafts still open. Android bytes use app-private storage; web bytes use Sembast Blob records in IndexedDB. | `fvm flutter analyze`, `fvm flutter build web`, and `git diff --check` passed. Hands-on formatting, image/camera permission, persistence, draft recovery, move, and screenshot review remain pending; Android checks skipped at the user's request. No tests, push, or deployment performed. |
| 2026-12-04 | Added local Project and Inbox Files lists, camera/photo-library/device-file import, image and PDF preview, rename, move with confirmation, save-copy export, and delete/undo that removes note embeds and restores affected notes/drafts. Added bilingual labels and file test titles. Selected `file_picker` and `pdfrx` after documenting the Android/web requirements. | `fvm flutter analyze`, `fvm flutter build web`, and `git diff --check` passed. Hands-on import, preview, move, undo, persistence, and screenshot review remain pending; Android checks skipped at the user's request. No tests, push, or deployment performed. |
| 2026-12-04 | Added local saved Links with HTTP(S) validation, paste capture, editable title/description, best-effort site metadata and retry, host/icon fallback, Project and Inbox lists, external open, copy URL, move with confirmation/undo, and delete/undo. Added schema v8, bilingual strings, shared project destination picker, and link test titles. | `fvm flutter analyze`, `fvm flutter build web`, and `git diff --check` passed. No tests or Android checks run. Hands-on link capture, browser preview/CORS fallback, actions, persistence, and screenshot review remain pending. No push or deployment performed. |
