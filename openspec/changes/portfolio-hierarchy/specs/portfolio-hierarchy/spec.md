## ADDED Requirements

### Requirement: Levels follow their rules

A project's level MUST fit its parent's level by the table in design.md, in the New project dialog and whenever a parent or a level changes in core's project settings, including the levels of its children. A refusal MUST name the rule in plain words. A project without a level MUST never be refused for that. The check MUST only add errors after core's own validation.

#### Scenario: A team under a project
- GIVEN a project "Records archive migration" of level Project
- WHEN a project admin moves "Team Lyon" (level Team) under it
- THEN the save MUST be refused with "A team sits under a release train or on its own."

#### Scenario: A project under a train
- GIVEN the New project dialog with Project chosen
- WHEN the user picks the release train "Workplace ART" as parent
- THEN the dialog MUST refuse with "A project does not sit under a train or a team."

#### Scenario: A team on its own
- GIVEN the New project dialog with Team chosen and no release train
- WHEN the user creates "Team Field"
- THEN "Team Field" MUST be created at the top

#### Scenario: Children checked
- GIVEN "Pilot" (level Project) is a child of "Team Lyon" from before the area was on
- WHEN someone sets the level of "Team Lyon" to Team again
- THEN the save MUST be refused and name "Pilot"

### Requirement: Portfolio steering lists every portfolio with its items

A global page "Portfolio steering" MUST list, for the user's visible projects, every project of level Portfolio as a group row with its direct children as items, one row each with ID, kind icon and name with a note, level label, ways of working as chips, owner with role, budget spent of budget, status and goal count. An item MUST fold open to its next level, each level indented one step. Projects outside a portfolio MUST come last. The page MUST NOT change core's own Portfolios item or page. It MUST have Filter (status, level, way of working, owner, value stream, portfolio) kept in the URL, Export as CSV, and "Portfolio item".

#### Scenario: A portfolio with trains and projects
- GIVEN the portfolio "Digital services" holds the solution train "Workplace solution train" (with two release trains) and the PM² project "Records archive migration"
- WHEN a member opens Portfolio steering
- THEN "Digital services" MUST be a group row, both items MUST show with the labels "Solution train" and "Project", and opening the solution train MUST show its two release trains one step in

#### Scenario: Ways of working as chips
- GIVEN the release train "Citizen ART" has the way SAFe and its teams Scrum and Kanban
- WHEN its row renders
- THEN the chips MUST read SAFe, Scrum and Kanban

#### Scenario: Budget hidden without the right
- GIVEN a user without "View budgets" in "Digital services"
- WHEN they open Portfolio steering
- THEN the budget cells of that portfolio MUST be empty

#### Scenario: Filter on level
- GIVEN the filter Level is Release train
- WHEN the page renders
- THEN only release trains MUST show, under their portfolios, and the address MUST hold the filter

#### Scenario: Core's Portfolios untouched
- GIVEN an instance without an Enterprise token
- WHEN a user opens core's Portfolios item
- THEN OpenProject's own page MUST show as without the plugin

### Requirement: Programmes are listed with their projects

The tab Programmes MUST list every project of level Programme in the user's portfolios with its budget and its projects, each with ID, way of working, current phase or stage, budget and owner, each opening its overview.

#### Scenario: A programme with two projects
- GIVEN the programme "Data centre move Kiel" holds "Server migration Kiel" and "Network migration"
- WHEN the user opens Programmes
- THEN both projects MUST show under it, and "Server migration Kiel" MUST open its overview

### Requirement: A portfolio's overview shows what it steers

The overview of a project of level Portfolio MUST start with tiles (items, need attention, budget spent, next board meeting), its purpose, owner and ways of working, its items as on the steering page and its hierarchy.

#### Scenario: Need attention
- GIVEN two items of "Digital services" have the status at risk
- WHEN its overview renders
- THEN the tile need attention MUST show 2

### Requirement: A train's overview shows its trains or teams

The overview of a solution train MUST show its release trains, its epics and its solution roles. The overview of a release train MUST show its teams with their current sprint and goal, planned points of capacity and velocity, the open features of the train and its teams, its roles and milestones, and MUST say "Long-lived" instead of a finish date.

#### Scenario: Release train with two teams
- GIVEN "Workplace ART" holds "Team Lyon" (sprint 21, day 1 of 10) and "Team Core"
- WHEN a member opens the overview of "Workplace ART"
- THEN both teams MUST show as cards with their sprint, and "Team Lyon" MUST say "Sprint 21, day 1 of 10"

### Requirement: A team's overview shows its sprint

The overview of a team MUST show its release train, the label with its way of working and "No finish date", the active sprint from core's backlogs with goal, items, planned points against the attribute Capacity per sprint and core's burndown, the top of the team backlog with Ready or what is missing, velocity of the last five sprints, members and Delivers for. It MUST NOT show a budget. A team MUST have a Sprints page after Backlogs listing every sprint with goal, done of planned points and carry-over.

#### Scenario: Over capacity
- GIVEN "Team Core" plans 27 points in its sprint and has a capacity of 24
- WHEN its overview renders
- THEN the sprint block MUST show "27 of 24 points" as over capacity

#### Scenario: Not ready
- GIVEN the third item of the backlog has no story points
- WHEN the team backlog renders
- THEN that item MUST say "Not ready: no points"

#### Scenario: A Kanban team
- GIVEN "Team Identity" works in Kanban
- WHEN its overview renders
- THEN it MUST show its board columns with counts and no sprint block

#### Scenario: Sprints page
- GIVEN "Team Lyon" closed sprint 20 with 3 open items moved to sprint 21
- WHEN a member opens Sprints
- THEN sprint 20 MUST show carry-over 3
