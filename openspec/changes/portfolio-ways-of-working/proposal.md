## Why

OpenProject runs every project the same way: one overview, one set of modules, one New project form. A municipality or ministry runs Scrum teams, release trains, PM² and PRINCE2 projects side by side, and each needs its own modules, its own frame on the overview and an explanation of how that project works. Gina designed this in her fork of the design system (boards OpCreateProject, OpProjectPm2, OpProjectOverview, OpWaysOfWorking and its siblings, her ADRs 0012, 0024, 0025, 0034) on an OpenProject instance with an Enterprise token. This change re-specifies it for OpenProject 17.9 **Community edition**, as the first change of the portfolio area of this plugin. Nothing of her fork is copied: the pool cannot read it, so everything it needs is written here.

It is the first change of the area because it gives value on its own: a project gets the right modules, a New project dialog that asks what, how and then the details, an overview that starts with its method's frame, and a Ways of working page in its wiki.

## What Changes

- **The portfolio area**: an administrator switch "Portfolio planning" (nl: "Portfolioplanning") on the plugin's admin page, off by default. While it is off nothing of the area shows, and the plugin behaves as today.
- **Set up portfolio planning**: one administrator action that creates, where missing, the project attributes "Way of working" and "Level", the work package types and fields the area uses, and remembers each by id, so an administrator can rename them later. It never changes an existing attribute's values without asking.
- **Ways of working as presets**: each way of working (Scrum, Kanban, SAFe, Waterfall, PRINCE2, PM², PM²-Agile, Agifall, Task list) switches on its project modules once, when a project gets it.
- **New project** (nl: "Nieuw project"): a three-step dialog. 1. What do you create (Portfolio, Project, Team, Subproject, Simple project); 2. How will it work (only the ways that fit the choice); 3. the details that follow. A summary lists the modules it switches on, and the button says what it makes ("Create Scrum team").
- **The overview follows the way of working**: PM² and PM²-Agile projects get a frame on top of the overview with core's project phases and their gates and the steering committee; Scrum and Kanban teams get a sprint block (built in `portfolio-hierarchy`).
- **Ways of working page**: a wiki page per project explaining its method (roles, cadence, artefacts, gates or definition of done, the modules it uses), and the shared page "OpenProject object guide".

Out of this change, in later changes of the area: the levels' rules and pages (`portfolio-hierarchy`), the stages of Waterfall, PRINCE2 and Agifall (`portfolio-stages-and-logs`).

## Not taken from Gina's design

- Her build uses OpenProject's Enterprise portfolio and program workspaces and OpenProject's project creation wizard. Both are Enterprise (`portfolio_management`, `project_creation_wizard`). Here a portfolio and a programme are ordinary projects with the Level attribute; the dialog creates them through core's ordinary project create service. When an instance does have OpenProject's own portfolios, a project whose workspace type is portfolio or program counts as that level (read only; the plugin never sets a workspace type).
- Custom phase definitions are Enterprise (`customize_life_cycle`). The PM² frame uses core's default phases as they are; it never edits the phase definitions.
- Her letter keys (T-455, F-412) and the word "work item" are not taken: OpenProject's "work package" and numeric #id stay.
- Her blue OpenProject bar, the ministry's system font and the 90 % zoom are not taken: one look, Lato, grey ground, 15 px, from the token sets.

## Impact

- New `lib/open_project/thematiq/portfolio/` (namespace `OpenProject::Thematiq::Portfolio`), controller `Thematiq::Portfolio::ProjectsController` (New project), `Portfolio::Setup`, `Portfolio::WaysOfWorking`, `Portfolio::OverviewFrame`.
- One migration: table `thematiq_portfolio_keys` (stable key to record id).
- Guarded core parts: `Overviews::ShowComponent` (frame on top), core's new project link (leads to the dialog).
- Extends `project-kinds`: the kind reads the "Way of working" attribute the setup remembers, whatever its name.
