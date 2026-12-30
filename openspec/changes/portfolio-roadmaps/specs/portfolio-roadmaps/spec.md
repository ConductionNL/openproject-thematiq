## ADDED Requirements

### Requirement: A project's Roadmaps shows releases as lanes

The project menu MUST have Roadmaps with the tabs Roadmap, Gantt and Calendar, the last two leading to core's own pages. The Roadmap tab MUST show each version as a lane with its target date, state and done count, the epics and features in that version as bars over 13 weeks from the Monday of last week, a diamond on the target date, a line for today, and work without dates as an outline. A bar that runs past its version's target date MUST be marked and explained under the chart. "New release" MUST open core's version form for users who may manage versions.

#### Scenario: A release with epics
- GIVEN version "Release 16.5" with target date 23 October holds the epic "Release 16.5 scope" (5 of 9 children done) and the feature "Nextcloud folder links"
- WHEN a member opens Roadmaps in that project
- THEN the lane "Release 16.5" MUST show "target date 23 Oct 2026", both bars, and "5 of 9" on the epic

#### Scenario: Past the target date
- GIVEN the feature "Nextcloud folder links" finishes on 30 October in "Release 16.5"
- WHEN the Roadmap renders
- THEN the bar MUST carry a warning and the line MUST say it runs past the 16.5 target date

#### Scenario: No dates yet
- GIVEN version "Release 16.6" has no date and its epics have no dates
- WHEN the Roadmap renders
- THEN its lane MUST say "no target date yet" and show the outline "no work packages with dates yet"

#### Scenario: Move the scale
- GIVEN the Roadmap shows 5 October to 3 January
- WHEN the user presses Later
- THEN the scale MUST start four weeks later and the address MUST hold the new start

#### Scenario: Gantt stays core's
- GIVEN the Roadmaps page is open
- WHEN the user picks the tab Gantt
- THEN core's Gantt of the project MUST open

### Requirement: Timelines shows every project on one scale

A global page Timelines MUST list the user's projects in the order and hierarchy of Projects, grouped by portfolio when the area is set up, one 36 px row per project, with chevrons that fold the rows under a portfolio or parent. The Roadmap tab MUST show per row its versions, phases, sprints or stages side by side and its milestones; the Gantt tab one bar per project filled as far as it is done; the Milestones tab every milestone with its project and portfolio. A bar past the scale MUST be cut at the edge. A milestone MUST show its name, date, project and description on hover and on keyboard focus.

#### Scenario: A PM² project and a team
- GIVEN "Northwind rollout Lyon" has core phases and "Team Lyon" has sprints 21 and 22
- WHEN a member opens Timelines
- THEN the row of "Northwind rollout Lyon" MUST show its phases and the row of "Team Lyon" its two sprints

#### Scenario: Fold a portfolio
- GIVEN Timelines shows the portfolio "Digital services" with six rows under it
- WHEN the user presses its chevron on the Roadmap tab
- THEN the six rows MUST hide on that tab only

#### Scenario: Milestone by keyboard
- GIVEN the Gantt tab shows the milestone "Go-live Lyon phase 2"
- WHEN the user tabs to it
- THEN its name, date, project and description MUST show

#### Scenario: Milestones list
- GIVEN three milestones in two portfolios, one overdue
- WHEN the user opens the Milestones tab
- THEN the overdue one MUST come first under Overdue, and each MUST name its project and portfolio

#### Scenario: No baseline or capacity
- GIVEN an instance without an Enterprise token
- WHEN Timelines renders
- THEN it MUST NOT offer a capacity, scenario or baseline tab
