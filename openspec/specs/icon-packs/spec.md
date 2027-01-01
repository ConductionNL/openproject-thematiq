# Icon packs

## Purpose

OpenProject's own icons can follow the icon pack of the active design system, as thematiq does it: the Dutch sets draw them with Den Haag's icons and La Suite with the DSFR's. An administrator can follow the design system, choose one pack for every design system, or turn packs off. Only the frontend route draws them. Reverse-specced from the shipped code (`OpenProject::Thematiq::IconPacks`, `Thematiq.icon_pack`, `Thematiq.icon_pack_payload`, `Store#icon_pack_choice`, `Store#save_icon_pack_choice`, `AdminController#update_icon_pack`, `data/icon-packs.json`, `OpenProject::Thematiq::FrontendBuild`) for story #228.

## Requirements

### Requirement: The pack follows the design system of the active token set

Without an administrator's choice, the packs MUST be the ones `data/icon-packs.json` names for the design system of the active token set, in that order, keeping only packs the plugin ships. A custom design system MUST follow the set it is based on. OpenProject's icons MUST be drawn by the first of those packs that maps them; a pack that maps nothing, such as a set of pictograms, MUST be listed but MUST NOT draw. A token set whose design system names no pack, and a token set the file does not know, MUST keep OpenProject's own icons. Every set in the catalogue, except the plugin's own, MUST have a design system in the file.

#### Scenario: A Dutch set draws with Den Haag and a French one with the DSFR
- GIVEN the token set `utrecht` of the design system `nldesign`, whose packs are `rvo`, `open-gemeenten` and `den-haag`
- WHEN the pack is resolved
- THEN the three packs MUST be listed AND `den-haag` MUST draw OpenProject's icons AND the set `lasuite` MUST be drawn by `dsfr`

#### Scenario: A set without a pack keeps OpenProject's icons
- GIVEN the token sets `hoog-contrast`, `nextcloud`, `cunningham`, `conduction`, `openproject-default` and an unknown set
- WHEN the pack is resolved
- THEN no pack MUST be listed AND none MUST draw

#### Scenario: A custom design system follows its base
- GIVEN a custom design system based on `lasuite`, and one based on `rijkshuisstijl`
- WHEN the pack is resolved
- THEN the first MUST be drawn by `dsfr` AND the second by `den-haag`

### Requirement: An administrator can choose one pack or none

An administrator MUST be able to follow the design system (an empty choice), choose `none`, or choose one pack by name; only a pack the plugin ships and maps OpenProject's icons to MAY be chosen. A chosen pack MUST draw for every design system, and `none` MUST keep OpenProject's own icons. Any other value MUST be refused and MUST change nothing. A stored value that is no longer a pack MUST read as following the design system. A configuration file MUST carry the choice, and a file with an unknown choice MUST be refused with the code `icon_pack`.

#### Scenario: The administrator's choice wins and none means none
- GIVEN the token set `utrecht`
- WHEN the administrator chooses `dsfr`, and for the set `lasuite` chooses `none`
- THEN `dsfr` MUST draw AND with `none` no pack MUST draw AND only `den-haag` and `dsfr` MUST be choosable

#### Scenario: The store keeps a valid choice and refuses the rest
- GIVEN the store with no choice
- WHEN `dsfr`, then `none`, then `rvo`, `../dsfr`, `DSFR` and `x` are saved
- THEN `dsfr` and `none` MUST be kept AND the last four MUST be refused with `none` still stored AND a stored `gone` MUST read as following the design system

#### Scenario: A configuration file carries the choice
- GIVEN a configuration file with the icon pack `dsfr`, and one with `rvo`
- WHEN each is read
- THEN the first MUST carry `dsfr` AND the second MUST be refused with the code `icon_pack`

### Requirement: A pack icon fits an octicon or the pack is not drawn

The page MUST carry the drawing of the pack that draws, as JSON with the pack's name and, per mapped octicon, its width, whole-number height, paths and fill rule, and only on the frontend route. Every mapped icon MUST be filled paths only, with a viewBox that starts at `0 0`, one fill rule and no stroke; an icon with a stroke, a shape other than a path, or a missing file MUST make the whole pack not drawn, with the reason in the log, so OpenProject keeps its own icons. The frontend's list of octicon targets MUST be in step with the maps.

#### Scenario: Every mapped icon fits and an unfit one is refused
- GIVEN every pack the plugin maps, and two Den Haag icons drawn with a stroke and with shapes
- WHEN the packs are built and the two icons are read
- THEN every mapped icon MUST have a whole-number height, a width, paths and a fill rule AND the two icons MUST be refused naming the stroke or the shape

#### Scenario: The payload is JSON the module reads
- GIVEN the pack `dsfr` and the pack `rvo`, which maps nothing
- WHEN the payload is made
- THEN `dsfr` MUST give JSON with every mapped icon AND `rvo` MUST give nothing AND the frontend targets MUST equal what the maps write

### Requirement: The frontend route is known from a stamp of its sources

Whether OpenProject runs its frontend rebuilt with the plugin's module MUST be read from the stamp the frontend build writes: no stamp, or a broken one, MUST count as absent, a stamp of the current sources and plugin version as current, and a stamp of other sources or another version as stale but linked. The module MUST ship with the gem and export the plugin's module.

#### Scenario: The stamp says absent, current or stale
- GIVEN the default image, a stamp of these sources, sources changed after the build, another plugin version and a broken stamp
- WHEN the frontend route is asked
- THEN they MUST be absent, current, stale, stale and absent
