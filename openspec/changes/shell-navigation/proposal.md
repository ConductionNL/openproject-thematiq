## Why

The project menu of OpenProject swaps itself for a module's submenu when you open that module, repeats "Create work package" that the quick add button already offers, shows breadcrumbs that say again what the menu says, and its collapse button does nothing because the plugin fixes the width of the menu. The boards (OpWorkPackages, OpHome, OpNav) draw one calm, fixed menu with the views of a module as pills on its page.

Designed and prototyped by Gina in a private fork (`openproject-gina`, branch `feat/launchpad-cases-name`, commits 4998ce0, 7a68b5b, fae41ff). This change re-specifies it so the pool can build it here; nothing of the fork is copied.

## What Changes

- "Create work package" leaves the top of the project menu and Home. The quick add button (+) in the top bar keeps every work package type on every page.
- The menu group "Work together" is renamed "Collaborate" (nl: "Samenwerken").
- The main menu is one level and the same on every page: no drill-down, no back arrow, no arrows on rows.
- The links core puts in a module's submenu (default and saved views, groups) are drawn as a row of pills under the page title, with "Save as pill" that opens core's own "Save as".
- Home and Notifications keep the global menu, with Home marked as current.
- Breadcrumbs are hidden on every page (a path inside a list, such as departments, stays).
- The collapse button leaves a 68 px rail of icons instead of nothing.

## Impact

- Code: `Shell::ProjectMenu` (render_menu, render_menu_node, render_menu_toggler, render_projects_top_menu_node), `Shell::Home`, `assets/project_menu.js`, new `stylesheets/shell/30-fixed-menu.css`, `35-menu-rail.css`, `37-breadcrumbs.css`; `30-nested-menu.css` goes. Guarded core files gain the main menu toggle service and resizer.
- The Gantt page's own chips ("All open", "Milestones only") become the generic pills.
- No data, no API, no migration.
