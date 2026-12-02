# Product documentation review

The [complete product specification](product-specification.md) is the intended behavior for the eventual full SecondBrain product. The [feature catalog](feature-catalog.md) maps it to Brainee screenshots and public descriptions. The [domain model](data-model.md), [screen map](screen-map.md), and [visual reference](visual-reference.md) provide implementation-facing detail. The [development roadmap](development-roadmap.md) now tracks implementation order and progress; release boundaries and Flutter package choices remain separate decisions.

## Accepted product rules

- Android first and web second in one Flutter app; mobile-sized canvas centered on desktop web.
- Local storage first, with separate Android/web data and later private accounts and backend sync.
- Areas optionally group projects; projects hold tasks, notes, files, links, and events. Items may remain in Inbox.
- One home location per item, with multiple related-item links across projects and no copying on link or move.
- Recurring task occurrences remain separate; due-date and completion-date rules produce future occurrences differently.
- Removing an area leaves its projects independent. Projects archive and restore before permanent deletion.
- Full portable local backup includes records and original file bytes.
- Reminders request notification permission and schedule local notifications when allowed. The Android scheduling API is a technical choice.
- English and Persian/Farsi UI; Persian uses right-to-left layout. Gregorian display is default; Jalali display is optional.

## Intentional SecondBrain additions or decisions

| Area | Decision to review |
| --- | --- |
| Inbox | Add an Events card for unassigned events, since Brainee's four-card Inbox has no Events entry. |
| Global content | Add a Library entry in the Projects header for Notes, Files, and Links across projects. |
| Task fields | Allow optional task icon/color override, as requested in the original description; inherit project appearance by default. |
| Calendar | Use the four captured Android views in both home and project contexts. Specify date/time prefill, filters, event layout, and accessible edits where Brainee evidence is absent. |
| Specialized projects | Include Trip and Journal functional views from public descriptions, with SecondBrain-designed interactions for screens not supplied. |
| Safety | Confirm destructive actions, preserve drafts, allow undo, and validate backup before replacement. |
| Jalali display | Change date labels and pickers only. Monthly/yearly recurrence remains Gregorian; this is a deliberate rule to check during review. |
| Monetization | Do not copy Brainee subscription tiers or plan limits into this local-first product. |

## Review outcome

The documents are ready for product review. Corrections can be made against the complete specification and this summary, then reflected in the development roadmap. Implementation can proceed while the review draft remains open to corrections.
