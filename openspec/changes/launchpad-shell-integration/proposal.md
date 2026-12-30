## Why

In a Conduction workplace people start their day in Launchpad (Nextcloud) and open OpenProject as one of its apps. Today OpenProject's bar and app switcher are its own: the logo goes to OpenProject's home, the app menu lists OpenProject's modules, apps open in a new tab, and the apps a person pinned in Nextcloud are not there. Switching between the two feels like leaving the workplace.

Prototyped by Gina in a private fork (`openproject-gina`, branch `feat/launchpad-cases-name`, commits 4ff1ec1, 03542fb, aa621fc, d705178, 96a1c58, 2626739, 519646e) with a matching Nextcloud side in `thematiq-gina` (`feature/user-name-shared-with-openproject`). Re-specified here; the Nextcloud side is specified in ConductionNL/thematiq (`apps-menu-pins`) against the same API contract.

## What Changes

- An administrator setting "Launchpad is the start page" (nl: "Launchpad is de startpagina"), off by default, effective only with a Nextcloud address.
- With it on: the logo and the narrow-screen mark lead to Launchpad; the bar takes Launchpad's look and places (brand block "Projects" under the organisation name, tabs, search, New, bell, account); the app menu is Launchpad's base apps with OpenProject as "Projects", then the fleet apps Nextcloud offers the person (no fixed entry per fleet app; Ruben, 30 Dec 2026), plus a "Create" section with what core's quick add offers on that page; links of the bar and app menu open in the same tab.
- Each person can drag apps from the app menu onto the bar, off it, and along it (keyboard: Alt+P, Alt+arrow), at most six, stored per person in a new plugin table. Until they change it they get the administrator's row.
- A new endpoint `/api/v3/thematiq_bar` lets Thematiq for Nextcloud keep its pins and this bar the same for a person who connected the OpenProject integration. The plugin opens no connection itself.
- The account button shows the person's Nextcloud name when Nextcloud sent one.

## Impact

- Data: new table `thematiq_personal_tabs` (two migrations), new plugin setting key `launchpad_start`, included in the setup bundle (download, share, pull) with its own error code.
- Code: `Shell.launchpad_start?`, `Store#launchpad_start?/save_launchpad_start`, `Shell::LaunchpadMenu`, `Shell::AppSwitcher#thematiq_launchpad_dialog`, `Shell::TopBar` (brand, tabs, quick add label, start url), `Shell::AccountMenu`, `Shell::Logo.launchpad_emblem_url`, `Thematiq::PersonalTabs`, `Thematiq::TabsController`, `API::V3::Thematiq::BarAPI`, `assets/launchpad_tabs.js`, `assets/app_switcher.js` (same tab), `stylesheets/shell/80-launchpad.css`, admin page.
- Off by default: an OpenProject without the setting is unchanged.
- No logos of third parties are shipped: the brand block uses the token set's own emblem files or a generic Launchpad icon.
