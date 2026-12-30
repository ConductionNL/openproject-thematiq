## Context

Builds on `portfolio-ways-of-working` (switch, setup, `Portfolio::Level.of`, presets, dialog). Community only; no `EnterpriseToken`.

## Level rules (`Portfolio::LevelRules`)

| Level | Allowed parent levels | Notes |
|---|---|---|
| Portfolio | none (top) | |
| Programme | Portfolio, or top | |
| Solution train | Portfolio | |
| Release train | Portfolio, Programme, Solution train | |
| Team | Release train, or top | a team never sits under a project |
| Project | Portfolio, Programme, or top | never under a train or a team |
| Subproject | Project, Subproject | |

- A project without a Level counts as Project (or Subproject under a project) and is never refused for having no level.
- `LevelRules.check(level, parent_level)` is pure and returns nil or an error key. Messages (en / nl): "A team sits under a release train or on its own." / "Een team staat onder een release train of op zichzelf.", "A project does not sit under a train or a team." / "Een project staat niet onder een trein of een team.", "A subproject needs a project as its parent." / "Een subproject heeft een project als ouder nodig.", "A portfolio sits at the top." / "Een portfolio staat bovenaan.", "A solution train sits under a portfolio." / "Een solution train staat onder een portfolio.", "A release train sits under a portfolio, a programme or a solution train." / "Een release train staat onder een portfolio, programma of solution train.".
- Checked in the New project dialog (before create), and in a guarded prepend of `Projects::BaseContract#validate` that adds the error to `parent` or to the Level attribute when either changes. Children are checked too: changing a project's level to Team while it has a subproject of level Project is refused with "Team Lyon has subprojects that cannot sit under a team: Pilot." The check calls `super` first and only adds errors; with the guard tripped, core saves without the check and the steering page lists the misplaced item under "Not in a valid place" (nl: "Niet op een geldige plek").

## Portfolio steering page

- Global menu item "Portfolio steering" (nl: "Portfoliosturing"), address `/portfolio-steering`, after Projects, for users who are a member of at least one project of level Portfolio (or an administrator with "Show all projects"). It does not replace, hide or touch core's own "Portfolios" item or page (core shows its Enterprise notice there; that stays OpenProject's).
- Head: title, the line "Every portfolio with its items and their ways of working." (nl: "Elk portfolio met zijn onderdelen en hun werkwijzen."), Filter, Export (CSV of the visible rows), and "Portfolio item" (opens the New project dialog with Portfolio or Project preselected and the parent set when one portfolio is filtered).
- Tabs (a row of link tabs; later changes add theirs): All (this change), then Strategic goals (`portfolio-goals`), Portfolio kanban (`portfolio-intake-and-decisions`), Release trains (`portfolio-pi-planning`), Programmes (this change). A tab whose change is not built does not show.
- **All**: search ("Search by name, train or project"), Expand all / Collapse all. Table columns: ID (core's project id as `#30`), Portfolio item (kind icon from project-kinds, name, grey note: "2 release trains", "2 projects", "delivered by Team Lyon"), Label (level), Ways of working (chips: the item's own and its children's distinct ways), Owner (avatar, name, the role they hold there), Budget <year> (bar spent of budget, from core's budgets and cost/time entries of the item and its descendants; empty when the costs module is off or the user lacks `view_budgets`), Status (core's project status: on track, at risk, off track, not set), Goals (count from `portfolio-goals`, column hidden until built).
- Group rows: every project of level Portfolio the user can see, grey, with "#1 Digital services · owner Anke Petersen". Items are its direct children; a chevron opens the next level (trains under a solution train, teams under a release train, projects under a programme, subprojects under a project), each level indented one step. Items start folded, except when the list has one portfolio. Projects outside any portfolio come last under "Not in a portfolio" (nl: "Niet in een portfolio").
- Filter (panel, as core's project list filter): Status, Level, Way of working, Owner, Value stream, Portfolio. The filter is kept in the URL.
- One query for all visible projects (`Project.visible(user)` with ancestors), custom values preloaded; no N+1 (a test counts queries).
- **Programmes**: each project of level Programme in the portfolio: ID, name, budget, its projects with ID, way of working, current phase or stage, budget and owner. Each opens its overview.

## Portfolio overview frame

For a project of level Portfolio the overview frame (registry of `portfolio-ways-of-working`) shows five tiles: items (count of direct children), need attention (children at risk or off track), budget spent (of the portfolio and its descendants), goals (from `portfolio-goals`, hidden until built), next board meeting (the next core meeting in the portfolio, else "No meeting planned"). Below: purpose (core project description), owner, ways of working chips, the items table as on the steering page (one portfolio), and the hierarchy tree.

## Train page

- A project of level Solution train or Release train gets a train frame on its overview.
- Solution train: its release trains (cards: name, value stream chip, teams count, status), the epics of the train project (work packages of type Epic), solution roles (members by role name: Solution train engineer, Solution management, Solution architect, Business owner).
- Release train: its teams as cards (name, way of working, current sprint name and goal from the team's backlogs sprint, day x of y, planned points of capacity, velocity of the last three sprints, product owner and Scrum master by role names), the features of the train and its teams (work packages of type Feature in the train and team projects that are open) with team, sprint, status; the roles (Release train engineer, Product management, System architect, Business owner); milestones (work packages of type Milestone in the train). It never shows a finish date; it says "Long-lived" (nl: "Blijvend").

## Team page

- A project of level Team (or with Way of working Scrum or Kanban) gets a team frame on its overview. Header: release train as a link, "Team · Scrum" label, "No finish date" (nl: "Geen einddatum").
- Sprint block (Scrum): core backlogs' active sprint of the project (`Sprint` in modules/backlogs; on Community one active sprint per project, which fits a team): name, goal (core's `SprintGoal`), day x of y, planned story points against capacity, the sprint's work packages (ID, type, subject, status, assignee, points), and core's burndown for that sprint. Capacity is the team's points per sprint, kept as the project attribute "Capacity per sprint" (setup key `capacity`, integer); without it the block shows points without a capacity.
- Kanban: no sprint; the block shows the board's columns with counts and the oldest open item.
- Team backlog: the top 10 of core's product backlog, ranked as core ranks it, with "Ready" when the item has story points and a description, else "Not ready: no points" (or "no description").
- Velocity: done points of the last five closed sprints as bars, with the average.
- Members: each with role and, when `portfolio-hours` is built, hours this week. Delivers for: the attribute, each name linked when a project of that name is visible.
- Sprints page: menu item "Sprints" after Backlogs in a team: every sprint of the project, newest first, with dates, goal, done of planned points, carry-over (open items moved to the next sprint) and the link to core's sprint board. No budget anywhere on a team.

## Risks

- `Projects::BaseContract` is core's central contract; the prepend only adds errors after `super`, and is guarded like the shell's overrides.
- The backlogs module's model names (`Sprint`, `SprintGoal`, burndown) changed in 17.x; written against 17.9.1 and guarded.
