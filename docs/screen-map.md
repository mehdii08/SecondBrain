# Screen and flow map

This inventory ties the intended interface to [saved screenshots](screenshots/README.md). Screenshots show the Android Brainee app. Public descriptions in [reference research](reference-research.md) fill some feature gaps but do not define every gesture or state.

| Screen or flow | Evidence | Known behavior | Still to verify |
| --- | --- | --- | --- |
| Projects by Area | `35617.jpg`, `35621.jpg` | Independent projects, collapsible area groups, counts, add Project/Area, home tabs. | Area creation and editing; project move/reorder interactions. |
| New Project | `35622.jpg`–`35626.jpg` | Type picker, name, optional area, status, due date, icon, color/shade, save. | Validation, edit flow, specialized type setup. |
| Project Tasks | `35627.jpg`, `35629.jpg`, `35630.jpg`, `35702.jpg`–`35712.jpg`, `35714.jpg`–`35717.jpg` | Task list, quick creation, detail sheet, status/priority/date/time/repeat/reminder controls, subtasks, tags, related content. | Completion/status relationship, recurrence after edits, full subtask and link behavior. |
| Note editor/list | `35631.jpg`, `35636.jpg` | New note editor with image/camera/format controls; project Notes tab. | Rich-text controls, autosave, attachment/link behavior. |
| File capture/list | `35632.jpg`, `35637.jpg` | Camera, library, device-file sources; preview and storage usage. | File types, limits, rename, delete, move, and preview details. |
| Link creation/list | `35633.jpg`, `35638.jpg` | URL, optional title/description, paste action, preview card. | Metadata errors/offline fallback and editing. |
| Event creation | `35634.jpg`, `35635.jpg` | Title/description, all-day, start/end, repeat, reminders, color/shade. | Recurrence editor, event detail, time zones, event placement. |
| Project Calendar | `35640.jpg` | Time grid with dated task; project bottom tab. | Event display, alternate views, drag actions. |
| Upcoming | `35671.jpg` | Date groups with counts, task/event rows, filters, search, add, home tab. User confirmed dated Inbox tasks appear here. | Recurrence display, overdue/no-date placement. |
| Inbox | `35672.jpg`, `35718.jpg`, `35723.jpg`–`35725.jpg` | Capture categories, Inbox Tasks screen, long-press menu, Move to Project picker and confirmation. User verified dated Inbox tasks appear in Upcoming and the move flow applies to all Inbox item types. | Other category screens, multi-select, field preservation, folder destination. |
| App identity | `35674.jpg` | Brainee name and icon. | No product behavior. |

## Primary navigation

```text
Home: Projects | Upcoming | Inbox | Calendar
Project: Tasks | Notes | Files | Links | Calendar
```

The home Calendar is distinct from a project Calendar. The screenshots do not yet show the home Calendar. Task detail is shown in `35702.jpg`. The reference app's public descriptions mention folders, tags, item links, Trip and Journal projects, and calendar views beyond the single project view shown.

## Visual guidance from screenshots

- Light lavender-gray page background, white rounded content surfaces, bright blue active controls, dark text, and soft pastel area/project accents.
- Large screen titles, compact icon buttons, pill filters and choices, and bottom sheets for creation or selection.
- Bottom navigation stays mobile-sized on Android and web. On a desktop browser, center a phone-sized canvas on an empty neutral page per [product decisions](decisions.md).
- Use the screenshots to verify spacing, type scale, icon style, selected states, shadows, and sheet behavior when building each screen. Screenshot pixels are not assumed to be Flutter logical pixels.
