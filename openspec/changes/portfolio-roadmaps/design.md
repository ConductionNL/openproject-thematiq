## Context

Part of the portfolio area (switch and rules in `portfolio-ways-of-working` design.md). Both pages are read only, server rendered SVG-free HTML (bars are absolutely positioned elements in a CSS grid), so the shell's tokens style them.

## Time scale (`Portfolio::TimeScale`, pure)

- Roadmap tabs run in weeks: 13 weeks from the Monday of last week; "Earlier" and "Later" move by 4 weeks; "Today" returns. The range is in the URL (`from=2026-10-05`).
- Gantt and Milestones tabs of Timelines run in months: 6 months from the first of last month, moving by 3.
- A bar is placed from its start to its finish date; a bar that runs past the scale is cut at the edge with a cut mark, and its full dates stay in its label. A work package with only a finish date is a milestone diamond; without dates it is listed in the lane's outline row.
- Unit tests for positions, clipping, week starts on Monday, and a range that crosses a year.

## Project Roadmaps

- Menu item "Roadmaps" in the project menu (group Plan), shown when work package tracking is on, permission `view_work_packages`. The page title is "Roadmaps" with the line "<range>, <n> work packages, <n> milestones, <n> releases".
- Link tabs (shell-navigation's pill and tab style): Roadmap (this page), Gantt (core's `/projects/<id>/gantt`), Calendar (core's calendar when `calendar_view` is on). Tabs to modules that are off do not show.
- Lanes: the project's shared and own versions (core `Version`, `project.shared_versions`), open ones first by effective date, then those without a date, then closed versions folded under "Closed releases" (nl: "Gesloten releases"). Each lane: name, target date ("target date 23 Oct 2026" or "no target date yet"), state chip (core's version status open, locked, closed shown as In progress when it has done work, Planned, Not planned when it has no work), "<done> of <all> work packages done".
- Bars: the work packages in that version whose type is Epic or Feature (by the setup's keys; without the area's setup, the types named Epic and Feature; without those, every work package with children), each from start to due date, coloured by its type colour from core, with its subject, type and "<done children> of <children>". A bar ending after the version's date gets a warning mark and the line under the chart: "<subject> runs past the <version> target date; move it to <next version> or plan it shorter." (nl: "<onderwerp> loopt voorbij de streefdatum van <versie>; verplaats het naar <volgende versie> of plan het korter.").
- "New release" (nl: "Nieuwe release") opens core's new version form, for users with `manage_versions`.
- A bar opens the work package in core's split view.

## Timelines (global)

- Global menu item "Timelines" (nl: "Tijdlijnen"), address `/timelines`, for every signed in user; it lists the projects the user is a member of (and public ones), with "Show all projects" for administrators as on Projects.
- Rows: the same order and hierarchy as core's project list; with the portfolio area set up, grouped by portfolio as on Portfolio steering (portfolio grey row, levels indented, chevrons fold the rows under them, per tab). Filter: portfolio, status, and the switch "All my projects" / "Led by me" (owner attribute or project admin role).
- **Roadmap tab**: one 36 px row per project showing side by side what frames its way of working: versions (as segments with their name), core project phases (PM², by phase colour), the active and planned sprints of a team (backlogs), stages of `portfolio-stages-and-logs` once built; the project's milestones as diamonds. A project with none of these shows "No dates yet" as an outline.
- **Gantt tab**: one bar per project from its earliest start to its latest due date of its work packages (or its phases when it has them), filled as far as it is done (closed of all work packages), in its project status colour. A milestone shows its name, date, project and description in a hover card that also opens on keyboard focus.
- **Milestones tab**: every work package of type Milestone in the listed projects, in date order: date, subject, project, portfolio, status; overdue ones first under "Overdue".
- One query per tab for the visible projects and their dated items, preloaded; tests count queries.

## Risks

- A large instance has thousands of projects: Timelines pages by 50 top-level rows with "Show more", and the Roadmap of a project caps lanes at 20 open versions.
