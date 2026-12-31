## Decisions

### Kind resolution (pure function `ProjectKind.pick(workspace_type, value)`)
The attribute value is folded (lower case, spaces, dashes, dots and the superscript ² removed, `²` read as `2`) and mapped:

| Folded value | Kind | Label en / nl | Icon | Tone |
|---|---|---|---|---|
| scrum, scrumteam | scrum | Scrum team / Scrumteam | two arrows in a circle | success |
| kanban, kanbanteam | kanban | Kanban team / Kanbanteam | columns | success |
| safe, releasetrain, agilereleasetrain | release_train | Release train / Release train | train | done |
| waterfall, waterval | waterfall | Project · Waterfall / Project · Waterval | steps | attention |
| pm2 | pm2 | Project · PM² | compass | accent |
| pm2agile | pm2_agile | Project · PM²-Agile | route | accent |
| prince2 | prince2 | Project · PRINCE2 | flag | attention |
| tasklist, takenlijst, simple | task_list | Simple project / Eenvoudig project | checklist | neutral |

- Labels of scrum, kanban, task_list and release_train are the kind name alone; the others are "<kind name> · <value as the administrator wrote it>".
- Any other value: the icon of a project (or core's kind) and the label "<core kind> · <value>".
- No attribute or no value: core's kind: portfolio (briefcase, tone done), program (layers, done), project (board, neutral).
- A portfolio stays a portfolio whatever the value. A program becomes a release train only with a SAFe value.
- Icons are 24 px path data drawn in the text colour; tones map to the token set's status colours in `25-project-kind.css` (no hard-coded colours).

### Rights and performance
- Values are read through `ProjectCustomField.visible(user)` and the permission "View project attributes", in one query for all projects in the request (memoised per request). Without the right a user sees core's kind.

### Where it shows
- Switcher button: icon tile before the project name, kind label as text under it.
- Switcher list (`project_node_label`): icon tile and the label under the name; core's workspace type badge hidden (`show_workspace_type_badge?` false).
- Projects table (`Projects::RowComponent#name_link_section`): icon tile before the name. The name is otherwise as core draws it.
- Column "Kind" (`ProjectKindColumn`, key `thematiq_kind`) registered in core's column registry; not sortable or filterable (`SortHelper#find_filter_for_column` returns none for it); its value is the kind name ("Scrum team"). Core's own column for the attribute shows "Way of working". Neither is on by default: the administrator adds them through Configure view or Administration > Projects > Project lists.

### All projects
- `Header::Projects::NodeComponent#before_render` adds a first row "All projects" with the "all" icon (four squares). It leads where core's "leave project" leads: the same module for all projects, or Home where the module has no global page. It is hidden while the user searches in the switcher.
- The board OpWorkPackages draws this link at the foot of the list with a count; Gina's build puts it at the top. This spec follows the build (top); see the open question in the epic.
