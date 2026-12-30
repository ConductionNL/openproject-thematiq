## Context

Part of the portfolio area (rules in `portfolio-ways-of-working` design.md). Stages are not core phases: core's `Project::Phase` stays as core manages it (PM² projects use it, see the phases frame). The plugin never writes phase definitions.

## Table `thematiq_portfolio_stages`

`id`, `project_id` (FK, cascade), `position` integer, `name` string, `delivers` text, `starts_on`, `ends_on` date, `budget` decimal (nullable), `progress` integer 0 to 100 (entered; for Agifall worked out, see below), `state` (`planned`, `running`, `closed`), `time_tolerance_days` integer, `cost_tolerance_percent` integer, `tolerances` JSON (PRINCE2 scope, quality, risk, benefits: `{text, state}` with state `within`, `watch`, `out`), `closed_at`, `closed_by_id`, timestamps.

- One running stage at most. "Close stage" on the running stage sets it closed and the next planned one running. "Open again" only on the last closed stage, and only when no later stage has started; it sets the running stage back to planned. A closed stage cannot be deleted; a planned one can.
- Stages page: `/projects/<id>/stages`, menu-less (opened from the overview's "Edit stages"), permission core's `edit_project`; others get core's 403. Form per stage; the budget field shows only with `view_budgets`.

## Earned value (`Portfolio::EarnedValue`, pure)

- BAC = sum of stage budgets. PV = for each stage, budget × share of its duration gone by today (0 before start, 1 after end). EV = sum of budget × progress. AC = actual costs of the project from core's costs module (labour from time entries × rates plus cost entries), up to today. SV = EV − PV, CV = EV − AC, SPI = EV / PV, CPI = EV / AC (shown as "n/a" when the divisor is 0), EAC = BAC / CPI.
- Shown only to users with `view_budgets`; others see stages and tolerances without money.
- SPI or CPI below 0.95 shows in the attention colour, below 0.85 in the danger colour.

## Frames

- **stages** (waterfall, prince2): a stage strip (done, current, coming) with "Next stage boundary: <date>", tiles (current stage, budget and forecast at completion, SPI, CPI, open logs count), the earned value table, the current stage's tolerances (time: forecast end = stage start + (elapsed / progress); out when past `ends_on + time_tolerance_days`; cost: stage AC against budget × (1 + cost tolerance); PRINCE2 text tolerances with their state). A tolerance forecast out shows "Forecast out" and the line "An exception report goes to the project board." (nl: "Er gaat een afwijkingsrapport naar de stuurgroep."). The project board card lists members by the role names Executive, Senior user, Senior supplier, Project manager, Project assurance.
- **agifall**: the stage strip; the current stage's sprints (backlogs sprints of the project with a start date inside the stage); tiles stage time (days left of the stage), stage cost (AC of the stage period against its budget), current sprint, velocity (average of the last three closed sprints); a burndown of the stage: points left of the work packages in the stage's sprints per day, the ideal line to `ends_on`, and the forecast date = today + points left / velocity per day (calendar days; velocity per day is the average of the last three closed sprints divided by their length in days), drawn against the stage end and the time tolerance. For Agifall `progress` is done points of all points in the stage.
- **programme** (level Programme): its child projects: ID, name, way of working, current phase (core) or stage (plugin), SPI, CPI (with `view_budgets`), budget, finish (last stage end or last phase end). No sprints.

## Logs

- Project menu item "Logs" (PRINCE2 projects: "Registers"), last in the group Collaborate, for projects whose way of working is Waterfall, PRINCE2, PM², PM²-Agile, Agifall or whose level is Programme or Portfolio; never for trains and teams.
- Tabs Risks, Issues, Decisions, Changes: work packages of the matching type in the project and its subprojects. Risks: #id, subject, owner (assignee), likelihood and impact in words (Low, Medium, High), rating (likelihood × impact, 1 to 9), ROAM, response (first line of the description), review date (due date). Issues: owner, priority, status, due. Decisions and Changes: owner, status, decide by; one that waits links to Decisions when `portfolio-intake-and-decisions` is built.
- Heat map: 3 by 3 of likelihood against impact, each cell with the #ids of open risks, coloured from the token set's status colours by rating.
- "New risk" (and the others) opens core's new work package form with the type set.
