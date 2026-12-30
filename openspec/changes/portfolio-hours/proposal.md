## Why

In OpenProject, time and costs share one module with cost reports; logging a week means opening a dialog per entry, and nobody approves a week. Gina's board OpTimeCosts (her ADR 0031) makes Hours a working week: a column per day with the entries logged, Log time on each day, the week total against the person's hours, Submit week to the project lead, a Team tab, and an Approvals tab where the lead approves or returns weeks. OpenProject Community has the time entries; it has no timesheet approval at all, so the submission and approval are the plugin's own data.

## What Changes

- **Hours** in the project menu (nl: "Uren"), replacing the menu entry of core's time and costs page for this project while the area is on (core's cost reports stay reachable from the Hours page and by their address).
- **My time**: the work week Monday to Friday (weekend days appear when they hold entries), the person's entries in this project per day (type, #id, subject, hours), Log time per day (core's own time entry dialog, prefilled with the day and project), day totals, week total "2.5 h of 36 h", previous and next week, Today.
- **Team**: per member of the project, hours per day of the week and the total, against their weekly hours.
- **Submit week** (nl: "Week indienen"): the person submits their week in this project to its approvers; the state line says "Not submitted · due Friday 17:00, then Anke Petersen approves".
- **Approvals** (nl: "Goedkeuringen"): for whoever holds the new permission "Approve timesheets", the submitted weeks of the project, each with Approve or Return with a note; the person sees the outcome on their week.
- An entry changed after its week was approved marks that week "Changed after approval" (nl: "Gewijzigd na goedkeuring"); the plugin does not block core's edits.

## Not taken from Gina's design

- Locking approved entries (core's read-only rules and time entry restrictions are Enterprise: `readonly_work_packages`, `time_entry_time_restrictions`): the plugin flags, it does not lock.
- The project Budgets page and the global Finances page: in `portfolio-finances`.

## Impact

- Table `thematiq_portfolio_week_submissions`; permission `approve_timesheets` in the area's project module; per-person weekly hours as a user custom field "Hours per week" (setup key `hours_per_week`, default from the plugin setting `portfolio_hours_per_week`, 40).
- `Thematiq::Portfolio::HoursController`; mails through the plugin's mailer.
