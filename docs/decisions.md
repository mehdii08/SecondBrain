# Product decisions

## Confirmed

1. **Reference fidelity:** SecondBrain should closely match Brainee's design and behavior. The screenshots in `screenshots/` are the current visual reference; public feature descriptions are collected in `reference-research.md`.
2. **Project organization:** Areas group projects. A project may belong to one area or no area, and may move between them.
3. **Project content:** Notes, files, links, and events can exist independently within a project and can optionally be associated with a task.
4. **Platforms:** Build with Flutter. Android is the first target; web is the second target. iOS is outside the current target scope.
5. **Data approach:** Build the first working version with a local data source and an interface that allows another data source later. Add backend APIs, accounts, and multi-user support in a later stage.
6. **Planning:** Complete comprehensive, detailed product documentation before discussing release phases or beginning development. All intended features belong in the eventual product; an initial release may contain a subset, to be chosen after documentation is reviewed.
7. **Initial local data:** Android and web keep separate local data without automatic sync. A full backup can transfer data manually before the backend exists.
8. **Web layout:** Keep the mobile layout at phone size. On a desktop browser, center a phone-sized application canvas and leave the surrounding area empty. Do not design an expanded desktop layout for now.
9. **Task calendar:** The earlier Kanban description referred to the calendar view where dated tasks appear.
10. **Inbox events:** Add an Events card to SecondBrain's Inbox so unassigned events have a discoverable list. This is an intentional improvement on the Brainee reference, whose Inbox landing screen has only Tasks, Notes, Files, and Links. The Events card should list Inbox events and allow creating, opening, and moving them to a project.
11. **Global content access:** Include app-wide access to notes, files, and links across projects, as requested in the original product description. The exact navigation entry point remains a design detail.
12. **Item placement and links:** Each task, note, file, link, or event has one home location: a project or Inbox. Any item may be linked to multiple related items across projects without duplicating or moving it.
13. **Recurring tasks:** Completing one occurrence leaves the series active. A due-date rule follows its scheduled dates; a completion-date rule calculates the next occurrence from completion. Editing offers a choice between one occurrence and the series.
14. **Removal:** Deleting an area makes its projects independent. Projects are archived and restorable before an explicitly requested permanent deletion.
15. **Local backup:** Include full export and import of local records and files before backend accounts exist.
16. **Reminders:** Request notification permission when reminders are used and schedule local notifications. Do not prescribe Android AlarmManager or another implementation until technical design. Denied permission must not prevent saving the item.
17. **Languages and calendars:** Persian is the default with right-to-left layout, and English remains available. Jalali is the default display and Gregorian remains available. Display preferences do not change stored dates or schedules. System Language is temporarily hidden.

## Deferred until documentation is reviewed

- The first release's exact feature set and phase boundaries.
- The local persistence and file storage implementations for Android and web.
- The backend technology, API shape, authentication, and synchronization rules.
