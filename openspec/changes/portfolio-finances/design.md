## Context

Part of the portfolio area (rules in `portfolio-ways-of-working` design.md). Reads core's `Budget` (modules/budgets), `CostEntry`, `TimeEntry` with `costs` and rates (modules/costs). Money shows only with core's `view_budgets` (and cost amounts only where core's `view_cost_rates`/`view_hourly_rates` allow); without the right a figure is not shown, not greyed.

## Money (`Portfolio::Money`, pure over loaded records)

- Budget of a project: sum of its core budgets' totals (labour budget plus material budget).
- Spent: labour costs of time entries plus cost entries, in the period.
- Forecast at completion: spent + remaining estimated work (sum of remaining hours of open work packages × the average hourly rate of the project's entries this year); without estimates, forecast = spent and the cell says "no estimates".
- Left: budget − forecast. State: within (forecast ≤ budget), watch (forecast ≤ budget × 1.1), over.
- Funding: a project under a train or a team with no budget of its own shows "Share of lean" (train) or "Cost only" (team); a project with budgets "Fixed budget".

## Budgets page

- Project menu item "Budgets" when the `budgets` module is on; core's budgets index stays reachable ("All budgets"). Head: three tiles budget, spent, forecast; a bar spent against budget; period pills This month, Last month, Whole project (URL `period=`).
- Table per work package with logged time or costs in the period: #id, subject, estimate, logged hours, labour cost, other costs, total; date, person, activity and comment fold open per row. CSV export.
- The line "Your own time is under Hours; all projects together are under Finances." with both links.

## Finances

- `/finances`, global menu item "Finances", for users with `view_budgets` in at least one project. Grouped by portfolio as on Portfolio steering; rows: project, funding, budget, spent, forecast, left, state; a project name opens its Budgets page. Totals per portfolio. Filter: portfolio, state, funding. CSV export.

## Lean budget (draft)

- `thematiq_portfolio_guardrails`: `id`, `portfolio_project_id`, `year`, `train_project_id` (nullable for the unallocated rest), `amount` decimal, timestamps; the portfolio's lean amount per year is the sum.
- Portfolio menu item "Budgets" on a portfolio opens "Lean budget": year pills, tiles (lean budget for the year, spent so far, forecast to year end), a bar split per train, and a table per train: guardrail, spent (the train's and its teams' spent in the year), use, state; a team row shows "Cost only". Over the guardrail shows in the danger colour.
- "Reallocate" (nl: "Herverdelen") for `manage_lean_budget`: a form with the guardrail per train; the sum may not exceed the lean amount; each change is a journal-like line in a list under the table (who, when, from, to, amount).
