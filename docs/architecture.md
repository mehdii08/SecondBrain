# Architecture direction (draft)

This document describes the client and future service boundaries. The [development roadmap](development-roadmap.md) tracks implementation order, and [client technical decisions](technical-decisions.md) records the current package and storage choices.

## Goals

- One Flutter application for Android and web, with Android as the first delivery target.
- Separate local storage on Android and web for the initial version; no sync is needed yet.
- A later backend with APIs, user accounts, and multi-user data access.

## Conceptual layers

```mermaid
flowchart LR
    UI[Flutter screens and UI state] --> APP[Application actions and queries]
    APP --> REPO[Repository contracts]
    APP --> MEDIA[File storage contract]
    APP --> ALERTS[Reminder contract]
    REPO --> LOCAL[Local data source]
    MEDIA --> DEVICE[Android or browser file storage]
    ALERTS --> PLATFORM[Platform notifications]
    REPO -. later .-> API[Remote API data source]
    MEDIA -. later .-> REMOTE[Remote file storage]
    API -. later .-> SERVER[Backend and accounts]
```

The UI asks for product actions such as create project, capture task, move item, complete task, and load Upcoming. It should not depend directly on local database details. Repository contracts keep the same application-facing operations when a remote data source is added.

## Application boundaries

The UI should work with domain models and repository interfaces for areas, projects, tasks, notes, files, links, and events. A local implementation of those interfaces will serve the initial version. A later API implementation can use the same application-facing operations.

Tasks, notes, files, links, and events support an Inbox state without a project, followed by assignment to a project. Moving preserves stable identity and content as an accepted product rule. Related-item relationships may cross projects and must not clone records. Upcoming, Calendar, Library, and Inbox are projections of the same records.

File bytes need a storage boundary separate from file metadata, because Android device storage, browser storage, and a future remote file store have different capabilities. The application should maintain stable item identifiers and relationships so data can be migrated when accounts and synchronization are added.

The web presentation uses the mobile UI. On desktop browsers, a centered, phone-proportioned viewport contains the app; the remaining page is empty. On phone browsers, the app fills the viewport.

## Local-first behavior

- Create, edit, move, search, and view local content without requiring an account or network connection. Link metadata fetching and other external lookups may use the network when available, with a documented offline fallback.
- Persist records and file bytes across app restarts on Android and browser restarts on web. Android and web installations do not exchange data in the initial local mode.
- Keep reminder scheduling behind a platform contract because Android notifications and browser notifications differ. The complete specification defines permission handling and browser fallback; the platform mechanism is a later technical choice.
- Derive Upcoming and Calendar from the same task/event records so moving an item between Inbox and a project does not create duplicates.
- Keep recurrence and occurrence state separate so completing one instance does not complete its series. Reminder scheduling responds to occurrence creation, changes, completion, permissions, and time-zone changes.
- Provide a backup boundary for portable, versioned export/import of all records and file bytes. Validate before replacement and leave the original workspace unchanged on a failed restore.
- Local notifications require runtime permission when reminders are first enabled. The product specifies behavior and failure states but does not choose AlarmManager or another Android scheduling mechanism yet.
- Localization includes English and Persian/Farsi, right-to-left layout, and optional Jalali date display. Store dates independently of display calendar.

## Future backend boundary

- Future accounts will attach ownership and authorization to existing records. Stable IDs, created/updated metadata, and explicit relationships will help migrate local data to an account.
- The later remote data source will need API contracts for records, file upload/download, search, and change tracking. The complete specification defines the user-facing requirements for local-data migration, offline edits, and conflict recovery; the precise sync algorithm and API contract remain later technical choices.
- Multiple users means distinct private data spaces at minimum. Shared projects or real-time collaboration have not been requested or documented.

## Monorepo boundaries

- The repository root holds shared product documentation and reference assets.
- `apps/client/` holds the Flutter application for Android and web; its `.fvmrc` pins the SDK version.
- A future `backend/` folder will hold server code when its API and account requirements are documented.
- Additional folders should have a clear purpose and remain inside this repository, following the user's workspace instruction.

## Deferred technical choices

- Browser byte storage implementation and file size limits, to be decided with the file workflows.
- Backend stack, authentication method, API contract, and sync/conflict handling.
- Android notification, share-sheet, widget, and browser equivalent designs.

These choices should follow the completed behavior requirements, particularly the expected size of files and the future account and sync model.
