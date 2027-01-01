# Icon library

## Purpose

Government icon sets ship with the plugin, rebuilt by its SVG sanitiser, so any app on the instance can use an icon by name without a session. Reverse-specced from the shipped code (`OpenProject::Thematiq::Icons`, `Thematiq::APIController#icons`, `data/icons.json`, `public/thematiq/icons/`) for story #228.

## Requirements

### Requirement: The bundled icon sets are listed with their licences

The plugin MUST ship the icon sets `den-haag`, `dsfr`, `open-gemeenten` and `rvo`. The inventory in `data/icons.json` MUST name, for each set, its licence, its source, its icon names and their count, and the names MUST match the SVG files under `public/thematiq/icons/<set>/` one for one. An inventory that cannot be read MUST count as no sets, never as an error page. `GET /thematiq/api/v1/icons` MUST answer a signed-in person `version` 1, the URL template `/thematiq/icons/{set}/{name}.svg` (after the relative root), the source and the sets.

#### Scenario: The inventory matches the files
- GIVEN the bundled icon sets
- WHEN the inventory is compared with the files
- THEN each set MUST name a licence AND its names and count MUST equal its SVG files

### Requirement: Every icon is a clean SVG document

Every bundled icon MUST be an XML SVG document that the plugin's SVG sanitiser keeps exactly as it is, and MUST hold no script, no event handler, no `javascript:` address, no `foreignObject` and no reference outside the document.

#### Scenario: No icon can run or load anything
- GIVEN every bundled icon
- WHEN it is read
- THEN it MUST pass the sanitiser unchanged AND hold no script and no outward reference

### Requirement: An icon is used by name

An icon MUST be served as a static file at `/thematiq/icons/<set>/<name>.svg`, without a session. `Icons.url(set, name)` MUST answer that address only for a set and a name the inventory lists, and nothing for anything else, so a path cannot be built from an unknown set or a name such as `../../etc/passwd`.

#### Scenario: An icon by name
- GIVEN an icon name listed in the set `rvo`
- WHEN its address is asked, and then with the name `../../etc/passwd` and with the unknown set `amsterdam`
- THEN the first MUST be `/thematiq/icons/rvo/<name>.svg` AND the other two MUST be nothing
