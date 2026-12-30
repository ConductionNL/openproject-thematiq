## Context

OpenProject 17.9.1 renders the project menu as a flat `ul` with `li > div.main-item-wrapper` rows. A module with a submenu has `ul.main-menu--children` under its row, filled in two ways:

1. Plain menu children (Project settings, Administration, Backlogs): the list is in the page.
2. A lazy Turbo frame (work packages `work_packages_sidemenu`, boards, meetings, team planner, calendar, Gantt, projects): core's `OpenProject::Common::SubmenuComponent` with `op-submenu--*` classes, loaded when the frame becomes visible.

Core then swaps the sidebar for the submenu (`menus--main#descend`, classes `open`/`closed`).

## Decisions

### The fixed menu
- `render_menu` of `Shell::ProjectMenu` sets the class `thematiq-nav-fixed` on the menu. Every CSS rule of this change is scoped to that class, so when the core guard switches the override off, core's sidebar swap is back in one move.
- CSS shows every row in both states (`open`, `closed`) and hides `ul.main-menu--children` and `div.main-menu--children-menu-header` (back arrow). `render_menu_toggler` returns an empty string, so no row has an arrow.
- Group titles (Plan, Collaborate) stay as title rows before the first item of a group (existing fixed map in `render_menu_node`).

### The pills
- `assets/project_menu.js` (inlined at body bottom through `view_layouts_base_body_bottom`) reads the links in `ul.main-menu--children` of the open row. For frame-based submenus it lets the hidden frame load (removing `loading="lazy"` / setting `src`), then reads `op-submenu--item-action` links.
- It draws a `nav.thematiq-views` (accessible name "Views" / "Weergaven") under the page title, above any tabs of the page. Each pill is a link with core's href, text and counter; the selected one has `aria-current="page"`. Groups of core's submenu are separated by a thin line, with the group title as the group's accessible name.
- More than 10 entries: the first 10 show, plus always the current one and saved work package views (`query_id=` in the href). A quiet pill "Show all N" / "Alle N tonen" shows the rest and moves focus to the first newly shown pill.
- A submenu that is not a list of links (Activity filters with a form, the wiki page tree) moves into a `details` panel that opens under a "Filters" / "Filters" or "Pages" / "Pagina's" pill.
- A MutationObserver on `document.body` redraws when core's links change (a saved view appears as soon as core lists it); the draw is skipped when a JSON signature of the groups did not change. The observer is re-bound per Turbo visit.
- One work package on its own page gets no pills.
- Core's search field and create button from the submenu are not drawn: each module's page has its own create button; "Show all" replaces the search.

### Save as pill
- Shown only where core has a "Save as" action: the "Save as" link on the Projects page, or the "Save as" entry of the "More" menu on work package views (found by `I18n.t('js.toolbar.settings.save_as')`).
- Clicking it opens core's own action. When the entry is in a menu that renders late, the script opens the menu and retries every 50 ms, at most 40 times (2 s), so it works when the menu opens slowly. Name, rights and saving stay core's.

### Home and Notifications
- `render_menu` renders the global menu on Home and Notifications, with Home marked selected. On Notifications core's filters move into a hidden block that the script draws as pills.
- Home loses "Create work package"; the greeting stays.

### No breadcrumbs
- `37-breadcrumbs.css` hides `op-breadcrumbs` and the back link it becomes on a phone, on every page. A path inside a list (departments) is not a breadcrumb and stays.

### The rail
- Core's collapse state is used as is: `MainMenuToggleService`, class `hidden-navigation` on `#main`, the button on the menu's edge and the per-browser memory in local storage.
- `35-menu-rail.css`: from 1012 px (core's breakpoint), a collapsed menu is a 68 px rail with the row icons, the project switcher as its icon only, and the group titles hidden. Row names stay in the DOM for screen readers and the script adds them as `title` tooltips. Below 1012 px the menu is core's overlay panel (open or gone). Core's two other toggle buttons are hidden from 1012 px so there is one.
- The fixed width in `geometry/30-sidebar.css` must yield to the collapsed state.

### Core guard
Guarded (checksums in `core_guard.rb`): `frontend/src/stimulus/controllers/dynamic/menus/main.controller.ts`, `frontend/src/global_styles/layout/_main_menu.sass`, `app/components/open_project/common/submenu_component.html.erb` and `.sass`, `frontend/src/app/core/main-menu/main-menu-toggle.service.ts`, `frontend/src/app/shared/components/resizer/resizer/main-menu-resizer.component.ts`. `lib/redmine/menu_manager/top_menu/projects_menu.rb` is no longer guarded (its override goes).

## Risks
- The pills depend on core's submenu markup; the guard switches the whole fixed menu off together.
- Loading every lazy frame of the open module costs one request per page; only the open module's frame is loaded.
