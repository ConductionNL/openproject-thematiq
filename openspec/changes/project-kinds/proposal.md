## Why

The boards (OpProjects, OpWorkPackages with the project switcher open) show at a glance what kind each project is: a portfolio, a program, a release train, a scrum or kanban team, or a project run waterfall, PM², PM²-Agile or PRINCE2. OpenProject records only three kinds (project, program, portfolio) and nothing about the way a team works. The switcher also lacks a way back to all projects.

Prototyped by Gina in a private fork (`openproject-gina`, commit 6651809). This change re-specifies it; nothing is copied.

## What Changes

- Each project has a kind: an icon on a toned tile, and a label ("Scrum team", "Project · PM²"). It shows on the project switcher's button, in its list, and before the name in the projects table.
- The kind comes from core's `Project#workspace_type` and an optional list project attribute named "Way of working" that an administrator creates. The plugin never creates or changes the attribute and guesses nothing.
- A plugin column "Kind" (nl: "Soort") in core's projects table column registry, available in exports.
- The switcher's list starts with a row "All projects" (nl: "Alle projecten").

## Impact

- New `Shell::ProjectKind`, `Shell::ProjectKindColumn`, `stylesheets/shell/25-project-kind.css`; override of `Header::ProjectSelectComponent#trigger_label` gets the icon.
- New guarded part `project_kinds`: `app/helpers/header/projects_helper.rb`, `app/helpers/sort_helper.rb`, `app/components/projects/row_component.rb`, `app/models/project_custom_field.rb`, plus `app/components/header/projects/node_component.rb` and `app/views/header/projects/index.html.erb` for "All projects".
- No migration. Reading is one query per request.
