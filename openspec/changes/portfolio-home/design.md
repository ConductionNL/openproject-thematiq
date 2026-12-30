## Context

Builds on the shell's merged Home (`lib/open_project/thematiq/shell/home.rb`: greeting, the administrator's welcome text, the person's My page grid, then the Home blocks that have no widget). Part of the portfolio area (rules in `portfolio-ways-of-working` design.md), but the blocks and Simplified mode work without the area's setup: they read core data only.

## Per-person settings

Table `thematiq_portfolio_person_settings`: `user_id` unique (FK, cascade), `simplified` boolean default false, `removed_blocks` text (JSON list of block keys), `task_list_url` string (CalDAV collection), `onboarding` text (JSON: `{"dismissed": bool, "done": [keys]}`), timestamps. Not a key in core's user preferences (core refuses unknown keys there, see launchpad-shell-integration design).

## Home blocks (`Portfolio::HomeBlocks`)

Rendered after the grid, three per row at 1440 px, one per row on a phone. Each has a title, a link at the right and a "Remove" in its menu; removed blocks are listed under "Add a block" (nl: "Blok toevoegen") at the foot of Home.

- **due_this_week**: open work packages assigned to the person with a due date from today to Sunday (overdue ones first, marked), at most 6: weekday and day, type, #id, subject, "priority · project". Risks, issues, decisions and changes (the area's log types, when set up) are left out. Link "Calendar" to core's calendar when on.
- **my_projects**: the projects the person is a member of, at most 5, those they own (Owner attribute) or administer first: kind icon and label (project-kinds), "you are <role>", and one line of where it stands: for a project with phases "<open> open · <phase> phase · <n>% done" with the next milestone or gate; for a team "Sprint <n>, day <x> of <y> · <n>% done" with the next sprint event (the next core meeting whose title contains "review", "planning" or "retro"); else open count and progress. A progress bar under it. Link "All" to Projects.
- **my_time**: hours logged this week across projects against hours per week (`portfolio-hours` key, else 40), a bar per working day, the last three entries, "Log time" (core's dialog). Link to Hours of the project with most entries.

## Simplified mode

- A control next to the Home title: "Simplified mode" (a switch). On: `simplified = true`; Home renders only: greeting with "<n> things for you this week", **My work** (open work packages assigned to the person, due date order, with a checkbox; ticking sets the first closed status the person's workflow allows from the current status, through `WorkPackages::UpdateService`; when no closed status is allowed the row has no checkbox and says "Ask a project admin to close it."), **My hours** (work package select of My work, day select Today / Yesterday / a date, hours, "Log hours" through `TimeEntries::CreateService`), **My projects** (name, kind, role). The head shows "Simplified mode" with the link "Show everything"; the line at the foot: "Simplified mode shows only your work, your hours and your projects. It is meant for suppliers, external board members and anyone who comes in now and then; switch it on with Simplified mode next to the title of Home, and off with Show everything."
- In Simplified mode the app menu (shell) shows only Home, Projects, Hours (when the person may log time somewhere) and Notifications, and the project menu is unchanged (permissions already decide).
- Admin setting `portfolio_simplified_default` (checkbox "Start new people in Simplified mode"): users created after it is on start with `simplified = true`.

## Quick tasks from Nextcloud Tasks

- Shown when the shell knows a Nextcloud address (`Shell.nextcloud_url`) and the instance has a Nextcloud file storage (core `Storages::NextcloudStorage`) whose host matches.
- Connection: the person's OAuth token of that storage (`OAuthClientToken`, the one integration_openproject set up for files). Without a token the block says "Connect your Nextcloud account to see your tasks." with core's storage login link. The plugin never stores a password or a token of its own.
- Task list: the person picks one of their Nextcloud task lists (CalDAV collections that support VTODO, from a PROPFIND on `remote.php/dav/calendars/<user>/`); the choice is `task_list_url`. Default: the first such list. The block head shows the list's name with a pencil to change it.
- Read: open VTODOs of the list (REPORT with a `VTODO` filter, not completed), due date order, at most 10. Add: an input "Add a quick task and press Enter" and Add: PUT of a new VTODO with SUMMARY. Tick: sets STATUS:COMPLETED and COMPLETED. Move: a menu of the person's projects where they may add work packages; creates a work package (type Task, or the project's first type) with the task's summary and due date, then completes the task with the work package's URL in its DESCRIPTION. Every call has a 5 s timeout; a failure shows "Nextcloud did not answer. Your tasks are safe there." and the block keeps its last list.
- The server makes the CalDAV calls (no browser to Nextcloud calls, so no CORS); requests carry the bearer token and nothing else.

## Welcome and tour

- A person is new when their account is less than 14 days old and `onboarding.dismissed` is false. Home then starts with the welcome card: "Welcome, <first name>" and a checklist: Open a project (any project overview visited), Log your first hours (a time entry exists), Add a picture (core avatar set), Join a meeting (participant of a core meeting). Items tick themselves from core data each render. "Hide" dismisses the card.
- "Show me around" starts the tour: a card with a highlight over one element at a time (Home's blocks, the Projects link, a project's menu, the account menu's Account settings), with step "2 of 6", Back, Next, Skip, and Escape to stop. Steps on another page navigate there. Focus moves into the card and returns to "Show me around" at the end. Done or skipped is remembered.
- Core's own first-login tour is not changed.

## Risks

- CalDAV with an OAuth bearer token works on Nextcloud's DAV endpoint; integration_openproject's token scope is the person's whole account. The block only reads and writes the chosen list.
