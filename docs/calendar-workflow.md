# Calendar workflow evidence

This document records the Android home Calendar shown in [screenshots 35822–35827](screenshots/README.md). The project Calendar has a separate example in `35640.jpg`. Interactions not visible in the screenshots remain Brainee reference gaps; the [complete product specification](product-specification.md) defines intended SecondBrain behavior.

## Entry and view selection

- Calendar is the fourth home navigation destination. The active tab uses a blue icon and label.
- The header contains two icons and an add action. The icon with vertical columns opens the view menu in `35823.jpg`.
- **Confirmed by the user:** tapping the other header icon scrolls both the date and time to now.
- The menu offers **Day**, **3-Day**, **Week**, and **Month**. In the captured menu, 3-Day is selected with a check mark. Selecting each option changes the layout, as shown in `35824.jpg`–`35826.jpg`.
- Tapping **+** opens a small popup with **Task** and **Event** (`35827.jpg`). **Confirmed by the user:** Task opens the same bottom sheet used to create a task inside a project; Event opens the event creation bottom sheet. The Project placement defaults to Inbox (`35831.jpg`), can be changed to an existing project, and determines where the new item is saved. An item left in Inbox does not appear on the Projects tab but appears in Calendar and Upcoming when dated. Brainee's exact selected-date/time prefill is unobserved; the [complete specification](product-specification.md) defines SecondBrain's behavior.
- Tapping the Event form's **Project** row opens a **Move to Project** bottom sheet (`35835.jpg`). It lists Inbox first, projects under expandable area groups with counts, then independent projects under Unsorted projects. The same layout is used when moving an existing Inbox item (`35724.jpg`). The result of selecting a destination during creation has not yet been captured.

## Day, 3-Day, and Week

| View | Observed layout |
| --- | --- |
| Day (`35824.jpg`) | A seven-date strip stays above one full-width day column. The date-only Inbox task spans the all-day row; the timed project task spans the selected day's time column. |
| 3-Day (`35822.jpg`) | A seven-date strip stays above three day columns. The selected day is tinted; date-only content is in the all-day row, and a timed task appears at its time. |
| Week (`35825.jpg`) | Seven date columns are visible; in this capture they run Wednesday through Tuesday, starting on the selected date. Entries are clipped or abbreviated to fit narrow columns. |

- The selected date uses a blue circle in the date strip and day heading. A blue horizontal line and time label mark the current time on the timed grid.
- A date-only Inbox task is visible together with a timed project task on the home Calendar. The screenshots do not yet establish placement for a timed Inbox task.
- The capture does not show scrolling, swiping, dragging, editing, or the behavior when switching dates. Those interactions still need evidence.

## Month

- `35826.jpg` shows a Monday-first month grid. The selected date uses a blue circle. Tasks appear as compact colored labels inside date cells.
- The month view continues into the next month below December, so its vertical content is not limited to one month.
- The blue `Peiqiri` entries appear on Dec 31 and in January. The screenshot does not establish whether these are repeated events, repeated tasks, or multiple items.
- The screenshots do not establish how tapping a date or item, scrolling, filtering, or overflow on a crowded date works.

## Remaining checks

1. Determine whether the selected Calendar date/time is prefilled and how Calendar and Upcoming open or manage an Inbox event in Brainee. SecondBrain will provide a dedicated Inbox Events card. Check go-to-now behavior in Month view.
2. Observe how events, timed Inbox tasks, repeated occurrences, and multi-day items render in each view.
3. Check date navigation, scroll behavior, item opening, drag/create/move/resize, and switching between views.
4. Check whether the project Calendar offers the same four views and which items its scope includes.
