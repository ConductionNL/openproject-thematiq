# The shell

## Purpose

The plugin draws OpenProject's top bar, project menu, app switcher, account menu, Gantt page and sign-in page the way the Nextcloud apps draw theirs, so the suite reads as one product. Where it has to override core, it does so only on the core files it was written against. This spec covers the core guard, the logo, the sign-in page, the Gantt page, the account menu, the app switcher, the create dialog, the app row of the top bar and the project menu; in story #228. Reverse-specced from the shipped code (`OpenProject::Thematiq::Shell::CoreGuard`, `Shell::Logo`, `Shell::SignIn`, `Shell::Gantt`, `Shell::AccountMenu`, `Shell::AppSwitcher`, `Shell::CreateDialog`, `Shell::CreateDialogFields`, `Shell::TopBar`, `Shell::AppRow`, `Shell::NextcloudApps`, `Shell::ProjectMenu`, `Shell::Home`, `Shell`, stylesheets/shell/60-gantt.css and 70-sign-in.css, assets/gantt.js, docs/shell-structure.md).

## Requirements

### Requirement: An override runs only on the core files it was written against

Every part of the shell that overrides core MUST name the core files it depends on, each with a checksum. When a file is missing or differs, that part MUST be switched off and the file named, and only that part: the other parts MUST see only their own files. Without a core at all, every file MUST be named.

#### Scenario: The guard names only the file that changed
- GIVEN a core with every guarded file as the plugin knows it, then one file changed, then no core at all
- WHEN the changed files are asked
- THEN none MUST be named AND then only that file AND then every guarded file

### Requirement: The top bar shows the logo that reads on it

The top bar MUST show the logo of the active design system as one plain CSS rule on OpenProject's logo element: on a coloured bar the variant for dark backgrounds first, on a light bar the plain logo, the pale high-contrast bar always the plain logo, and in OpenProject's dark theme a dark bar MUST keep the variant for dark backgrounds. Without another, the normal logo MUST be used, after the relative root. A design system without a bundled logo MUST write no rule, so OpenProject's own stays. Only a bundled logo with an emblem file MUST give the emblem for narrow screens. The address MUST never be able to leave its CSS string.

#### Scenario: The logo on a coloured and on a light bar
- GIVEN `zuiddrecht` on a blue bar, a set with a light bar, `dinkelland` mounted under `/op`, and `amsterdam` and `cunningham`
- WHEN the logo rule is written
- THEN the blue bar MUST show the logo for dark backgrounds AND the light bar the plain logo AND `dinkelland` MUST use `/op/thematiq/logos/dinkelland.svg` AND `amsterdam` and `cunningham` MUST write no rule

#### Scenario: The address cannot leave the CSS string
- GIVEN every bundled set and a logo address with quotes and braces
- WHEN the rule is written
- THEN every rule MUST be a plain logo rule or none AND the hostile address MUST give one rule with two quotes and one closing brace and no `<` or `>`

### Requirement: The sign-in page is drawn as the Nextcloud apps draw theirs, without an override

The sign-in page MUST show no top bar, the plain logo above a card on the ground colour, and, for an organisation whose design system has an emblem, the organisation's name and the emblem as a watermark; a set without an emblem MUST name no organisation. It MUST use only the two hooks of OpenProject's login view and a stylesheet, so OpenProject's form and every check stay as they are. The stylesheet MUST reach only the pages of the account controller, and the script MUST be nonced and only move the lead line, never write markup or make a request.

#### Scenario: An organisation with an emblem is named and shown
- GIVEN `zuiddrecht`, which has an emblem, and a set without one
- WHEN the sign-in page is drawn
- THEN `zuiddrecht` MUST show its plain logo, its emblem as watermark and "Gemeente Zuiddrecht" AND the other MUST name no organisation and show no watermark

#### Scenario: The sign-in parts stay on the account pages
- GIVEN the hooks, the stylesheet and the script of the sign-in page
- WHEN they are read
- THEN the parts MUST render on the two login hooks with a nonced script AND every selector MUST start with `body.controller-account` AND the script MUST use no `innerHTML`, `fetch` or `XMLHttpRequest`

### Requirement: The Gantt page is drawn as the OpGantt board, on core's own chart

On a project's Gantt page only, a script MUST add what the board has and core does not render, and a stylesheet MUST restyle core's own markup, everything scoped to a class on the body that only the script sets. The Gantt files of core MUST be a guarded part: when one differs, no script MUST be rendered, so core's own Gantt shows with the plugin's colours. Every text of the script MUST be translated, without em-dashes, and the script MUST read every text it gets.

