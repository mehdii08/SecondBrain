# SecondBrain workspace guidance

- Keep all SecondBrain code, documents, and related projects inside this directory.
- Keep each application or service in its requested folder. The Flutter Android/web client lives in `apps/client/`; future services can have separate folders.
- Put planning and architecture documents in `docs/` unless the user chooses another location.
- Use screenshots and references supplied by the user to guide implementation.
- Do not assume a framework, language, or app structure before the user chooses one or the task requires it.
- Flutter is the chosen mobile/web framework; Android is first and web second. Do not select additional packages or a backend stack until the related requirements are documented.
- The complete intended product is documented in `docs/`. Do not choose development phases or additional packages without a related user request; the Flutter scaffold in `apps/client/` was explicitly requested.
- Keep `docs/development-roadmap.md` current. After each implementation change, check only verified steps, update the current focus, and record verification in the progress log in the same commit.
