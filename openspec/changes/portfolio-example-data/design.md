## Context

Part of the portfolio area (rules in `portfolio-ways-of-working` design.md). Needs the setup to have run; refuses otherwise.

## Loader

- `Portfolio::Examples.load!(set, today: Date.current)` reads `examples/<set>.yml` and creates records through core's services (`Users::CreateService`, `Projects::CreateService`, `WorkPackages::CreateService`, `TimeEntries::CreateService`, version and sprint creation, budgets) as an administrator, so core's validations hold. Plugin records (stages, increments, guardrails, check-ins, approvals) through the plugin's models.
- Dates in the YAML are offsets in days from the anchor date (`d: -3`), turned into dates from `today`. Story points, statuses and relations are named, resolved after creation.
- Every record a set makes is tagged in a plugin setting `portfolio_examples_loaded` (`set => {projects: [ids], users: [ids]}`), so remove can archive projects and lock users it made, and loading a set twice is refused ("The example set region is already loaded.").
- Users get example names and `@example.org` addresses, random passwords, no mail.
- Refuses on an instance with more than 20 non-example projects unless `force=true` is passed, to protect real instances.
- The admin page button shows only when `portfolio_examples` is on (a setting an operator sets through the environment `OPENPROJECT_THEMATIQ_PORTFOLIO_EXAMPLES=true`), never by default.

## The sets

- `region`: as Gina's main world (boards OpPortfolios, OpProjects, OpPiPlanning, OpGoals): portfolios Digital region, Customer rollouts, Product, Internal; Workplace solution train with Workplace ART and Identity ART; Citizen ART, Grid ART; teams Lyon, Core, Identity, Kiel, Flensburg, Field, GIS; programme Data centre move Kiel with Server migration Kiel (PRINCE2) and Network migration; Records archive migration (PM²) with two subprojects; Northwind rollout Lyon (PM²-Agile, delivered by Team Lyon); Netzausbau Nord (Agifall); six goals with key results; PI 26.4 with objectives, dependencies and risks; requests and decisions as on OpIntake and OpDecisions; one week of hours.
- `ministry`: as the OpMin boards: a ministry portfolio, five phases with gates (core phases for the PM² migration programme), fifteen projects (identity, files, mail, chat, video, office), departments as portfolios, a registry of 131 work packages.
- `commission`: as the OpEc boards: generated from a compact description (directorates as portfolios, a mix of every way of working) to reach 50 portfolios and about 400 projects, for scale tests of Portfolio steering and Timelines.
