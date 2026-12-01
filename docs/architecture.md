# Architecture direction (draft)

## Goals

- One Flutter application for Android and web, with Android as the first delivery target.
- Separate local storage on Android and web for the initial version; no sync is needed yet.
- A later backend with APIs, user accounts, and multi-user data access.

## Application boundaries

The UI should work with domain models and repository interfaces for areas, projects, tasks, notes, files, links, and events. A local implementation of those interfaces will serve the initial version. A later API implementation can use the same application-facing operations.

Tasks, notes, files, and links need to support an Inbox state without a project, followed by assignment to a project. The exact rules for dated Inbox items and optional task associations still need confirmation.

File bytes need a storage boundary separate from file metadata, because Android device storage, browser storage, and a future remote file store have different capabilities. The application should maintain stable item identifiers and relationships so data can be migrated when accounts and synchronization are added.

The web presentation uses the mobile UI. On desktop browsers, a centered, phone-proportioned viewport contains the app; the remaining page is empty. On phone browsers, the app fills the viewport.

## Deferred technical choices

- Flutter state management and navigation libraries.
- Android and web local databases and file storage.
- Backend stack, authentication method, API contract, and sync/conflict handling.

These choices should follow the completed behavior requirements, particularly the expected size of files and the future account and sync model.
