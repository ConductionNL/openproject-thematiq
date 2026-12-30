## Why

Managers steer portfolios by a few strategic goals with key results, and want to see how far each is, what work moves it and what its owner said last. OpenProject has no goals. Gina's boards OpGoals, OpPortfolioGoal, OpPortfolioGoalFull and the Strategic goals tab of OpPortfolios (her ADRs 0006, 0029) make goals work packages with key results as children, progress from the key results' measures, and dated check-ins by the owner. Everything except the check-ins is core data; the check-ins are a small plugin table. **Drafted: Ruben decides before it is built.**

## What Changes

- **Goal** and **Key result** work package types (setup), key results as children of a goal, with the fields Start value, Target value, Current value and Unit.
- **Progress**: a key result's progress is (current − start) / (target − start), capped 0 to 100 %; a goal's progress is the average of its key results. A goal has no progress of its own to fill in.
- **Goals** (nl: "Doelen") in the global menu: a card per goal of the person's portfolios: progress ring, status (from the latest check-in: on track, at risk, off track; else Planned), horizon (start to due year), owner, its key results with bars, "Moved by" (the projects whose work packages are children or related of the goal's key results), and the latest check-in. Filter on portfolio and status; "New goal" and "Check in".
- **Check-ins**: the owner (assignee) of a goal, or anyone who may edit it, adds a dated check-in with a status and a note.
- **A goal opens like a work package**: core's split view and full view, plus a "Goal" panel above core's tabs with the key results as cards and the tree of work under them.
- **Strategic goals** tab on Portfolio steering and a goals tile on the portfolio overview.

## Impact

- Table `thematiq_portfolio_check_ins`; setup keys `goal`, `key_result`, fields `kr_start`, `kr_target`, `kr_current`, `kr_unit`.
- `Portfolio::GoalProgress` (pure), `Thematiq::Portfolio::GoalsController`, a guarded panel in core's work package full view (falls back to a link "Goal view").
