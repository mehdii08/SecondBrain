# Documentation closure

The goal is a reviewable specification of SecondBrain's **complete intended product** before development phases or application scaffolding. Brainee screenshots and public descriptions are reference evidence, but missing reference interactions do not require an endless screenshot collection. For each gap, the specification will state either **Observed in Brainee**, **Confirmed by the user**, or **SecondBrain design decision**.

## Already established from the user's instructions

- **Global content access:** The initial description asks to see notes, files, and links across projects. The full specification will include an app-wide collection for these items, while retaining project tabs and Inbox for scoped views. The exact navigation entry point is a design detail.
- **Complete functional scope:** The user wants the eventual full feature set, with phases chosen only after documentation. Publicly described Trip, Journal, widgets, sharing, dark mode, and other functional flows will be specified as explicit SecondBrain designs where Brainee screenshots are unavailable. Subscription tiers and plan limits are not functional requirements for this local-first product.
- **Local reminders and languages:** The user confirmed permission-based local notifications, English and Persian/Farsi, and optional Jalali display with Gregorian as the default. These are captured in the [complete specification](product-specification.md).

## Product decisions accepted by the user

| ID | Decision | Recommended direction | Why it matters |
| --- | --- | --- | --- |
| D2 | Cross-project related content | Give every item one home location (a project or Inbox), but allow it to link to multiple tasks or other items across projects without duplicating or moving it. | Defines identity, ownership, and relationship rules. |
| D3 | Recurring task lifecycle | Completing one occurrence leaves the series active. A due-date rule follows scheduled dates; a completion-date rule calculates the next occurrence from completion. Editing a recurrence asks whether to affect one occurrence or the series. | Affects data model, Upcoming, Calendar, reminders, and task completion. |
| D4 | Removing areas and projects | Deleting an area leaves its projects independent. Archive projects and provide restore before permanent deletion; permanent deletion requires an explicit action. | Prevents accidental loss of notes, files, and tasks. |
| D5 | Local data portability | Include export/import of a full local backup before backend accounts exist. | Local Android and web data do not initially sync; users need a recovery path. |

The user accepted D2–D5 on 2026-12-02. They are binding product rules unless later changed. No development phase is selected by this document.

## Closure method

1. D2–D5 were accepted without further screenshot requests for obvious UI consequences.
2. The [complete specification](product-specification.md) now defines entry points, fields, states, actions, relationships, and important error/recovery behavior. Inferred rules are labeled as SecondBrain choices.
3. A consistency pass across the domain model, screens, requirements, and visual guidance is complete. The [review summary](review-summary.md) and specification are ready for user review.
4. Close documentation after any corrections from that review. Only then discuss development phases and the first implementation slice.

The [detailed behavior checks](open-questions.md) remain an internal audit list. They are not each a separate user question or a request for more screenshots. Ask for new evidence only when a consequential behavior cannot be decided responsibly from existing information or an explicit SecondBrain design rule.
