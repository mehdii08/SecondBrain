# Screen and flow map

This inventory ties the intended interface to [saved screenshots](screenshots/README.md) and the [complete product specification](product-specification.md). Screenshots show the Android Brainee app. A dash in the evidence column means SecondBrain behavior is specified without a screenshot, not that the screen is outside scope.

| Screen or flow | Brainee evidence | Intended behavior or observed layout | Reference detail not shown |
| --- | --- | --- | --- |
| Empty Projects home | `35844.jpg` | Before any area or project exists, show the welcome illustration, Areas/Projects explanation, Create your first area action, settings, and four home tabs. The normal grouped list appears after the first area is saved. | None for this captured state. |
| Projects by Area | `35617.jpg`, `35621.jpg` | Independent projects, collapsible area groups, counts, add Project/Area, home tabs. | Area creation and editing; project move/reorder interactions. |
| Empty area | `35864.jpg` | Once an area exists without projects, Projects by Area shows its tinted group, zero count, disclosure chevron, and a dashed New project in [area] action. No Unsorted section is shown when it has no projects. | Area editing and reordering after long press. |
| New Project | `35622.jpg`–`35626.jpg` | Type picker, name, optional area, status, due date, icon, color/shade, save. | Validation, edit flow, specialized type setup. |
| Project Tasks | `35627.jpg`, `35629.jpg`, `35630.jpg`, `35702.jpg`–`35712.jpg`, `35714.jpg`–`35717.jpg` | Task list, quick creation, detail sheet, status/priority/date/time/repeat/reminder controls, subtasks, tags, related content. | Completion/status relationship, recurrence after edits, full subtask and link behavior. |
| Empty project Tasks | `35865.jpg` | A project with no tasks opens to a large white card with dashed task icon, explanation, and blue New Task action; project header and five project tabs stay visible. | Full quick task fields are captured elsewhere. |
| Note editor/list | `35631.jpg`, `35636.jpg` | New note editor with image/camera/format controls; project Notes tab. | Rich-text controls, autosave, attachment/link behavior. |
| File capture/list | `35632.jpg`, `35637.jpg` | Camera, library, device-file sources; preview and storage usage. | File types, limits, rename, delete, move, and preview details. |
| Link creation/list | `35633.jpg`, `35638.jpg` | URL, optional title/description, paste action, preview card. | Metadata errors/offline fallback and editing. |
| Event creation | `35634.jpg`, `35635.jpg`, `35831.jpg`, `35835.jpg` | Title/description, all-day, start/end, repeat, reminders, color/shade; Project placement defaults to Inbox on the home Calendar route and opens the grouped project picker. | Destination selection result, recurrence editor, event detail, time zones. |
| Project Calendar | `35640.jpg` | Time grid with dated task; project bottom tab. | Event display, alternate views, drag actions. |
| Home Calendar | `35822.jpg`–`35827.jpg`, `35831.jpg` | Day, 3-Day, Week, Month menu and layouts; + menu offers Task/Event with Inbox as default placement; date-only Inbox task, timed project task, selected date, current-time line, home bottom tab. User confirmed the other header icon scrolls date and time to now. | Selected-date/time prefill, filters, events, recurrence, gestures. |
| Upcoming | `35671.jpg` | Date groups with counts, task/event rows, filters, search, add, home tab. User confirmed dated Inbox tasks appear here. | Recurrence display, overdue/no-date placement. |
| Inbox | `35672.jpg`, `35718.jpg`, `35723.jpg`–`35725.jpg` | Brainee capture categories, Inbox Tasks screen, long-press menu, Move to Project picker and confirmation. SecondBrain adds an Events card for unassigned events. | Other category screens, event list detail, multi-select, field preservation, folder destination. |
| Global Library | — | Projects-header entry; Notes, Files, Links tabs across projects and Inbox, with search, filters, and original-item actions. | No captured Brainee equivalent. |
| Trip and Journal | Public feature descriptions | Trip itinerary, places, packing and countdown; Journal timeline, moods, streaks and charts, all sharing project content. | Exact Brainee Android layout. |
| Settings and local backup | — | Language, theme, Gregorian/Jalali display, notification state, full export/import with validation and recovery. | No captured Brainee equivalent. |
| Reminder permission | User observation | Request notification permission when first reminder is enabled; local alerts when allowed, clear disabled state when denied. | Exact Brainee permission screen and scheduling API. |
| App identity | `35674.jpg` | Brainee name and icon. | No product behavior. |

## Primary navigation

```text
Home: Projects | Upcoming | Inbox | Calendar
Project: Tasks | Notes | Files | Links | Calendar
```

The home Calendar includes content across projects and Inbox, while a project Calendar is scoped to one project. Task detail is shown in `35702.jpg`. The reference app's public descriptions mention folders, tags, item links, and Trip and Journal projects. The four captured Android home Calendar views are detailed in the [calendar workflow](calendar-workflow.md).

## Visual guidance from screenshots

- Light lavender-gray page background, white rounded content surfaces, bright blue active controls, dark text, and soft pastel area/project accents.
- Large screen titles, compact icon buttons, pill filters and choices, and bottom sheets for creation or selection.
- Bottom navigation stays mobile-sized on Android and web. On a desktop browser, center a phone-sized canvas on an empty neutral page per [product decisions](decisions.md).
- Use the screenshots to verify spacing, type scale, icon style, selected states, shadows, and sheet behavior when building each screen. Screenshot pixels are not assumed to be Flutter logical pixels.
