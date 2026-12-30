## Why

A release train plans a program increment (PI): about ten weeks of iterations in which its teams commit to features, objectives with business value, and the dependencies and risks between them, ending with a confidence vote. Gina's boards OpPiPlanning, OpPortfolioPiPlanning, OpPortfolioBacklogs, OpBacklogs, OpPortfolioRoadmaps and the Release trains tab of OpPortfolios (her ADRs 0006, 0027, 0028) draw it. OpenProject has none of it: no PI, no program board, no ROAM, no vote. On Community a project has one active sprint (several are Enterprise, `multiple_active_sprints`) and sprints cannot be shared across projects (Enterprise, `sprint_sharing`); that fits, since every team is its own project with its own sprints, and a PI is the plugin's own calendar that the teams' sprints fall into by date.

This is a new application on top of OpenProject, not theming. **Drafted: Ruben decides before it is built.**

## What Changes

- **Program increments**: a release train keeps its PIs (name, start, number of iterations, iteration length, an IP iteration). Iterations are dates; a team's sprint belongs to the iteration its start date falls in.
- **PI planning** (nl: "PI-planning") on a release train: a grid of the train's teams against the iterations and IP, each cell with planned points against the team's capacity (red over capacity) and the features and milestones planned there; tabs PI planning, ART backlog, ROAM, Confidence.
- **PI objectives**: work packages of type PI objective in each team, with planned and actual business value (1 to 10) and committed or not.
- **Dependencies**: core relations between features of different teams, listed with their state and the iteration they are needed in.
- **ROAM board**: the PI's risks (type Risk with the ROAM field) in four columns.
- **Confidence vote**: each member of the train votes 1 to 5 per team and for the train once per PI.
- **On a portfolio**: PI planner across its release trains, the Release trains tab on Portfolio steering, and the portfolio roadmap by PI (epics as bars over the PIs they span).
- **Backlogs by level**: the portfolio backlog of epics ranked by WSJF (from `portfolio-intake-and-decisions`), the ART backlog of features against the train's capacity.

## Not taken from Gina's design

- Sprint change approval by the RTE, the predictability tab, the program board's dependency drawing as lines: later.
- Sharing one sprint across teams: Enterprise; each team keeps its own sprints, aligned by date.

## Impact

- Tables `thematiq_portfolio_increments`, `thematiq_portfolio_capacities`, `thematiq_portfolio_votes`; setup keys for the type PI objective and the fields Business value planned, Business value actual, Committed.
- `Thematiq::Portfolio::PiPlanningController`, `Portfolio::Increment` (pure date math).
