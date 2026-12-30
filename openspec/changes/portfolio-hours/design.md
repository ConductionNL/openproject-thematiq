## Context

Part of the portfolio area (rules in `portfolio-ways-of-working` design.md). Reads and writes core `TimeEntry` records only through core's services and dialog; core's permissions decide who may log, see and edit time (`log_own_time`, `view_time_entries`, `view_own_time_entries`, `edit_time_entries`).

## The page

- Menu item "Hours" in the project menu when the `costs` module is on. While the area is on, core's time and costs menu item in that project points here; a link "Cost reports" (nl: "Kostenrapporten") on the page opens core's report.
- Head: "Hours", the line "Log your own time and compare the team's logged hours with the plan. The budget has its own page, Budgets." (the last sentence only when `portfolio-finances` is built), Export (CSV of the week shown), Log time.
- Tabs: My time, Team (users with `view_time_entries`), Approvals (users with `approve_timesheets`). The tab is in the URL; the week too (`week=2026-W42`).
- **My time**: five day columns (Saturday and Sunday shown only when they hold entries or are working days in core's working day settings). Each entry: type name in its colour, `#412`, subject, hours; activity and comment on hover. "Log time" per day opens core's time entry modal (`/time_entries/dialog`) with `spent_on` and `project_id` set; the page refreshes its week through Turbo after save. Day totals and "Week total: <logged> h of <hours per week> h". Today's column is tinted.
- **Team**: rows per member (principal with membership), columns per day, total, and "of <hours per week>"; a member under 80 % or over 100 % of their week on Friday is marked. Only time entries the viewer may see count.

## Submission and approval

Table `thematiq_portfolio_week_submissions`: `id`, `project_id` (FK, cascade), `user_id` (FK, cascade), `week_start` date (a Monday), `state` (`submitted`, `approved`, `returned`, `changed`), `hours` decimal (total at submission), `decided_by_id` (user, nullable), `decided_at`, `note` text, timestamps; unique on project, user, week_start.

- **Submit week**: only by the person for their own week, when it has at least one entry; state `submitted`. The line beside the total: "Not submitted · due <deadline>, then <approvers> approves" before, "Submitted on <date> · waiting for <approvers>" after. The deadline is the plugin setting `portfolio_week_deadline` (default Friday 17:00, instance time zone); it is a reminder text only.
- **Approvers**: members of the project with `approve_timesheets`; the line names up to two, then "and 3 more". A person never approves their own week.
- **Approvals tab**: submitted weeks of the project, oldest first: person, week, hours (with the per-day split), note field, Approve and Return. Return needs a note. Approve sets `approved`, Return sets `returned`; both record who and when. The person's week then shows "Approved by Anke Petersen on 19 Oct" or "Returned: <note>" with Submit week again.
- **Mails**: on submit to the approvers, on approve or return to the person, through `Thematiq::Portfolio::Mailer` in the person's language, respecting core's mail settings (no mail when the user turned off mail notifications).
- **Changed after approval**: a subscriber to core's time entry events (`OpenProject::Notifications` `TIME_ENTRY_CREATED` / update and destroy callbacks through `ActiveSupport::Notifications` on `TimeEntry` commits) sets an approved week to `changed` when an entry of that person, project and week is created, changed or deleted; the week shows "Changed after approval" and can be submitted again. Core's edit is never blocked.

## Risks

- Core's time entry dialog is a Primer dialog that may change its parameters; the prefill is guarded (falls back to a plain link to core's new time entry form).
