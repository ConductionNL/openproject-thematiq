# The catalogue

## Purpose

The plugin ships the design systems thematiq publishes, generated from thematiq, plus OpenProject's own colour themes written for the plugin, so an organisation can pick one without typing a value. The file in the gem is not trusted more than any other input. Reverse-specced from the shipped code (`OpenProject::Thematiq::Catalogue`, `OpenProject::Thematiq::DesignSystems`, `data/catalogue/shell-catalogue.json`, the plugin's own catalogue file, `public/thematiq/logos/`) for story #228.

## Requirements

### Requirement: The bundled catalogue is thematiq's, complete, with OpenProject's own themes

The bundled catalogue MUST be the one generated from thematiq (its `generated_from` names thematiq), with `cunningham` as the default and first, and the last-resort values MUST be cunningham's. Every set MUST bring every role and a menu colour, and every set but the stock Nextcloud one MUST bring a dark block with every dark key. The plugin's own file MUST add OpenProject's three colour themes, named as OpenProject's, and MUST NOT be able to replace a generated set. No value in the bundled catalogue MUST be refused, and every bundled set MUST generate safe CSS.

#### Scenario: The bundled catalogue loads whole
- GIVEN the bundled catalogue
- WHEN it is loaded
- THEN it MUST load without an error or a skipped entry, with `cunningham` first AND every set MUST have every role and a menu colour AND the OpenProject themes `openproject-default`, `openproject-gray` and `openproject-navy-blue` MUST be in it

### Requirement: A catalogue file is read as hostile input and loading never fails

Every set MUST go through the token set and so through the validator. An entry that is not a set, or has an id already taken, MUST be skipped and counted. A hostile value MUST fall back to the last-resort value and be listed as rejected, never reaching the CSS, and a hostile name MUST be cleaned or replaced by the id. A file that is missing, not JSON or too large MUST give the last-resort set and say why. The default MUST be `cunningham`, else the first set, and the rest MUST be ordered by name.

#### Scenario: Hostile entries, values and names
- GIVEN a file with entries that are not sets, a duplicate id, a hostile primary colour and radius, and a name with markup or a line break
- WHEN it is read
- THEN the bad entries MUST be skipped and counted AND the two values MUST fall back and be listed AND the names MUST be cleaned or replaced by the id

#### Scenario: Files that cannot be used
- GIVEN a missing file, a file that is not JSON and one over the size limit
- WHEN each is loaded
- THEN it MUST say `missing`, `invalid_json` and `too_large` AND hold only the last-resort set

### Requirement: Only redistributable logos are used, and every one is clean

A set's logo MUST be used only when the catalogue marks it redistributable and the named file is in the plugin's logo folder; every logo the catalogue names MUST be in the gem, and nothing else. No bundled logo MUST hold a script, a `foreignObject`, an event handler, a `javascript:` address, an entity declaration or an outside reference.

#### Scenario: Only logos marked redistributable are used
- GIVEN every bundled set
- WHEN its logo is asked
- THEN a set whose logo is marked redistributable MUST get its file AND any other MUST get none AND no bundled logo MUST be able to run or load anything

### Requirement: The catalogue can be searched by name and id

A search MUST match every word of the query in a set's name or id, ignoring case, and an empty query MUST give every set. A query that matches nothing, such as `<script>`, MUST give none.

#### Scenario: Search
- GIVEN a catalogue with Gemeente Breda, Gemeente Zuiddrecht, Rijkshuisstijl and one more
- WHEN `GEMEENTE`, `zuid gemeente`, `rijks` and `<script>` are searched
- THEN they MUST give both gemeenten, Zuiddrecht, Rijkshuisstijl and nothing

### Requirement: Colour sets belong to thematiq's whole design systems, which name their documentation

The whole design systems above the colour sets MUST be thematiq's: NL Design System, La Suite, high contrast, a soft light theme, Cunningham, and none. Each set MUST belong to the one thematiq's token-sets list gives it, a thematiq set without one counting as NL Design System, a set thematiq does not know (such as OpenProject's own themes) belonging to none, and a custom design system following its base. A design system MUST name its documentation address where it has one, and a design system's own documentation address MUST come before that of its whole design system. An address MUST be an `http` or `https` address with a host, else dropped, refused on import and in a configuration file, and an error in the editor; it MUST travel in the export file, and a documentation link MUST open in a new tab without the opener.

#### Scenario: Each set belongs to its design system
- GIVEN the sets `frankendesk`, `hoog-contrast`, `utrecht`, `openproject-default` and a custom design system based on `lasuite`
- WHEN their whole design system is asked
- THEN they MUST be La Suite, high contrast, NL Design System, none and La Suite AND `../lasuite` MUST NOT be a known design system

#### Scenario: A set links to the documentation of its design system, its own address first
- GIVEN NL Design System, a set of it, and a custom design system with its own address `https://house.example.org/style`
- WHEN their documentation is asked
- THEN NL Design System MUST give `https://nldesignsystem.nl` AND the custom one its own address AND `javascript:alert(1)` MUST be dropped
