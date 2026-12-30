## Context

Part of the portfolio area (rules in `portfolio-ways-of-working` design.md). Every page lists only what core's `visible` scopes give the person. The global menu items are added with core's menu API to `:global_menu` (shell-navigation draws that menu), each only when its module is on in at least one of the person's projects.

## Work packages by project

- Setup creates a public global `Query` "By project" (key `by_project`): filter status open, group by project, columns id, subject, type, status, assigned to, priority, due date, sort by project then id, `show_hierarchies` on so children sit under their parent. Administrators may change it like any query.

## Boards across projects

- Address `/boards/all`, menu item "Boards" in the global menu (core's own global boards index stays reachable from the tab All boards).
- **All projects**: columns are the statuses that occur among the open work packages, in core's status order, at most 8 (the rest under "More statuses"). Cards: #id, subject, type in its colour, assignee avatar, project. Swimlanes button: By project (default), By assignee, No lanes; the choice is in the URL. A lane header shows the project (or person), a count per status, and folds its lane. Filter: project, type, assignee, due (overdue, this week). At most 200 cards; beyond that "Showing 200 of 812. Filter to see the rest."
- **My work**: the same columns, only cards assigned to the person; a column above the person's WIP limit (plugin setting `portfolio_personal_wip`, default 5 for the status group "in progress") shows red with "<n> of <limit>".
- **All boards**: every core board (`Boards::Grid`) of the person's projects: name, project, and a bar of its cards per column; it opens the board.
- Drag a card to another column: PATCH `/api/v3/work_packages/:id` with the new status and the lockVersion; core's workflow decides. A refused move puts the card back and says core's message. Keyboard: Space picks a card, arrows move it, Space drops, Escape cancels; announced in a status region.

## Meetings across projects

- Core's global meetings page (`/meetings`) keeps its lists. A guarded view addition adds the tab "Calendar" (nl: "Agenda"): a month grid, each meeting as a block in its project's colour (a stable colour from the project id over the token set's categorical tokens), Previous, Next, Today, and a legend of projects.
- Past meetings show "Minutes" when the meeting's notes link a wiki page of the project or the project has a wiki page titled "<meeting title> <date>"; else "No minutes yet".

## Wiki across projects

- Address `/wiki/all`, menu item "Wiki". **Projects**: a card per project with a wiki the person may view: name, kind, page count, last edit (who, when), the start page and up to five top pages. The pages "Ways of working" and "OpenProject object guide" are left out of the lists because every wiki has them. **Recently edited**: the last 30 wiki page versions across projects, newest first, with project and author. **Watching**: the pages the person watches (core watchers), changed since their last visit marked.

## News across projects

- Core's global news index (`/news`) gets a filter row (guarded view addition): project, level (when the area is set up), search in title and summary; the filters go in the URL and narrow core's own query.

## People

- Address `/people`, menu item "People", for users who may see members in at least one project. Rows: everyone who is a member of a project the viewer is a member of (or public): avatar, name, home team (setup key `home_team`, a user custom field the administrator fills; empty shows "No home team"), roles as chips "<role> in <project>", e-mail when core's settings show mail addresses. Filter: project, role, home team; search on name.
- A row opens a panel: projects and roles, open work packages assigned (count and the first five), hours logged this month (only with `view_time_entries` in those projects), and cost rate (only with core's `view_cost_rates` in a shared project; otherwise not shown at all, not greyed).

## Reports (draft)

- Address `/reports`, menu item "Reports", tabs Agile, Classic, Work packages; a project filter on top (default: the person's projects).
- Agile: per team project, velocity (done points of the last six closed sprints) and the burndown of the active sprint (core's burndown data).
- Classic: milestone trend per project: for each milestone, its due date at each of the last 8 weeks from the work package journals, as lines; a slip is a later date than the first.
- Work packages: per project, open work packages by status and by type as bars.
- No saved dashboards in this change.

## Risks

- Guarded additions to core's meetings and news views fall back to core's pages when the guard trips.
