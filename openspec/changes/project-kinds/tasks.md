## 1. Kind
- [x] 1.1 `Shell::ProjectKind` with `pick` (pure) and `for(project, user)` reading visible attribute values once per request
- [x] 1.2 Icons and tones, `stylesheets/shell/25-project-kind.css` on token set status colours
- [x] 1.3 Switcher list label and button (`project_node_label`, `trigger_label`), core badge off
- [x] 1.4 Icon before the name in the projects table (`name_link_section`)
- [x] 1.5 Guard part `project_kinds`; unit tests for `pick` covering every row of the mapping, unknown value, portfolio, program+SAFe

## 2. Kind column
- [x] 2.1 `Shell::ProjectKindColumn` in core's registry, not sortable/filterable, in exports
- [ ] 2.2 e2e: add the column, read it, CSV export holds it

## 3. All projects
- [x] 3.1 First row in `Header::Projects::NodeComponent#before_render`, target like core's leave-project link, hidden during search
- [x] 3.2 Guard node_component.rb and index.html.erb; e2e for the three scenarios
- [ ] 3.3 en and nl texts; docs/shell-structure.md "The kind of a project"
