## Why

A manager or a team member who works in five projects has to open each one to see its boards, meetings, wiki and news. OpenProject has a global work package list, a global meetings list and a global news list, but no boards, wiki or people across projects. Gina's boards OpAllWorkItems, OpAllBoards, OpAllMeetings, OpAllWiki, OpNews, OpPeople and OpReports (her ADRs 0022, 0027, 0033, 0034) give each module a page across all your projects in the global menu. Everything reads core data the person may already see, so it is Community.

## What Changes

- **Work packages across projects**: a public global view "By project" (nl: "Per project") made by the setup: open work packages grouped by project, columns #id, subject, type, status, assignee, priority, due date. It shows as a pill (shell-navigation). Pure core configuration.
- **Boards** (nl: "Borden") across projects, `/boards/all`: tabs All projects (every open work package of your projects in status columns, swimlanes by project, by assignee or none; lanes fold and show counts), My work (your cards from every project), All boards (every core board of your projects with a bar of its cards per status). Dragging a card to another column changes its status through core's API.
- **Meetings** across projects: core's global meetings page gets a Calendar tab (a month coloured by project) and Past shows whether minutes exist (a wiki page linked from the meeting).
- **Wiki** across projects, `/wiki/all`: tabs Projects (a card per project wiki with page count, last edit and main pages), Recently edited and Watching.
- **News** across projects: core's global news page gets filters on project, level (projects, programmes, trains, teams) and a search.
- **People** (nl: "Mensen"), `/people`: everyone in your projects with their home team and every role they hold, a profile panel with their projects and open work, and cost rates only for those allowed to see them.
- **Reports** (nl: "Rapportages"), `/reports`: report tabs Agile (velocity per team, sprint burndowns), Classic (milestone trend), Work packages (open by status and type per project), all from core data. Drafted: needs Ruben's go before building.

## Not taken from Gina's design

- The Program board tab on Boards: in `portfolio-pi-planning`.
- Workflows, Service desk, Delivery, Code, Pipelines, Packages, Tests and Logs as global modules: not in the portfolio area (see the epic).
- Saved, shared and starred report dashboards with dragging: later, after Ruben's go.

## Impact

- Controllers `Thematiq::Portfolio::AllBoardsController`, `AllWikiController`, `PeopleController`, `ReportsController`; guarded additions to core's meetings index and news index (a tab, filters).
- Setup key `home_team` (user custom field, list, values entered by the administrator) and the global query `by_project`.
- No tables.
