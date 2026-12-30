## Why

Budgets in OpenProject sit inside time and costs per project; nobody sees all budgets at once, and an agile portfolio funds trains from a lean budget with a guardrail per train instead of fixed project budgets. Gina's boards OpBudgets, OpFinances and OpPortfolioBudgets (her ADRs 0014, 0031) give a project its own Budgets page, a global Finances page with every project's budget, spent and forecast, and a portfolio a lean budget split into guardrails. Core's budgets and cost module (Community) hold budgets, cost types, rates, time and cost entries; the guardrails are the plugin's own table. The lean budget part is **drafted: Ruben decides before it is built**; the project Budgets page and Finances are ready.

## What Changes

- **Budgets** (nl: "Budgetten") in the project menu: the project's core budgets against spent (labour from time entries at core's rates, plus cost entries) per work package, with periods This month, Last month, Whole project, and a link to Hours.
- **Finances** (nl: "Financiën") in the global menu: one row per project the person may see budgets of: budget, spent, forecast at completion, left, state (within, watch, over) and funding (Fixed budget, Share of lean, Cost only for a team), grouped by portfolio; CSV export.
- **Lean budget** on a portfolio (draft): a yearly amount split into guardrails per train (solution or release train), each train's spend from itself and its teams, with reallocation by the portfolio owner.

## Not taken from Gina's design

- Billing, contracts, invoices and commitments, and a link to a finance system: not in this change (see the epic).
- Finance dashboards with what-if widgets and saved dashboards: later.
- Earned value per project is in `portfolio-stages-and-logs`.

## Impact

- `Thematiq::Portfolio::BudgetsController`, `FinancesController`, `Portfolio::Money` (pure: spent, forecast, state); table `thematiq_portfolio_guardrails`; permission `manage_lean_budget`.
