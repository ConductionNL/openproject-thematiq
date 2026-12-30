## Why

New work reaches a portfolio as a request for a project or an epic; it is scored, decided by the portfolio owner or board, and then made. Gates, change requests and epics above a guardrail wait for someone's decision too. OpenProject spreads this over work package lists and e-mail. Gina's boards OpIntake and OpDecisions (her ADR 0033) make Requests a board scored with WSJF and Decisions one inbox for everything that waits for a decision. Everything is a work package of a type, so it stays OpenProject's data; the chain of approvers is the plugin's small table. WSJF is worked out by the plugin, because OpenProject's calculated fields are Enterprise (`calculated_values`). **Drafted: Ruben decides before it is built.**

## What Changes

- **Requests** (nl: "Aanvragen"), opened from Portfolio steering and Decisions: a board on a portfolio with the columns New, Scoring, Ready for decision, Approved and Rejected (statuses the setup creates for the type Request), each card with #id, kind (project or epic), name, portfolio and WSJF or "not scored". A selected card shows its brief (lines in its description), the four scores as dots, the WSJF sum and the next step, and "Open in Decisions".
- **WSJF**: (business value + time criticality + risk reduction) / job size, from four work package fields (1 to 10), shown with one decimal; "not scored" until all four are filled.
- **Decisions** (nl: "Besluiten") in the global menu: tabs Waiting for you, Waiting for others and Decision log, a row per decision (#id, kind, title, project, who decides, decide by, state), filters on kind, project and state; a selected row shows its summary, documents (core attachments), recommendation and the chain of approvers; Approve, Ask for changes and Reject write the outcome as a comment and move the chain on.
- What waits for a decision: work packages of the types Request (when Ready for decision), Decision and Change request.
- **Portfolio kanban** tab on Portfolio steering: the portfolio's epics and project requests in Funnel, Reviewing, Analyzing, Portfolio backlog, Implementing and Done (a mapping of statuses), with WIP limits per column kept on the portfolio.
- An approved request becomes what it asked for: a project (the New project dialog opens prefilled) or an epic in the portfolio (created, linked as a relation).

## Impact

- Table `thematiq_portfolio_approvals`; setup keys for the type Request, the statuses New, Scoring, Ready for decision, Approved, Rejected and their workflow for that type, the fields Business value, Time criticality, Risk reduction, Job size; no new permission: approvers are named per decision.
- `Portfolio::Wsjf` (pure), `Thematiq::Portfolio::RequestsController`, `DecisionsController`.
