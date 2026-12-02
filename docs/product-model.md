# SecondBrain product model (draft)

This document records the model from the initial description, screenshots, and decisions. The screenshots come from Brainee; see [reference-research.md](reference-research.md) for verified public descriptions. The [complete product specification](product-specification.md) defines intended SecondBrain behavior and [decisions.md](decisions.md) records accepted choices.

## Organization

- An **area** groups a broad part of life, such as work, personal life, or health.
- An area can contain several **projects**.
- A project can belong to one area or be independent of all areas.
- Projects can move into or out of areas.
- A project contains **tasks** and other content. Inbox accepts tasks, notes, files, and links before they are assigned to a project; the user also confirmed Calendar-created events save to Inbox.

## Project properties shown in screenshots

- Creating a project starts with a type selector. General, Trip, and Journal are available in the reference app; other types are shown as coming soon.
- The project form has a name, optional area (`No area` is an explicit choice), status, optional due date, icon, color, and shade.
- The status choices shown are Idea, Planned, In Progress, Completed, and Cancelled. Planned is selected in the example.
- The area list groups projects under collapsible areas and shows independent projects under `Unsorted projects`.
- Brainee's public description says projects can also have nested folders containing all five content types. The folder UI has not yet been shown in the shared screenshots.

## Tasks and related content

- The quick task form shows a title, description, date, priority, folder, tags, files, and links. A task row also shows a completion control, scheduled time, priority, and tag.
- The initial description mentioned task color and icon, but the supplied task screens have not confirmed how those are set.
- Notes, files, links, and events can exist in a project on their own and can optionally be attached to a task. Whether each type allows multiple attachments per task needs a precise rule.
- Tasks appear on the calendar when their dates apply. Whether tasks have a separate start date remains to be confirmed.
- Brainee's public descriptions confirm subtasks, recurring tasks, and multiple reminders. They describe recurrence based on either due date or completion date.
- The task detail screenshot shows status, priority, date, time, repeat, reminder count, tags, subtasks, and related content. See [task-workflow.md](task-workflow.md) for the observed picker options.
- `Unsorted` in a task's folder picker means directly inside the project. Tags are divided into project tags and global tags.
- A task can link to at least a file and a URL item at once. The linked-content picker can select an existing item or create a new one.
- Task status choices are To Do, In Progress, Done, and Skipped. Custom recurrence can be based on due dates or completion date. A custom reminder uses an offset in days, hours, and minutes.

## Project content

- A project has bottom tabs for Tasks, Notes, Files, Links, and Calendar.
- Its add menu offers Task, Note, File, Link, and Event.
- The note editor accepts freeform content and shows image, camera, and text-format controls.
- File upload offers camera, photo library, and files. The project Files tab shows storage usage and file previews.
- A link has a URL, optional title, and optional description. The reference app says title and description can be filled from the URL.
- An event has a title, description, all-day setting, start and end date/time, repeat, reminders, and color/shade.
- The captured project Calendar shows a task on a time grid. SecondBrain's project Calendar also renders project events, as defined in the complete specification.
- The home Calendar shows a date-only Inbox task in an all-day row and a timed project task on a three-day time grid (`35822.jpg`). The selected day is tinted and a horizontal line marks the current time.

## Navigation and cross-project views

- The home bottom navigation shown in the screenshots is Projects, Upcoming, Inbox, and Calendar.
- The project bottom navigation is Tasks, Notes, Files, Links, and Calendar.
- Upcoming shows dated items from projects grouped by day, with counts and filters for project, area, and type. The screenshot contains a task and all-day items that appear to be events; the exact inclusion rules remain to be confirmed.
- The Brainee Inbox presents Tasks, Notes, Files, and Links as capture categories. Its empty state says captured items wait there until moved into a project. Calendar-created events can also be placed in Inbox and then appear in Calendar and Upcoming, but the reference has no Events tile. SecondBrain will add an Events card for unassigned events. Inbox is not a collection of items already assigned to projects.
- The user verified in Brainee that a task with a due date can remain in Inbox and still appear in Upcoming.
- The user also verified that long-pressing any Inbox item exposes Move to…, followed by a project picker grouped by area and a confirmation dialog. See [inbox-workflow.md](inbox-workflow.md).
- The user's initial description asks for app-wide access to notes, files, and links across projects. This is a SecondBrain requirement even though the captured Brainee screens show only project tabs and Inbox. The exact entry point will be designed in the full specification.

## Examples from the initial description

- **Work area:** a Vinsta company project with its related tasks.
- **Personal life:** Tapris was mentioned as a personal project. Health routines and gatherings with friends were also mentioned as possible personal activities; their exact project and task structure is undecided.
- **Independent projects:** a wish list or home shopping project could exist without an area.

These are examples, not fixed categories or required starter content. The organization should remain flexible.

## Reference details not shown in current screenshots

- Brainee's exact nested-folder screens, cross-project link limits, and recurrence completion behavior are not visible. The complete specification supplies SecondBrain rules for them.
- The precise spacing and icon for SecondBrain's Library entry will be reviewed during visual design; its Projects-header entry point is already specified.
