## ADDED Requirements

### Requirement: A release train keeps its program increments

A release train MUST keep program increments with a name, a start, a number of iterations, an iteration length and an optional IP iteration, without overlap, editable by users with "Manage increments". A team's sprint MUST belong to the iteration its start date falls in.

#### Scenario: Plan the next PI
- GIVEN "Workplace ART" has PI 26.4 from 12 October with five iterations of two weeks and IP
- WHEN the release train engineer presses "Plan PI 27.1"
- THEN the form MUST propose a start on the Monday after IP of PI 26.4

#### Scenario: Overlap refused
- GIVEN PI 26.4 runs to 3 January
- WHEN someone saves PI 27.1 starting 28 December
- THEN the save MUST be refused

### Requirement: PI planning shows teams against iterations

The PI planner of a release train MUST show a row per team and a column per iteration and IP, each cell with its planned points against capacity, red over capacity, and the features and milestones planned there, with the PI objectives per team (planned and actual business value, committed) and the dependencies between teams with their state.

#### Scenario: Over capacity
- GIVEN Team Core plans 27 points in I1 against a capacity of 24
- WHEN a member opens the PI planner
- THEN the cell I1 of Team Core MUST show "27 of 24 points" in red

#### Scenario: A late dependency
- GIVEN F-502 of Team Core in I2 precedes F-63 of Team Lyon in I1
- WHEN the dependencies render
- THEN the dependency MUST show Late

#### Scenario: Objectives
- GIVEN Team Lyon has the committed objective "Single sign-on live" with planned business value 10
- WHEN the PI planner renders
- THEN the objective MUST show under Lyon with planned 10 and committed

### Requirement: The PI's risks are ROAMed and the train votes

The PI planner MUST have a ROAM tab with the PI's risks in Resolved, Owned, Accepted and Mitigated, moving a risk changing its field, and a Confidence tab where each member of the train votes 1 to 5 per team and for the train once per PI, the result shown after the vote is closed.

#### Scenario: Move a risk
- GIVEN the risk "Keycloak realm per district" is Owned
- WHEN a member drags it to Mitigated
- THEN its ROAM field MUST be Mitigated

#### Scenario: One vote each
- GIVEN Jonas voted 4 for the train
- WHEN he votes 3
- THEN his vote MUST be 3 and the count MUST not change

### Requirement: A portfolio plans across its trains

A portfolio MUST have a PI planner across its release trains for the PI of the same name, each train folding to its teams and opening its own planner, and Portfolio steering MUST have a Release trains tab with each train's current PI and business value. A portfolio's Roadmaps MUST offer a tab By PI with its epics as bars over the PIs they span, done, committed or forecast.

#### Scenario: Two trains
- GIVEN "Digital services" holds "Workplace ART" and "Citizen ART", both with PI 26.4
- WHEN its PI planner opens
- THEN both trains MUST show as rows that fold open to their teams

#### Scenario: No trains
- GIVEN a portfolio without release trains
- WHEN its PI planner opens
- THEN it MUST say "This portfolio has no release trains."
