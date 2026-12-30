## 1. Create and Collaborate
- [ ] 1.1 Remove the "Create work package" override of `render_projects_top_menu_node` and its guard entry; remove the button from Home
- [ ] 1.2 Rename the group title "Work together" to "Collaborate" (en) and "Samenwerken" (nl)
- [ ] 1.3 Update unit tests (shell_test, create_dialog) and e2e (shell.spec, create-dialog.spec)

## 2. Fixed menu and pills
- [ ] 2.1 `render_menu` sets `thematiq-nav-fixed`; `render_menu_toggler` returns nothing; global menu on Home and Notifications with Home selected
- [ ] 2.2 `stylesheets/shell/30-fixed-menu.css` replaces `30-nested-menu.css`
- [ ] 2.3 `assets/project_menu.js`: read core's submenu links (loading the open module's frame), draw the pill nav, groups, fold after 10, "Show all N", Filters/Pages panel, MutationObserver per Turbo visit
- [ ] 2.4 Gantt chips become the generic pills (drop the Gantt-only chips)
- [ ] 2.5 Guard the menu files listed in design.md
- [ ] 2.6 e2e: pills on Work items, saved view appears, fold, Filters panel, Home global menu; axe on Work items

## 3. Save as pill
- [ ] 3.1 Find core's "Save as" (Projects link, work package "More" menu entry) and open it, retrying 50 ms x 40
- [ ] 3.2 e2e: dialog opens, also with a delayed menu; button absent on Meetings

## 4. Breadcrumbs and rail
- [ ] 4.1 `stylesheets/shell/37-breadcrumbs.css`
- [ ] 4.2 `stylesheets/shell/35-menu-rail.css` on `#main.hidden-navigation` from 1012 px; tooltips from the script; one toggle button; guard the toggle service and resizer
- [ ] 4.3 e2e: collapse, reload keeps it, expand; no breadcrumbs at 1440 and 375 px
- [ ] 4.4 docs/shell-structure.md and CHANGELOG
