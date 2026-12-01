# Product decisions

## Confirmed

1. **Reference fidelity:** SecondBrain should closely match Brainee's design and behavior. The screenshots in `screenshots/` are the current visual reference; public feature descriptions are collected in `reference-research.md`.
2. **Project organization:** Areas group projects. A project may belong to one area or no area, and may move between them.
3. **Project content:** Notes, files, links, and events can exist independently within a project and can optionally be associated with a task.
4. **Platforms:** Build with Flutter. Android is the first target; web is the second target. iOS is outside the current target scope.
5. **Data approach:** Build the first working version with a local data source and an interface that allows another data source later. Add backend APIs, accounts, and multi-user support in a later stage.
6. **Planning:** Complete comprehensive, detailed product documentation before discussing release phases or beginning development. All intended features belong in the eventual product; an initial release may contain a subset, to be chosen after documentation is reviewed.
7. **Initial local data:** Android and web may each keep their own local data. Cross-device sync or transfer is not required before the backend exists.
8. **Web layout:** Keep the mobile layout at phone size. On a desktop browser, center a phone-sized application canvas and leave the surrounding area empty. Do not design an expanded desktop layout for now.
9. **Task calendar:** The earlier Kanban description referred to the calendar view where dated tasks appear.

## Deferred until documentation is reviewed

- The first release's exact feature set and phase boundaries.
- Whether reference-app commercial features such as free-plan limits and subscriptions belong in SecondBrain's eventual feature set.
- The local persistence and file storage implementations for Android and web.
- The backend technology, API shape, authentication, and synchronization rules.
