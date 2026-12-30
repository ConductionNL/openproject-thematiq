## Context

Part of the portfolio area (rules in `portfolio-ways-of-working` design.md). Types Decision and Change request come from `portfolio-stages-and-logs`'s setup keys (created here when that change is not built).

## Requests

- Route `/projects/<portfolio>/requests`, reached from Portfolio steering's head ("Requests", with the count of open ones) and from Decisions. Breadcrumb-free (shell-navigation), title "Requests" with the line "New work starts as a request: a project for a classic portfolio or an epic for a train. The portfolio manager scores it with WSJF, and when it is ready it goes to Decisions for the portfolio owner or board."
- Columns are the five statuses of the type Request, keyed by the setup; dragging a card changes its status through core's API (core's workflow decides; refused moves go back with core's message).
- Card: #id, kind chip (the field Becomes: Project or Epic, a list field the setup creates), subject, project, WSJF or "not scored".
- Panel: brief lines read from the description: lines of the form `Problem: ...`, `Users: ...`, `Budget asked: ...`, `Wanted from: ...`, `Sponsor: ...` shown as a definition list (other text below as written); the four scores as 10 dots each (editable in place for users who may edit the work package); the sum "(8 + 5 + 4) / 5 = 3.4"; the next step (the line `Next: ...` of the description, or "Score it" / "Send it to Decisions"); "Open in Decisions".
- "New request" opens core's new work package form with type Request in the portfolio and a description template with the brief lines.

## WSJF (`Portfolio::Wsjf`, pure)

(BV + TC + RR) / JS, one decimal, nil when any is missing or JS is 0. Shown on cards, in the panel, in the portfolio backlog (`portfolio-pi-planning`) and as a sortable column on our pages; it is not stored in core.

## Decisions

- `thematiq_portfolio_approvals`: `id`, `work_package_id` (FK cascade), `position` integer, `principal_id` (user), `state` (`waiting`, `approved`, `changes_asked`, `rejected`, `skipped`), `decided_at`, `note`, timestamps; unique on work package and position.
- A decision's chain is set on the work package's Decisions panel (a guarded panel above core's tabs for the three types, falling back to a link): add approvers in order. The first `waiting` approver is the current one. The kind is the type (Request, Decision, Change request) or, for a core project phase gate, "Gate" (later).
- `/decisions`: Waiting for you (the current approver is you), Waiting for others (you are later in the chain, the author, or a member of the project with `view_work_packages` and the decision is open), Decision log (decided ones, newest first). Row: #id, kind, subject, project, who decides (current approver), decide by (due date), state. Filters kind, project, state; search.
- The selected row: summary (description's first paragraph), facts (lines `Scope: ...`, `Time: ...`, `Cost: ...`, `Baseline: ...`, `Recommendation: ...` read like the brief), documents (attachments with links), the chain with each approver's state and date.
- Approve: the approver's row `approved`; when it was the last, the work package moves to the status Approved (Request) or the type's first closed status (others) through core's update service, as the approver. Ask for changes: needs a note; row `changes_asked`, the work package goes back to Scoring (Request) or stays, and the author is notified. Reject: needs a note; `rejected`, the rest `skipped`, status Rejected (Request) or the type's rejected-named closed status. Each writes a comment on the work package: "Approved by Anke Petersen." / "Changes asked by Anke Petersen: <note>" / "Rejected by Anke Petersen: <note>".
- Mail to the next approver and to the author on each step, through the plugin's mailer.

## Portfolio kanban

- Tab "Portfolio kanban" on Portfolio steering for one portfolio (picker). Columns Funnel, Reviewing, Analyzing, Portfolio backlog, Implementing, Done; each maps to statuses by plugin setting `portfolio_kanban_columns` (default: New → Funnel, Scoring → Reviewing, Ready for decision → Analyzing, Approved and the epic's open statuses before "In progress" → Portfolio backlog, In progress → Implementing, closed → Done). Cards: the portfolio's epics (with WSJF) and its project requests; a swimlane per item of the portfolio (train or programme) and one for "No train".
- WIP limit per column, kept in the plugin setting `portfolio_wip_limits` per portfolio project id, set by its project admins; a column at its limit amber, over red. Read only (moving is done on Requests or in core).

## An approved request becomes work

- Kind Project: "Create the project" on the approved request opens the New project dialog with name, portfolio and owner prefilled; after create, the request gets a comment with a link to the new project.
- Kind Epic: "Create the epic" creates a work package of type Epic in the portfolio with the subject and description, related to the request.
