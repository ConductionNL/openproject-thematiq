## Context

Part of the portfolio area (rules in `portfolio-ways-of-working` design.md), building on levels (`portfolio-hierarchy`). Community: one active sprint per team project, no shared sprints.

## Data

- `thematiq_portfolio_increments`: `id`, `project_id` (the release train, FK cascade), `name` ("PI 26.4"), `starts_on` (a Monday), `iterations` integer (default 5), `iteration_weeks` integer (default 2), `ip_iteration` boolean (default true), timestamps; unique on project and name. `Portfolio::Increment#iterations` returns `[{key: "I1", starts_on:, ends_on:}, ... , {key: "IP", ...}]`. The PI ends at the end of IP (or of the last iteration). PIs of one train do not overlap.
- `thematiq_portfolio_capacities`: `increment_id`, `team_project_id`, `iteration_key`, `points` integer; default when absent: the team's attribute Capacity per sprint (`portfolio-hierarchy`).
- `thematiq_portfolio_votes`: `increment_id`, `team_project_id` (null for the train), `user_id`, `value` 1 to 5, timestamps; unique on increment, team, user. Votes are visible to members of the train once the vote is closed (`increments.vote_closed_at`).

## Mapping to core

- A team's work in an iteration: work packages in the team project whose version is a backlogs sprint whose start date falls in the iteration. Planned points: sum of story points of those work packages. A feature sits in a cell by its own sprint, or, when its children are in sprints, in the iteration of its latest child.
- Features: work packages of type Feature in the train or team projects; a feature's team is its project. Epics live in the portfolio (parent relation across projects, as core allows).
- Milestones: type Milestone with a due date inside the iteration.
- PI objectives: type PI objective in a team project, version = none, start and due inside the PI, with the fields Business value planned, Business value actual (integer 1 to 10) and Committed (boolean).
- Dependencies: core relations (`blocks`, `precedes`, `requires`) between features or stories of different team projects in the PI; state: Planned when the predecessor's iteration is before the successor's, At risk when equal, Late when after or the predecessor is past its due date and open.
- Risks: type Risk (`portfolio-stages-and-logs` setup) in the train or teams, due inside the PI, with ROAM.

## Pages

- **PI planner** in the release train's menu ("PI planner", nl: "PI-planner"), `/projects/<id>/pi`: PI picker (current first), "Plan PI <next>" (opens a form for the next PI, prefilled after the current one, for users with the area's new permission `manage_increments`), "Add feature" (core's new work package form with type Feature).
  - Tab **PI planning**: the grid (rows teams, columns iterations and IP), cell "19 of 24 points" and its cards (#id, subject, type colour), red over capacity; capacity editable per cell by `manage_increments`. Under it PI objectives per team (team, objective, planned, actual, committed) and Dependencies (subject, from, to, needed in, state).
  - Tab **ART backlog**: features of the train and teams not done: ranked by core's backlog position, with "Committed to PI 26.4" or "Ready for next" (has points and a description) or "Refining".
  - Tab **ROAM**: four columns Resolved, Owned, Accepted, Mitigated with the PI's risks; dragging a risk changes its ROAM field through core's API.
  - Tab **Confidence**: per team and for the train, the person's vote (five buttons 1 to 5) and, once closed, the average and count; "Close the vote" for `manage_increments`.
- **On a portfolio**: the same PI planner across its release trains (rows trains, each folding to its teams), for the PI of the same name in each train; a train in the grid opens its own planner. Voting and capacity stay on each train. A portfolio without trains says "This portfolio has no release trains." The Release trains tab on Portfolio steering lists each train with its current PI, progress (days gone), planned and actual business value, and a link to its planner.
- **Portfolio roadmap by PI**: on the portfolio's Roadmaps (from `portfolio-roadmaps`) a tab "By PI": a column per PI of its trains, epics as bars from their start to finish, done (closed), committed (has features committed in a PI) or forecast (dashed), sections per train folding.
- **Portfolio backlog**: on the portfolio's backlogs page the epics of the portfolio ranked by WSJF (needs `portfolio-intake-and-decisions` for the fields; until then by core's position) with business value, time criticality, risk reduction and job size.
