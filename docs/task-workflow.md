# Task workflow evidence

This document records what the Brainee task screenshots visibly show. It is an evidence record; the [complete product specification](product-specification.md) defines SecondBrain behavior for gaps in the reference. The [screen index](screenshots/README.md) contains the saved images.

## Task detail

Screenshot `35702.jpg` shows an existing task as a large sheet with a completion control, title, description placeholder, status (`To Do`), priority (`High`), date, time, repeat (`Every day`), reminder count, and tag. Below these are collapsible **Sub-tasks** and **Related Content** sections.

The Sub-tasks section has an add action and an empty state. Related Content shows a count, tabs for All, Notes, Events, Files, and Links, a file thumbnail, a link card, and a `Link existing` action. This confirms that one task can relate to at least a file and a link simultaneously. The screenshots do not yet establish how many of the same type may be linked.

## Quick creation controls

Screenshots `35703.jpg`–`35706.jpg` show the quick task sheet and its date, time, and priority pickers. The date and time have separate controls. The time picker uses 24-hour time in the shown device setting. Priority choices are High, Medium, Low, and No Priority.

## Repeat and reminders

Screenshot `35707.jpg` shows repeat choices: Never, Every day, Every weekday, Every week, Every month, Every year, and Custom. The weekly, monthly, and yearly rows display the chosen weekday or calendar date.

Screenshots `35715.jpg` and `35716.jpg` show the Custom Repeat editor. It has a repeat type of **By Due Dates** or **By Completion Date**, and a frequency of every N days, weeks, or months in the visible picker. Other units may be available by scrolling; they are not shown.

Screenshot `35708.jpg` shows reminder choices: None, On time, 5 minutes before, 15 minutes before, 30 minutes before, 1 hour before, 1 day before, and Custom. The task detail shows a reminder count. Multiple reminders are described in Brainee's public listing, but the exact multi-select flow is not yet visible.

Screenshot `35717.jpg` shows Custom reminder as a time offset before the task, with separate day, hour, and minute controls. The shown selection is 1 hour before.

## Task status

Screenshot `35714.jpg` shows the status choices **To Do**, **In Progress**, **Done**, and **Skipped**. The completion circle is separate on the task detail screen; the relationship between tapping it and setting Done remains to be verified.

## Folder, tags, and related items

Screenshot `35709.jpg` shows a project folder picker. `Unsorted` means placing the task directly in the project; `Add folder` creates a folder. The shown project has no folders yet.

Screenshot `35710.jpg` separates **Project Tags** and **Global Tags**, each with its own create action. The picker uses selection controls and confirms with a check button.

Screenshots `35711.jpg` and `35712.jpg` show `Link Items` pickers for existing files and URL links. Each offers a search field, selectable items, and a way to create a new item without leaving the picker.

## Inbox task behavior

The user confirmed that an Inbox task with a due date appears in Upcoming. Screenshot `35822.jpg` also shows a date-only Inbox task in the home Calendar's all-day row.

## Brainee details not shown

- How the completion control relates to Done status.
- Whether a task can have a separate start or scheduled date in addition to its due date.
- Recurrence behavior after completion or editing; availability of additional Custom Repeat frequency units.
- Subtask editing and completion behavior.
- Limits and direction of cross-item links, including links across projects.
- Whether task color or icon can be changed.
