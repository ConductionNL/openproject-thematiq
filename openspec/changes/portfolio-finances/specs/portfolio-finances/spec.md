## ADDED Requirements

### Requirement: A project has its own Budgets page

A project with budgets on MUST have Budgets in its menu showing its core budgets against spent and forecast, a bar, the periods This month, Last month and Whole project, and per work package the estimate, logged hours and costs, foldable to the entries. Amounts MUST show only to users who may view budgets.

#### Scenario: Last month
- GIVEN "Northwind rollout Lyon" has a budget of 140k and 6k was logged last month
- WHEN a user who may view budgets picks Last month
- THEN spent MUST read 6k and the table MUST list last month's work packages

#### Scenario: No right
- GIVEN a member without "View budgets"
- WHEN they open the project menu
- THEN Budgets MUST NOT show

### Requirement: Finances lists every project's money

A global page Finances MUST list, for the projects whose budgets the person may see, grouped by portfolio, each project's funding, budget, spent, forecast at completion, what is left and its state, with totals per portfolio, filters and CSV export. A project name MUST open its Budgets page.

#### Scenario: Over budget
- GIVEN "Project lead training Kassel" has a budget of 10k and a forecast of 11.2k
- WHEN Finances renders
- THEN its state MUST be over

#### Scenario: A team
- GIVEN "Team Lyon" has no budget of its own
- WHEN Finances renders
- THEN its funding MUST read "Cost only"

### Requirement: A portfolio splits its lean budget into guardrails

A portfolio MUST be able to keep a lean budget per year split into guardrails per train, showing each train's spend from itself and its teams against its guardrail, the state, and a list of reallocations. Only users with "Manage lean budget" MUST reallocate, and the guardrails MUST NOT add up to more than the lean budget.

#### Scenario: A train over its guardrail
- GIVEN "Citizen ART" has a guardrail of 159k and spent 170k
- WHEN the lean budget renders
- THEN its row MUST show over in the danger colour

#### Scenario: Too much
- GIVEN a lean budget of 829k
- WHEN the portfolio owner sets guardrails adding up to 850k
- THEN the save MUST be refused