#### Scenario: The script only runs on a project's Gantt page
- GIVEN the Gantt page of a project, the Gantt page outside a project, a work package list and no controller
- WHEN the page is asked whether it gets the script
- THEN only the first MUST AND every selector of the stylesheet MUST start with `body.thematiq-gantt`

### Requirement: The account menu is a dropdown under the avatar, with core's own entries

For a signed-in person the account menu MUST be a disclosure under the avatar instead of core's sheet: a button that says whether it is open and names its region, in the top layer, with core's own entries, captions and partials as links in a list so Tab keeps working. It MUST open on click and under the pointer, and close on Escape, with the focus back on the button, and when the pointer or the focus leaves it. Its script MUST write no markup and make no request. Signed out, or on any failure, core's own menu MUST render. It MUST be installed only with the top bar, when the top bar's core files are the known ones.

#### Scenario: The account menu is a disclosure that falls back to core
- GIVEN the account menu's source, partial and script
- WHEN they are read
- THEN the button MUST carry `aria-expanded` and `aria-controls` and the panel MUST be a `nav` in the top layer without `role="menu"` AND the script MUST close on Escape and return the focus AND signed out core MUST render

### Requirement: The app switcher lists Nextcloud's and OpenProject's apps, each with a second line

The list under the nine-dot button MUST have a heading, a column for Nextcloud and one for OpenProject, a second line for every entry, the current entry marked, "Manage apps" for an administrator only, and a button named "All apps and modules" that says whether the list is open. Other plugins MUST still be able to add to it through core's hook. Its script MUST never be able to close its tag and MUST reach nowhere. It MUST be installed only with the top bar, when the core file it replaces a method of is the known one.

#### Scenario: The app switcher says what it is and reaches nowhere
- GIVEN the app switcher's source, translations and script
- WHEN they are read
- THEN every entry the setting offers MUST have a second line AND the button MUST be named "All apps and modules" with `aria-expanded` AND "Manage apps" MUST be for an administrator only AND the script MUST hold no `</script` and no request, `eval` or `innerHTML`

### Requirement: Every create action of a project opens core's create dialog, with the board's fields

For a signed-in person, every create action of a project ("Create work package" in the project menu, the page's Create button, the types in the quick add menu) MUST open OpenProject's own create dialog instead of the create page, through core's dialog route and Turbo stream, with the board's texts and the relative root without a trailing slash. The dialog MUST add the board's fields in its order (parent, assignee, priority, start date, due date), only those the contract lets the person write, leaving both names of a rendered attribute out of core's hidden fields, and, when a Nextcloud address is set, a translated line to link the project folder in Nextcloud. Signed out, or when a guarded core file differs, no script MUST be rendered, and the stylesheet MUST apply only with the class the script sets.

#### Scenario: Only a signed-in person gets the dialog, with the board's fields
- GIVEN a signed-in person, a signed-out visitor, a core whose dialog file differs, and a contract that lets the person write the parent and the priority
- WHEN the create dialog is asked
- THEN only the signed-in person on the known core MUST get the script AND the fields MUST be the parent and the priority AND every selector MUST start with `body.thematiq-create-dialog`

### Requirement: The top bar shows a row of apps and modules, the design's by default

The top bar MUST show a row of icons for apps and modules: the design's row on a fresh install, an administrator's own row in its order without empties or repeats and at most twelve, or none. A value that cannot be read MUST fall back to the design's row, an unknown key MUST be refused and store nothing, and a key the setting already held MAY stay. The row MUST leave out what the person cannot open and fill up from the rest, give its last place to a current entry outside it, and know the global module of a project page. The Nextcloud address for the app links MUST be an `http` or `https` address, kept without a trailing slash; without one there MUST be no Nextcloud column.

#### Scenario: The app row setting
- GIVEN no setting, a blank one, `<script>`, `none`, `Files, gantt , files` and forty keys
- WHEN the row is read
- THEN the first three MUST give the design's row AND `none` no row AND the next `files` and `gantt` AND forty keys at most twelve

### Requirement: The project menu follows the design's groups and Home holds My page

The project menu MUST put core's items into the design's groups (plan, together, the bottom), leave an item of another plugin where core puts it, show a project's initials when it has no picture, and apply its nested layout only while the overrides are on; its script MUST never be able to close its tag. The tour MUST drop the steps at the return arrow the plugin's menu removes and keep the rest in order, and without the plugin's menu MUST be left as core wrote it. Home and My page MUST be one page that keeps every block but the welcome text.

#### Scenario: Menu items fall into the groups of the design
- GIVEN the items `work_packages`, `wiki-project-handbook`, `settings` and an item of another plugin, and the projects "Northwind rollout Lyon", "demo" and "(2026) audit"
- WHEN their groups and initials are asked
- THEN they MUST be plan, together, bottom and none AND the initials `NR`, `D` and `2A`
