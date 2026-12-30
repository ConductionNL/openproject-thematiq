## Context

The portfolio area is plugin work on OpenProject 17.9.x **Community edition**. Its rules, shared by every `portfolio-*` change:

1. **Community only.** The area never reads, sets or works around `EnterpriseToken`, never calls `EnterpriseToken.allows_to?` to switch its own behaviour, and never hides or restyles OpenProject's Enterprise banners. A capability OpenProject sells as Enterprise is either left out, or built as the plugin's own thing under its own name and data, and the change says which.
2. **OpenProject's objects first.** Everything is a project in core's hierarchy, a work package with a type, a version, a sprint (backlogs module), a time entry, a budget, a meeting or a wiki page. The area adds a table only for data core has no place for, and says so.
3. **Stable keys.** Fields, types and statuses the area creates are found by the id it stored, never by name.
4. **Server rendered.** Pages are Rails views with Primer components and core's classes; they draw no colours of their own (tokens come from the active set). Behaviour in the browser (dragging, folding) is small vanilla JS in `lib/open_project/thematiq/portfolio/assets/`, inlined like the shell's scripts.
5. **One look.** Boards are drawn with Gina's blue bar, letter keys and "work item"; the build shows the token set's bar, "work package" and core's #id.
6. **Words.** English and Dutch for every label; no em-dashes, no Title Case.

## The switch and the namespace

- Plugin setting `portfolio_enabled` (`true` or absent), a checkbox "Portfolio planning" (nl: "Portfolioplanning") in a new section of the admin page, with the hint "Levels, ways of working, roadmaps, hours and the steering pages for portfolios, programmes, trains and teams." (nl: "Niveaus, werkwijzen, roadmaps, uren en de stuurpagina's voor portfolio's, programma's, treinen en teams."). It travels in the setup bundle as `portfolio_enabled`.
- `Portfolio.enabled?` is true only when the setting is on AND `Portfolio::Setup.done?`. Every page, menu item, hook and validation of the area returns early when it is false.
- Code under `lib/open_project/thematiq/portfolio/`, controllers under `app/controllers/thematiq/portfolio/`, tables prefixed `thematiq_portfolio_`.
- One project module "Portfolio planning" (`thematiq_portfolio`) with the permissions each change adds; this change adds `view_portfolio_planning` (public within the module) and `manage_ways_of_working`.

## Set up portfolio planning

A button on the admin page section, "Set up portfolio planning" (nl: "Portfolioplanning inrichten"), shown to administrators. It runs `Portfolio::Setup.run!` in one transaction and lists what it made and what it found. Running it again creates only what is missing.

| Key | What | Created as | Values |
|---|---|---|---|
| `way_of_working` | project attribute "Way of working" / "Werkwijze" | `ProjectCustomField`, format list, not required, visible | Scrum, Kanban, SAFe, Waterfall, PRINCE2, PM², PM²-Agile, Agifall, Task list |
| `level` | project attribute "Level" / "Niveau" | `ProjectCustomField`, format list | Portfolio, Programme, Solution train, Release train, Team, Project, Subproject |
| `delivers_for` | project attribute "Delivers for" / "Levert voor" | `ProjectCustomField`, format text | free text |
| `owner` | project attribute "Owner" / "Eigenaar" | `ProjectCustomField`, format user | |
| types | Epic, Feature, User story | `Type`, only if no type of that name exists; an existing one is adopted | |

Later changes add their keys to the same table (goal types, WSJF fields, statuses). An existing attribute with the same name is adopted when its format fits; when the format differs the setup stops for that key and says "An attribute named Way of working exists with another format. Rename it or remove it, then run the setup again." (nl: "Er bestaat al een kenmerk Werkwijze met een ander formaat. Hernoem of verwijder het en start de inrichting opnieuw.").

Table `thematiq_portfolio_keys`: `key` string unique, `record_type` string (`CustomField`, `CustomOption`, `Type`, `Status`, `Role`), `record_id` integer, timestamps. `Portfolio::Keys.find(:way_of_working)` returns the record or nil. A value of a list attribute is found by the stored `CustomOption` id (`way_of_working.scrum`), so an administrator may rename "Scrum" to "Scrum (2 weeks)".

`project-kinds` reads the attribute by `Portfolio::Keys.find(:way_of_working)` first and by the name "Way of working" second. Its mapping table stays as it is.

