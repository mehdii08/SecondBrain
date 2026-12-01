# Brainee reference research

The shared screenshots come from **Brainee**. This document supplements the screenshots with public descriptions of the reference app. It describes Brainee, not automatic requirements for SecondBrain. The user's product decisions in [decisions.md](decisions.md) take priority when they differ.

Checked on 2026-12-01:

- [Official Brainee site](https://trybrainee.app/)
- [Brainee on Google Play](https://play.google.com/store/apps/details?id=com.SerhiiHryn.SecondBrain)
- [Brainee on the App Store](https://apps.apple.com/us/app/brainee-second-brain-notes/id6759354306)

## Organization and relationships

- Areas contain projects; projects can contain nested folders. The official site says folders can hold the five content types: tasks, notes, events, files, and links.
- Tags label items across projects. Linked Items connect related records, for example a task to a note or a file to an event.
- The App Store description mentions moving records between projects, drag and drop, multi-select, and project progress indicators.

## Tasks and planning

- Tasks support subtasks, priorities, due dates, repeating rules, and reminders. The App Store description says repeating tasks may recur from their due date or from completion, and may have multiple reminders.
- Upcoming lists tasks and events with search and project, area, type, and priority filters. The App Store description also mentions Overdue and No date groups.
- The official site lists Day, 3-Day, Week, Month, and Year calendar views, plus drag to create, move, and resize. The App Store description lists Day, 3-Day, Week, and Month, so Year view availability should be verified in the Android app before being treated as required.
- Events support repeat rules, reminders, colors, and time-zone handling.

## Capture and content

- Inbox captures items without organizing them immediately. The official site explicitly says they may be organized later or left there.
- The official site describes Android/iOS share-sheet capture, app-icon quick actions, and widgets. These are reference features beyond the current screenshot set.
- Notes have rich text with headings, checklists, code blocks, images, and links.
- Files include images and PDFs with thumbnails; the reference app describes camera capture and compression.
- Links can fetch titles, preview images, and favicons from a URL.

## Specialized project types

- **Trip:** The App Store describes a day-by-day itinerary, packing list, documents, places, links, photos, notes, cover photo, and countdown.
- **Journal:** The App Store describes dated entries, moods, photos, streaks, and timeline/chart views.
- The App Store says a project can switch between General, Trip, and Journal without moving or deleting its content.

## Limits of this research

These pages are feature descriptions, not a complete interaction specification. They do not establish the exact Android task editor, how a dated Inbox task appears in Upcoming, the full details of moving an Inbox item, or the precise appearance and gestures of each screen. The screenshots and further inspection of the running app remain the visual and interaction reference.

No Kanban view was found in the official site or the store descriptions checked. The initial mention of Kanban may describe a desired future view rather than a current Brainee feature; this needs confirmation before it becomes a requirement.
