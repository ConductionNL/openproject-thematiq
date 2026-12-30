## Why

The plugin already makes Home and My page one page (the person's widget grid plus the Home blocks). Gina's boards OpHome, OpHomeSimple and OpOnboarding (her ADR 0023) add what people need when they arrive: their quick tasks, what is due this week, their projects and teams with where each stands, their time this week; a Simplified mode for people who come in once a week (suppliers, board members) with only their work, hours and projects; and a welcome with a checklist for new people. Quick tasks are a personal to-do list: that is Nextcloud Tasks, so the widget reads and writes the person's Nextcloud task list instead of inventing a store.

## What Changes

- **Home blocks**: "Due this week" (nl: "Deze week af"), "My projects and teams" (nl: "Mijn projecten en teams") with each project's kind, the person's role there and where it stands (phase and progress, or sprint day and progress), and "My time this week" (nl: "Mijn tijd deze week") with a bar per day and Log time. Each block can be removed and added back by the person.
- **Simplified mode** (nl: "Eenvoudige modus"): a switch next to the title of Home; Home then shows only My work (tick a work package when done), My hours (a short form to log time) and My projects, and the apps menu shows only Home, Projects, Hours and Notifications. "Show everything" (nl: "Alles tonen") switches it off. An administrator can start new people in Simplified mode.
- **Quick tasks** (nl: "Snelle taken") from Nextcloud Tasks: the person's chosen Nextcloud task list, add a task with Enter, tick it done, and "Move" turns it into a work package in a project (and marks the task done with a link to it).
- **Welcome for new people**: a welcome card with a getting-started checklist that ticks itself off (open a project, log time, set a picture, join a meeting) and "Show me around", a tour of tips with Back, Next and Skip over Home, Projects, a project and Account settings.

## Not taken from Gina's design

- Team mood (a mood poll): not OpenProject or Nextcloud data. Left out; see the questions on the epic.
- A global menu per role (product owner, programme manager, portfolio manager): one menu for everyone, permissions hide modules. The persona boards are examples of a configured Home, not separate menus.
- Widgets of every other page as draggable grid widgets: grid widgets are Angular and need the plugin's frontend-build variant. This change adds server-rendered Home blocks; grid widgets come later through that route.

## Impact

- `Shell::Home` gains blocks from `Portfolio::HomeBlocks`; table `thematiq_portfolio_person_settings` (per person: simplified, removed blocks, task list, onboarding state).
- Quick tasks use the person's Nextcloud connection through core's file storage OAuth token (integration_openproject); without it the block offers to connect.
