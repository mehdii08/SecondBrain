# Inbox workflow evidence

This document records Inbox behavior shown in the shared Brainee screenshots and confirmed by the user. The [complete product specification](product-specification.md) defines SecondBrain behavior for reference gaps. The images are saved in the [screenshot index](screenshots/README.md).

## Capture and visibility

- Inbox has Tasks, Notes, Files, and Links categories (`35672.jpg`). Its Tasks category has an Add Task action (`35718.jpg`).
- The user created a task in Inbox with a due date and confirmed that it appears in Upcoming before being assigned to a project.
- Screenshot `35822.jpg` shows a date-only Inbox task in the home Calendar's all-day row.
- The user confirmed that Task and Event created from the home Calendar's + menu default to Inbox, but the Project placement can be changed to an existing project before saving (`35831.jpg`). An Inbox event appears in Calendar and Upcoming, not Projects. The Brainee Inbox landing screen has no Events tile (`35672.jpg`). SecondBrain will add an Events card to make unassigned events accessible directly from Inbox.
- Brainee's official site says items may stay in Inbox indefinitely.

## Move to Project

The user confirmed that this flow works for all item types in Inbox:

1. Long-press an Inbox item. The context menu shows Select, Move to…, Add to Task, and Delete (`35723.jpg`). The effect of Add to Task is not yet documented.
2. Tap Move to…. A bottom sheet lists Inbox and projects grouped by area, including independent projects under Unsorted projects (`35724.jpg`).
3. Select a destination project. A confirmation dialog names the project and number of items, with Cancel and Move actions (`35725.jpg`).
4. Confirm Move. The item moves to that project, according to the user's observation.

## Brainee details not shown

- Whether moving preserves the item's identity, tags, due date, attachments, and related-item links; preserving them is the intended SecondBrain behavior.
- Whether a folder can be selected as the destination after selecting a project.
- Whether multi-select can move several Inbox items together.
- Whether a timed Inbox task appears in the home Calendar's time grid.
- In Brainee, how an Inbox event is opened, edited, or moved from Calendar or Upcoming. SecondBrain's Events card will provide direct access to those actions.
