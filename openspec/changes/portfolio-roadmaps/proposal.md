## Why

OpenProject's Gantt lists work packages one tall row each, per project, and its Roadmap page is a list of versions. Gina's boards (OpGantt with the tab Roadmap, OpCalendar, OpTimelines; her ADR 0030) give a team a roadmap of releases as lanes with their epics and features under them, and give a manager every project on one time scale. Both read only what core already stores: versions with dates, work packages with dates, types and versions, project phases, sprints and milestones. That makes this fully Community.

## What Changes

- **Roadmaps** in the project menu (nl: "Roadmaps"): a page with link tabs Roadmap, Gantt (core's Gantt, untouched) and Calendar (core's calendar). The Roadmap tab draws each version with a target date as a lane: name, target date, state, "5 of 9 work packages done"; the epics and features in that version as bars from their start to finish date, with their type and done count; a diamond on the target date, a line for today, and a warning when a bar runs past its version's date. Versions without dates or work without dates show as an outline: "no work packages with dates yet".
- **Timelines** in the global menu (nl: "Tijdlijnen"): the projects of Projects on one scale, grouped by portfolio when the area's levels exist, one 36 px row per project. Tabs Roadmap (each project's frame: versions, phases, sprints or stages side by side, and its milestones), Gantt (one bar per project, filled as far as it is done) and Milestones (every milestone in one list with its project and portfolio).

## Not taken from Gina's design

- The Timelines tab "Capacity and scenarios": its baseline needs OpenProject's baseline comparison (Enterprise, `baseline_comparison`) and its capacity needs resource management (Enterprise, `resource_management`). Left out.
- The portfolio roadmap by program increment: in `portfolio-pi-planning`, since it needs program increments.
- Export PDF of the Gantt is core's (Enterprise `gantt_pdf_export`); Roadmaps and Timelines offer the browser's print with a print stylesheet instead, under "Print" (nl: "Afdrukken").
- The critical path Gina computes for the Gantt: not in this change.

## Impact

- `Thematiq::Portfolio::RoadmapsController` (project), `TimelinesController` (global), `Portfolio::TimeScale` (pure: weeks, positions, clipping), `assets/timelines.js` (folding, hover cards).
- A project menu item "Roadmaps" registered for projects with the work package module; core's own "Roadmap" item stays where core puts it.
- No tables.
