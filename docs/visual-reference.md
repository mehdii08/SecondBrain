# Visual reference specification

SecondBrain should closely match the shared Brainee Android screenshots in structure and interaction feedback. This document identifies reusable visual patterns without treating compressed screenshot pixels as exact Flutter logical measurements. All references are saved in [docs/screenshots](screenshots/README.md).

## Screen frame and navigation

- The mobile app uses a very light, cool lavender-gray background, dark primary text, muted gray secondary text, and blue active/confirmation controls.
- Home navigation has four destinations: Projects, Upcoming, Inbox, Calendar. Project navigation has five: Tasks, Notes, Files, Links, Calendar. Active destinations use blue icon/text and a soft blue rounded highlight (`35617`, `35627`, `35636`–`35640`, `35671`, `35672`).
- Top bars use a back or settings action at left/right according to context, plus compact outline icon actions. Screen titles are large and left aligned on home screens, while creation sheets center their titles (`35617`, `35623`, `35702`).
- On Android, the layout fills the phone. On a desktop browser, it remains a centered phone-sized canvas with empty surroundings; see [product decisions](decisions.md). Phone browsers use the full viewport.
- The empty Projects home (`35844`) is a distinct onboarding composition. It keeps only the settings action in the top right, then centers a white rounded square with a blue two-page outline above the welcome title and two-line muted explanation. Below, one white rounded card explains Areas and Projects in two rows with purple and blue icon tiles. A full-width bright-blue **Create your first area** button and centered muted prompt follow. The four-tab bottom navigation remains visible. The normal Projects title, Unsorted header, and add menu appear only after content exists.
- After the first area exists, an area with no projects (`35864`) is a tinted rounded group with its icon/name, a zero count pill, and a disclosure chevron. Its inner white panel contains a dashed rounded **New project in [area] area** action with a blue plus. Empty Unsorted projects do not occupy space above the area.
- A project without tasks (`35865`) opens the Tasks tab with a large white rounded card immediately below the project header. A pale square with a dashed outline and check icon sits above a bold empty title, a centered two-line explanation, and a blue **New Task** button. The project header retains back, sort, more, and add actions; all five project tabs stay visible.

## Reusable surfaces

| Surface | Reference | Visible treatment |
| --- | --- | --- |
| Area group | `35617` | Soft tinted container, rounded corners, area-colored icon/title, project count pill and disclosure chevron. |
| Project row | `35617` | White rounded row inside an area or Unsorted group, small tinted icon tile, title, optional progress text/ring. |
| Section header | `35627`, `35636`–`35638` | Left title; right count pill, add action, and collapse chevron. |
| Task row | `35627`, `35723` | White rounded card, circular completion control, title, compact metadata row with date/time, priority, tags, and project when relevant. |
| Content row/card | `35636`–`35638` | White list/card surface; note excerpts, file thumbnails, or link preview. |
| Filter/choice pill | `35623`, `35671`, `35702` | Rounded compact chip with icon, label, and selected color state. |
| Bottom sheet | `35622`–`35624`, `35707`–`35712` | Rounded upper corners, drag handle, close control, centered title, scrolling content, blue confirmation control when needed. |
| Confirmation dialog | `35725` | Centered white dialog over a dark scrim, plain action labels, explicit destination and item count. |
| Date/time dialog | `35704`, `35705` | Native-style calendar and clock selection with blue selected state and Cancel/OK. |

## Color and state semantics

- Bright blue marks primary actions, selected tabs, dates/times, active icon choices, and confirmation buttons.
- Area and project colors tint grouping surfaces and icon tiles; the same palette includes red, orange, yellow, green, teal, blue, and purple, plus shade selection (`35623`, `35635`).
- High priority uses red, Medium uses yellow/orange, Low uses teal, and No Priority uses neutral gray (`35706`).
- Status uses distinct icons and colors: task To Do is neutral, In Progress blue, Done green, Skipped gray (`35714`); project Idea, Planned, In Progress, Completed, Cancelled have their own icons/colors (`35624`).
- Task Sub-tasks use a pale green panel; Related Content uses a pale blue panel (`35702`). Tags use a pale purple treatment (`35710`).
- Disabled or unavailable project types are gray and marked Coming soon (`35622`). Empty states use muted text and a visible add affordance (`35672`, `35718`).

## Text and density

- Home titles are prominent and larger than section headings. Form labels such as AREA, SCHEDULE, APPEARANCE, ICON, and COLOR are small uppercase muted text (`35623`).
- Primary rows use a strong title and a smaller secondary line. Task metadata is compact and icon-led (`35627`, `35671`).
- Creation sheets favor generous vertical spacing and grouped white cards; quick task capture is denser and stays anchored near the bottom (`35623`, `35703`).
- The home Calendar view menu is a white popup with Day, 3-Day, Week, and Month options and a check mark on the selected option (`35823`). Day, 3-Day, and Week use a compact date strip above an all-day row and a time grid spanning 00:00–23:59. Today is blue; a selected non-today date is black. In 3-Day view, the selected date and following two days sit on a light gray rounded band. The selected column is lightly tinted, and a blue line marks the current time (`35822`, `35824`, `35825`, `35948`). Keep hour labels below the grid's top edge, with inset space above the first hour and below the final hour before bottom navigation. The Month layout uses a Monday-first grid with compact colored entries and blue for today (`35826`).
- The New Event sheet includes a PLACEMENT section with a Project row and an Inbox value chip when opened from home Calendar (`35831`). SecondBrain's added Inbox Events card should use the existing Inbox card visual language; its exact grid arrangement remains a design detail.
- The Event placement picker is a tall bottom sheet with a centered title, light blue Inbox row, tinted expandable area groups, white project rows, and an Unsorted projects section (`35835`). It matches the existing Inbox Move to Project picker (`35724`).
- New SecondBrain surfaces (Library, Inbox Events card, Trip/Journal views, Settings, backup and language controls) should reuse the established typography, rounded white cards, pastel category colors, icon weight, bottom sheets, and blue active state. Their exact compositions are defined by the [complete product specification](product-specification.md), not represented as copied Brainee screenshots.
- Persian uses right-to-left layout with readable mixed-direction URLs, dates, and numbers. Optional Jalali display changes formatted dates and pickers without changing task/event identity or schedule. Dark theme retains the same hierarchy and non-color status labels.

## Interaction states to document and match

For each screen, record default, selected, expanded/collapsed, empty, loading, error, and confirmation states when they are visible in Brainee. Current screenshots cover many default and selected states; loading/error states are mostly absent. The [screen map](screen-map.md) and [open behavior checks](open-questions.md) track those gaps.

## Measurement and asset audit still needed

- Derive exact Flutter logical spacing, corner radii, type scale, icon sizes, shadows, and colors from a representative device capture during visual implementation. The saved screenshots are compressed raster images, so direct pixel copying would be misleading.
- Identify icon equivalents or recreate simple vector icons within the chosen Flutter icon system. Preserve their outline weight and selected-state appearance.
- Check light/dark theme behavior and text scaling using additional reference screens before defining final design tokens.