Where the area reads a project's level (`Portfolio::Level.of(project)`): core's `workspace_type` portfolio or program wins (only possible with OpenProject's own Enterprise portfolios); else the `level` attribute's option key; else `project`, or `subproject` when the parent's level is Project or Subproject.

## Ways of working (`Portfolio::WaysOfWorking::PRESETS`)

| Key | Fits | Modules switched on | Overview frame |
|---|---|---|---|
| scrum | Team | work_package_tracking, backlogs, board_view, wiki, meetings, costs | team (portfolio-hierarchy) |
| kanban | Team | work_package_tracking, board_view, wiki, meetings, costs | team |
| safe | Portfolio, Solution train, Release train, Subproject | work_package_tracking, board_view, backlogs, gantt, wiki, meetings, budgets, costs, news | train (portfolio-hierarchy) |
| portfolio_programme | Portfolio, Programme | work_package_tracking, gantt, budgets, costs, wiki, meetings, news | portfolio (portfolio-hierarchy) |
| waterfall | Project, Subproject, Programme | work_package_tracking, gantt, calendar_view, budgets, costs, wiki, meetings, news, documents | stages (portfolio-stages-and-logs) |
| prince2 | Project, Subproject | same as waterfall | stages |
| pm2 | Project, Subproject | same as waterfall | phases (this change) |
| pm2_agile | Project, Subproject | waterfall plus backlogs, board_view | phases |
| agifall | Project, Subproject | waterfall plus backlogs, board_view | stages with sprints |
| task_list | Simple project | work_package_tracking | none |

- The preset is applied by `WaysOfWorking.apply(project)` once: when a project is created through the dialog, or when its Way of working is set for the first time on a project that has no `thematiq_portfolio_keys`-recorded preset yet (journal note "Modules of the way of working PM² switched on." / "Modules van de werkwijze PM² aangezet."). Changing the way of working later switches nothing off; the project settings say "Changing the way of working does not switch modules off. Switch them off under Modules if you do not need them." Applied presets are remembered in plugin setting `portfolio_presets_applied` (project ids).
- A module the instance does not have (for example `documents` removed) is skipped without error.

## New project dialog

- Address `/projects/start` (route name `thematiq_portfolio_new_project`). While the area is on, core's "New project" links (Projects page button, quick add "Project") lead here through a guarded override of `ProjectsHelper` link targets; the dialog's foot has "Use the full form" (nl: "Volledig formulier gebruiken") to core's `/projects/new`. With a `parent_id` parameter the dialog opens on Subproject with that parent.
- It renders as a Primer dialog over the Projects list, one scrolling form with three numbered sections, as the board draws it. Server rendered; changing a choice in section 1 or 2 re-renders sections 2 and 3 through a Turbo frame (no page reload, focus stays on the chosen card).
- Section 1 "What do you create?" (nl: "Wat maak je?"): cards, single choice, Project selected by default.

| Card | Line under it (en) | nl |
|---|---|---|
| Portfolio | Groups work with portfolio fields: a portfolio, a programme or a solution train, with goals and a budget. | Bundelt werk met portfoliovelden: een portfolio, programma of solution train, met doelen en een budget. |
| Project | Temporary work with a goal, a budget and an end, in a portfolio or programme. | Tijdelijk werk met een doel, een budget en een einde, in een portfolio of programma. |
| Team | A long-lived, multidisciplinary team in a release train, with people from any team. No finish date, no budget. | Een blijvend, multidisciplinair team in een release train, met mensen uit elk team. Geen einddatum, geen budget. |
| Subproject | A project under a parent, such as a release train under a portfolio or a part of a project. | Een project onder een ouder, zoals een release train onder een portfolio of een deel van een project. |
| Simple project | Only work packages, like a task list: no phases, budget, board or sprints. On its own or in a portfolio. | Alleen werkpakketten, zoals een takenlijst: geen fasen, budget, bord of sprints. Los of in een portfolio. |

- Section 2 "How will it work?" (nl: "Hoe gaat het werken?"): cards of the ways that fit (table above), each with an eyebrow Classic, Hybrid or Agile and one line. When the selected way no longer fits after a change in section 1, the first fitting way is selected. Simple project has no section 2.
- Section 3 "Details" (nl: "Gegevens"): always Name, Identifier (filled from the name as core does, editable), Template (core's project templates, "Empty" first), Owner (user, default the current user), Public (checkbox). Then per choice: Portfolio: Level (Portfolio, Programme, Solution train) and Parent (only for Programme and Solution train: projects of level Portfolio); Project: Portfolio or programme (optional parent); Team: Release train (optional parent of level Release train), Delivers for (text), Members (people from any project the creator may see members of); Subproject: Parent project (required), "Copy the members of the parent project" (checkbox, on).
- A summary box: "This switches on: <modules in words>." (nl: "Dit zet aan: ...") and the primary button "Create portfolio", "Create programme", "Create solution train", "Create project", "Create team", "Create subproject" or "Create project" for a simple project (nl: "Portfolio maken", "Programma maken", "Solution train maken", "Project maken", "Team maken", "Subproject maken").
- Submit: `Projects::CreateService` (or `Projects::CopyService` with the template), with `parent`, `custom_field_values` for Level and Way of working, then `WaysOfWorking.apply`, then members. Core's validation errors show next to their fields. The level rules of `portfolio-hierarchy` are checked here once that change is built; until then any parent is allowed. Only users with core's `add_project` (or `add_subprojects` on the parent) see the dialog; others get core's 403.
- After create: the new project's overview, with the flash "Scrum team Team Lyon is ready. Its backlog and board are on." (nl: "Scrumteam Team Lyon staat klaar. De backlog en het bord staan aan.").

## Overview frame (`Portfolio::OverviewFrame`)

- A guarded prepend of `Overviews::ShowComponent` renders the frame above core's grid when the area is on and the project's way of working has a frame. Core's grid, its widgets and its life cycle sidebar stay below it, untouched.
- **Phases frame** (pm2, pm2_agile): core's `Project::Phase` records of the project in their order (Initiating, Planning, Executing, Closing in core's default definitions), each a step with its dates and state (done when its finish date is past, current when today is inside, else coming), and the gate between steps under its core gate name (core's default names "Ready for Planning", "Ready for Executing", "Ready for Closing"; whatever the phase definitions say). The current phase is marked; "Next gate: Ready for Closing on 2 Nov" (nl: "Volgende poort: ..."). A project without active phases shows "This project has no phases yet. An administrator switches them on under Project settings, Life cycle." Core's sidebar keeps its own phase widget; the frame does not edit phases (core's own sidebar does).
- **Steering committee** card (pm2, pm2_agile): the project's members grouped by role, for the role names Project owner, Business manager, Solution provider, Project manager (nl: Projecteigenaar, Businessmanager, Oplossingsleverancier, Projectmanager), matched case-insensitive on core's role names. A role with no member shows "Nobody yet" (nl: "Nog niemand"). For pm2_agile the card sits under the phases and the line "Delivered in sprints by <Delivers for>" shows.
- Tiles under the phases for pm2: open work packages, overdue, and the current phase's progress (closed of all work packages whose dates fall in the phase).

## Ways of working page

- On create through the dialog, and from the button "Add the Ways of working page" (nl: "Pagina Werkwijze toevoegen") on the overview frame for whoever may edit the wiki, the plugin writes a wiki page "Ways of working" (nl title "Werkwijze") into the project's wiki (core `WikiPage`, so it is versioned and editable) from a template per way of working, in the instance's default language. It is never overwritten: an existing page with that title is left alone.
- Templates in `config/portfolio/ways_of_working/<key>.<locale>.md`: a badge line with level and way, an intro, roles with what they do, cadence and events, artefacts, gates or definition of done, the modules the preset switched on with links, and the method's sources (PM² from the European Commission's PM² guide, Scrum Guide, SAFe, PRINCE2 by name only, no copied text). Content per key as on the boards OpWaysOfWorking (PM², Records archive migration) and OpWaysOfWorkingLyon (Scrum team).
- The same step writes the page "OpenProject object guide" (nl: "Gids voor OpenProject-objecten") from `config/portfolio/object_guide.<locale>.md`: everything is a project with a level, the branches (agile, classic, hybrid), teams, money, work package types, fields, time, roles, views and a cheat sheet (board OpObjectGuideLyon). One text for every project, so it is the same everywhere.

## Risks

- Overviews are partly Angular (the grid). The frame is server rendered above it; if `Overviews::ShowComponent` changes, the guard turns the frame off and the overview is core's.
- `Projects::CopyService` with a template copies modules too; the preset is applied after the copy, so the template's modules stay and the preset's are added.
