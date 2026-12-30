## Why

Gina's boards (OpProjects, OpPortfolios, OpPortfolioPage, OpSolutionTrain, OpReleaseTrain, OpTeam, OpSprints; her ADRs 0005, 0012, 0014, 0017, 0027, 0028) model a portfolio as a tree of ordinary projects, each with a level: portfolio, programme, solution train, release train, team, project, subproject. Agile work runs in long-lived teams under trains; classic work runs in temporary projects under programmes. Every level has a page that shows what that level steers by, and one steering page lists every portfolio with its items.

OpenProject sells portfolios and programs as an Enterprise add-on (`portfolio_management`). On Community this change builds the plugin's own levels on core's project hierarchy with the Level attribute from `portfolio-ways-of-working`; it never unlocks or imitates OpenProject's Enterprise portfolio pages, and it reads OpenProject's own portfolio and program workspaces where an instance has them.

## What Changes

- **Level rules**: which level may sit under which, checked in the New project dialog and when a parent or level changes in core's project settings, with a message in plain words.
- **Portfolio steering** (nl: "Portfoliosturing"): a global page, its own address and name next to core's Portfolios item, with the portfolio backlog: every portfolio as a grey group row, its items one step in (solution trains, release trains, programmes, projects), each with ID, level label, ways of working as chips, owner, budget bar, status and goal count; items fold open to their trains and teams or projects.
- **The portfolio's overview**: a frame with purpose, owner, ways of working, budget, goals and its items.
- **Train page**: a solution train with its release trains, a release train with its teams, current sprints and features.
- **Team page**: a team's sprint (core's backlogs sprint) with goal, items, planned points against capacity, burndown, velocity, members and who it delivers for; Sprints in the team's menu.

## Not taken from Gina's design

- OpenProject's Enterprise portfolio and program workspaces as the model (her ADR 0038): the levels are an attribute here.
- Value streams as projects (her ADR 0014 already dropped this); a value stream is a list attribute on trains and epics, filterable only.
- Role-specific global menus (her persona boards): one menu for everyone; permissions hide what a person may not see.
- The portfolio kanban and the strategic goals tab: in `portfolio-intake-and-decisions` and `portfolio-goals`. The release trains tab with the program board: in `portfolio-pi-planning`. Budget figures come from `portfolio-finances` once built; until then the budget bar shows core's budgets of the item.

## Impact

- `Portfolio::Level`, `Portfolio::LevelRules`, guarded prepend of `Projects::BaseContract` (validation), controllers `Thematiq::Portfolio::SteeringController`, `TrainsController`, `TeamsController`, frames for the overview.
- Setup adds the attribute `value_stream` (list, values entered by the administrator, starting empty) and the role names Product owner, Scrum master, Release train engineer used for display only.
- No new tables.
