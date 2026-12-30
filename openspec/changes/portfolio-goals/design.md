## Context

Part of the portfolio area (rules in `portfolio-ways-of-working` design.md). Goals live in projects of level Portfolio (a goal elsewhere still counts, grouped under its project).

## Data

- Types Goal and Key result, created by the setup with core's default workflow of the type Task copied, enabled in projects of level Portfolio when the setup runs and in new portfolios through the preset.
- Fields (work package custom fields, float): Start value, Target value, Current value; text: Unit ("users", "%"). Enabled for Key result only.
- `thematiq_portfolio_check_ins`: `id`, `work_package_id` (the goal, FK cascade), `author_id`, `checked_on` date, `status` (`on_track`, `at_risk`, `off_track`), `note` text, timestamps. Also written as a journal comment on the goal ("Check-in: at risk. <note>") so it shows in core's activity.

## Progress (`Portfolio::GoalProgress`, pure)

- Key result: target equal to start counts as 100 % when current reaches target, else 0 %. A key result without values shows "not started" and counts 0. A closed key result counts 100 %.
- Goal: average of its key results, rounded to whole percent; no key results: "No key results yet".
- "met" shows when current ≥ target (or ≤ for a falling measure, when target < start).

## Pages

- `/goals`, global menu item "Goals". Cards two per row: ring with percent, #id, status chip, title, "<portfolio> · owner <name> · <start year> to <due year>", key results ("#58 2,000 civil servants on the open workplace" with "1,240 of 2,000" and a bar), Moved by chips (distinct projects of the goal's descendants and of work packages related to it; each links to its project), latest check-in (date and note). Grouped by portfolio when the person has more than one.
- "Check in" opens a dialog: goal (select of goals the person may edit), status, note, date (today). "New goal" opens core's new work package form with type Goal in the chosen portfolio.
- Work package view of a Goal: a guarded panel above core's tabs: key results as cards with bars, and a tree of the work under them (key results, then their children such as epics and features, one step in, folding), with the dependencies (relations) of that work in and outside the portfolio.
- Portfolio steering tab "Strategic goals": the goals of the portfolio (or all, with a switch) with owner, key results with progress, what moves them and status. The portfolio overview's goals tile: count and average progress. The Goals column on Portfolio steering: goals linked to the item (the item is in Moved by).
