## Why

A PRINCE2 or waterfall project steers by management stages, tolerances and earned value; an Agifall project by stages with sprints inside; a programme by its projects and their figures. Gina's boards OpProjectWaterfall, OpProjectStages, OpProjectAgifall, OpProgramme and OpLogs (her ADR 0025) give each its own frame on the overview, and every classic project a Logs page with its risks, issues, decisions and changes.

OpenProject Community has project phases with the default PM² definitions, but changing phase definitions is Enterprise (`customize_life_cycle`), and phases have no tolerances, budget or progress. This change therefore keeps **stages as the plugin's own data**, under its own name, next to core's phases (which it does not touch). That is a choice Ruben should confirm before building (see the epic).

## What Changes

- **Stages** (nl: "Fasen" is taken by core's phases, so "Etappes"): per project of way Waterfall, PRINCE2 or Agifall, an ordered list of stages with name, what it delivers, start and end, budget, progress and tolerances for time and cost (and for PRINCE2 also scope, quality, risk and benefits as text with a state). A Stages page opened from the overview, editable by whoever may edit the project: only the running stage closes, only the last closed stage opens again, a closed stage is never removed.
- **Waterfall and PRINCE2 frame** on the overview: the stages with the current one and the next stage boundary, tiles (stage, budget, SPI, CPI, open logs), earned value (BAC, PV, EV, AC, SV, CV, EAC) worked out from the stages and core's costs, the tolerances of the current stage with a warning when one is forecast out, and the project board by role.
- **Agifall frame**: the stages on top, then the current stage's sprints (the project's backlogs sprints whose start falls in the stage), stage time and cost tiles, velocity, and a stage burndown with the forecast date against the stage end and its time tolerance.
- **Programme frame**: its projects with ID, way of working, current phase or stage, SPI, CPI, budget and finish, each opening its overview.
- **Logs** (nl: "Logboeken", PRINCE2: "Registers"): a project page with tabs Risks, Issues, Decisions and Changes, lists of work packages of the setup's types Risk, Issue, Decision and Change request, with owner, rating, state and review date, and a 3 by 3 heat map of open risks.

## Impact

- Tables `thematiq_portfolio_stages`; setup keys for the types Risk, Issue, Decision, Change request and the work package fields Likelihood, Impact (lists 1 to 3) and ROAM (list Resolved, Owned, Accepted, Mitigated).
- `Portfolio::EarnedValue` (pure), frames registered in the overview frame registry.
