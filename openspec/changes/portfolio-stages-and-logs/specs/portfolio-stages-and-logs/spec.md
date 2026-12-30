## ADDED Requirements

### Requirement: Classic projects keep their stages

A project of way Waterfall, PRINCE2 or Agifall MUST have a Stages page, opened from its overview, where whoever may edit the project keeps its stages: name, what it delivers, dates, budget, progress and tolerances. Only the running stage MUST close, only the last closed stage MUST open again, and a closed stage MUST NOT be removed. Others MUST be refused. Core's project phases MUST NOT be changed.

#### Scenario: Close the running stage
- GIVEN "Server migration Kiel" runs stage 3 Build and stage 4 Test is planned
- WHEN its project manager presses Close stage
- THEN Build MUST be closed and Test running

#### Scenario: A closed stage stays
- GIVEN stage 2 Design is closed
- WHEN the project manager tries to delete it
- THEN the page MUST refuse and keep the stage

#### Scenario: A plain member
- GIVEN a member without the right to edit the project
- WHEN they open the Stages page
- THEN it MUST be refused

### Requirement: A waterfall overview shows stages, tolerances and earned value

The overview of a Waterfall or PRINCE2 project MUST start with its stages and the next stage boundary, tiles for the current stage, budget, SPI, CPI and open logs, earned value worked out from the stages and core's costs, the current stage's tolerances with "Forecast out" and the exception line when one is forecast to be exceeded, and the project board by role. Money MUST show only to users who may view budgets.

#### Scenario: Earned value
- GIVEN stages with a total budget of 400k, a planned value of 200k today, progress worth 188k and actual costs of 182k
- WHEN a user who may view budgets opens the overview
- THEN SPI MUST read 0.94 and CPI 1.03

#### Scenario: Time out of tolerance
- GIVEN the forecast end of the running stage falls after its end plus its time tolerance
- WHEN the overview renders
- THEN the time tolerance MUST show "Forecast out" and the line about the exception report

#### Scenario: No budget right
- GIVEN a member without "View budgets"
- WHEN they open the overview
- THEN stages and tolerances MUST show and no amounts, SPI or CPI

### Requirement: An Agifall overview joins stages and sprints

The overview of an Agifall project MUST show its stages, the sprints of the current stage, tiles for stage time, stage cost, the current sprint and velocity, and a stage burndown whose forecast date is worked out from the points left and the velocity and drawn against the stage end and its time tolerance.

#### Scenario: Forecast within tolerance
- GIVEN the current stage ends 30 October with a tolerance of 7 days, 20 points are left and the velocity is 2 points a day on 24 October
- WHEN the overview renders
- THEN the forecast MUST read 3 November, after the stage end and within the tolerance

### Requirement: A programme lists its projects with their figures

The overview of a project of level Programme MUST list its projects with ID, way of working, current phase or stage, SPI and CPI for those who may view budgets, budget and finish, each opening its overview, and MUST NOT show sprints.

#### Scenario: Data centre move
- GIVEN the programme "Data centre move Kiel" holds "Server migration Kiel" and "Network migration"
- WHEN its overview renders
- THEN both MUST show with their stage, and "Server migration Kiel" MUST open its overview

### Requirement: Classic projects have Logs

Classic, PM² and hybrid projects, programmes and portfolios MUST have Logs (Registers for PRINCE2) in their menu with the tabs Risks, Issues, Decisions and Changes, listing work packages of those types in the project and its subprojects. Risks MUST show likelihood and impact in words, rating, ROAM, response and review date, and a heat map of open risks. Trains and teams MUST NOT have Logs.

#### Scenario: A risk in the heat map
- GIVEN the open risk #12 with likelihood High and impact Medium
- WHEN a member opens Logs
- THEN #12 MUST show rating 6 and sit in the cell High by Medium of the heat map

#### Scenario: A team has no Logs
- GIVEN "Team Lyon" of level Team
- WHEN its menu renders
- THEN it MUST NOT show Logs
