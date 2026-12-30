## 1. Start page
- [ ] 1.1 `Store#launchpad_start?`/`save_launchpad_start`, `Shell.launchpad_start?` (needs the Nextcloud address); admin checkbox and hint; bundle key and error code; change log lines
- [ ] 1.2 Logo, brand block link and narrow-screen mark to `<nextcloud>/apps/launchpad/`, same tab
- [ ] 1.3 Unit tests (launchpad_start_test), admin page check

## 2. Launchpad's bar and app menu
- [ ] 2.1 `Shell::LaunchpadMenu` (base entries, keys, Nextcloud ids, FIRST_APPS 8, FIRST_ACTIONS 3, MAX_TABS 6, DEFAULT_TABS); no fixed fleet entry
- [ ] 2.1a Fleet apps from Nextcloud: column `offered` on `thematiq_personal_tabs`, `offered` in `GET`/`POST /api/v3/thematiq_bar` with its checks, the app switcher draws them under More with `LaunchpadMenu::ICONS` or the generic icon; tests for the offered scenarios (starts from Gina's draft #242)
- [ ] 2.2 `thematiq_launchpad_dialog` and `_launchpad_menu.html.erb`: apps, More/Fewer, Create from core's quick add, footer, admin link
- [ ] 2.3 Top bar: brand block (`Logo.launchpad_emblem_url`), tabs after the switcher, quick add labelled New; admin row max 6 with OpenProject always in it
- [ ] 2.4 Same-tab links in `assets/app_switcher.js`; `stylesheets/shell/80-launchpad.css` from tokens only
- [ ] 2.5 Labels en and nl, Dossiq as "Cases" / "Zaken"; e2e launchpad.spec (menu, More, Create, same tab)

## 3. A person's bar
- [ ] 3.1 Migrations `thematiq_personal_tabs` (user FK cascade, unique; app_keys nullable; display_name 255); `Thematiq::PersonalTabs` (of, row_of, choose, rename, name_of, ready?)
- [ ] 3.2 `Thematiq::TabsController` GET/POST `/thematiq/tabs`
- [ ] 3.3 `assets/launchpad_tabs.js`: drag on/off/along, Escape, Alt+P, Alt+arrows, full bar, live region, sequential saves with rollback, refresh on visibility
- [ ] 3.4 Unit tests (personal_tabs_test) and e2e for every scenario of "A person arranges their own bar"; axe with the menu open

## 4. Shared bar API
- [ ] 4.1 `API::V3::Thematiq::BarAPI` mounted on `API::V3::Root`; GET/POST exactly as design.md; 400/401/404 rules
- [ ] 4.2 API tests for every scenario of shared-bar-api; docs/api.md section
- [ ] 4.3 Cross-check with ConductionNL/thematiq `apps-menu-pins` (same field names, ids, max 6)

## 5. Account name
- [ ] 5.1 `PersonalTabs.name_of` in the account menu, avatar initials of that name
- [ ] 5.2 Tests: own bar shows it, others and comments keep the OpenProject name
