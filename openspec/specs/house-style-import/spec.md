# Importing a house style

## Purpose

An organisation that already has its house style as design tokens can bring it in as a new custom design system, instead of typing every value. This spec covers a CSS file of design tokens, the way thematiq writes a token set, an NL Design System theme converted by thematiq's table, and a Figma token set, which a design system can also be downloaded as. Reverse-specced from the shipped code (`OpenProject::Thematiq::CssTokens`, `OpenProject::Thematiq::NldsConverter`, `OpenProject::Thematiq::Figma`, `Figma::Reader`, `data/mapping/nlds-to-nextcloud.json`, `AdminController#css_upload`, `#nlds_upload`, `#figma`, `#figma_download`, `#figma_upload`, docs/figma.md) for story #228.

## Requirements

### Requirement: A CSS file of design tokens becomes a new custom design system, light and dark

A CSS file MUST be read as custom property declarations only: the ones in `:root`, and the dark values in a block whose selector or media query says dark, the last declaration winning. A reference between tokens, `var(--a)` or `var(--a, fallback)`, MUST be followed to its value in at most 16 steps, a missing reference MUST take its fallback, and a cycle MUST be skipped. The roles MUST be read under thematiq's names in thematiq's order, so `action` falls back to the primary colour and `accent` to the error colour, and the rest MUST go to the design system's vocabulary. Every value MUST pass the validator of its kind, and a semicolon or brace MUST end a declaration as in CSS, so nothing after it reaches a value. What was read MUST become a new custom design system based on the catalogue's default, and the report MUST name what was imported and every declaration skipped with its reason.

#### Scenario: Roles and vocabulary, light and dark, with references followed
- GIVEN a file whose primary colour is `var(--voorbeeld-red)` with `--voorbeeld-red: #c8102e`, a success colour `var(--missing, #008000)`, a dark media block and a `[data-theme-dark]` block
- WHEN it is read
- THEN the primary MUST be `#c8102e` AND the success colour `#008000` AND the dark primary, action, accent and ink MUST come from the dark blocks

#### Scenario: What cannot be used is skipped and named
- GIVEN the same file with a reference cycle, an unknown name and `--nldesign-color-warning: red; } body { display: none;`
- WHEN it is read
- THEN the cycle MUST be skipped as `reference` AND the unknown name as `unknown` AND the warning colour MUST be `red` AND no value MUST hold `display` or `}`

### Requirement: A CSS file that cannot be read is refused with a reason

A file MUST be refused with `empty` when it has no content, `too_large` above 512 KB, `too_many` above 5,000 declarations, `not_css` when it is not UTF-8 or a block does not close, and `nothing_usable` when no declaration is a token the plugin knows. A hostile value MUST never pass as a token. When the organisation already has the most custom design systems it may hold, the file MUST be refused with `too_many_designs`.

#### Scenario: Refusals
- GIVEN an empty text, a text over 512 KB, `:root { color: red; }`, an unclosed block and bytes that are not UTF-8
- WHEN each is read
- THEN they MUST be refused with `empty`, `too_large`, `nothing_usable`, `not_css` and `not_css` AND no hostile value MUST become the primary colour

### Requirement: An NL Design System theme converts by thematiq's table

An NL Design System theme MUST be read as a built theme CSS (custom properties in a class-scoped or `:root` block), a W3C Design Tokens document (`$value`) or a Style Dictionary `tokens.json` (`value`), with references followed, and the report MUST say which of the three it was. It MUST be converted by thematiq's mapping table, vendored as it is: its rules, its "never" list, its sources in order with the theme's brand prefix, which MUST be guessed from the names when none is given and MUST be a lowercase letter followed by at most 30 lowercase letters, digits and dashes, and its fallbacks (a literal, or a value worked out from another: a copy, a colour on it, darker, a mix, an alpha, an RGB triplet). Component tokens and layout that OpenProject fixes MUST NOT be carried, and MUST be named in the report as skipped. Every value MUST pass the validator of its kind; one that fails MUST fall to the table's default. The result MUST become a new custom design system based on the catalogue's default. A document that is not JSON or CSS, or nested deeper than the converter reads, MUST be refused.

#### Scenario: A built theme CSS converts by thematiq's table
- GIVEN a `.voorbeeld-theme` block with a primary colour, a link colour, a document colour and font, a page width and an error icon colour
- WHEN it is converted without a prefix
- THEN the prefix MUST be `voorbeeld` AND the primary, link, ink and font MUST come from the theme AND the hover MUST be the primary 10% darker AND the error colour's RGB triplet MUST be worked out AND the page width MUST be skipped as fixed by the layout

#### Scenario: A Style Dictionary and a DTCG document
- GIVEN a Style Dictionary document whose link colour refers to `{voorbeeld.color.primary}`, and a DTCG document with a document colour
- WHEN each is converted
- THEN the first MUST be read as `style-dictionary` with that colour as link and primary AND the second as `dtcg` with its colour as ink

#### Scenario: Hostile NL Design System input
- GIVEN `{not json`, the prefix `../etc`, a document nested 20 levels deep, and a theme whose document colour is `url(x)` after a rule that tries to break out
- WHEN each is converted
- THEN the first three MUST be refused AND the link colour MUST be read AND the document colour MUST fall to the table's default `#333333`

### Requirement: A design system downloads as a Figma token set under thematiq's names

A design system MUST download as a Figma token set in three formats: `dtcg` (W3C Design Tokens, `$value` and `$type`, colours as objects with their colour space, components, hex and, when see-through, alpha), `tokens-studio` (one file with `$themes`, `$metadata` and the sets `thematiq/light` and `thematiq/dark`) and `tokens-studio-legacy` (the same with `value` and `type`). Every role MUST be written under the CSS name thematiq reads that role from, at the path thematiq's writer gives it (the first segment, the second, then the rest joined by dashes), no path inside another, and with its CSS name in `$extensions["nl.conduction.thematiq"].cssVariable`. A value the format has no type for MUST go to a CSS-only list instead of a typed token. The file MUST be named `thematiq-<id>.tokens.json` or `thematiq-<id>.tokens-studio.json`, and an unknown format MUST give nothing. The vocabulary MUST be written under thematiq's names and types too.

#### Scenario: A DTCG download has typed tokens with thematiq's extension
- GIVEN a design system named `Test set` with the primary colour `#3669a5`, a radius of 8px and the font `Fira Sans`
- WHEN it is downloaded as `dtcg`
- THEN the primary MUST be a `color` token in `srgb` with hex `#3669a5` and the CSS name `--nldesign-color-primary` AND the radius a `dimension` of 8 px AND the font a list AND `rebeccapurple` as primary MUST go to the CSS-only list

#### Scenario: A Tokens Studio download has sets, themes and metadata
- GIVEN the same design system with a dark primary
- WHEN it is downloaded as `tokens-studio` and as `tokens-studio-legacy`
- THEN the set order MUST be `thematiq/light` and `thematiq/dark` with a theme for each AND the legacy file MUST carry no `$` key on a token

### Requirement: A Figma token set reads back as a new custom design system

A W3C Design Tokens file, a Tokens Studio file in either spelling, or the files of a Tokens Studio folder MUST be read as a new custom design system, light and dark, with its vocabulary. A token MUST be found by the CSS name in thematiq's extension first and by its path otherwise. An alias MUST take the value and the type of its target, a reference into another set of a Tokens Studio file MUST resolve, a later set in the set order MUST win, and a colour changed in Figma MUST win over the text the plugin kept. Every bundled set, every awkward value and the whole vocabulary MUST come back the same in every format.

#### Scenario: Every bundled set comes back the same in every format
- GIVEN every bundled set
- WHEN it is downloaded in each format and read back
- THEN its tokens, dark tokens and name MUST come back the same with nothing skipped

#### Scenario: A W3C file with groups, types and aliases
- GIVEN a W3C fixture with an alias, a see-through line colour, a display-p3 colour, a shadow, a reference cycle, a missing reference, a token of the wrong type and a token without a type
- WHEN it is read
- THEN the alias MUST take its target's value AND the display-p3 colour MUST be read from its hex AND the others MUST be skipped as `not_mapped`, `reference_cycle`, `reference_missing`, `wrong_type` and `missing_type`

### Requirement: A Figma token set is hostile input, read token by token

A Figma upload MUST be refused as `empty`, `invalid_json`, `not_an_object`, `too_large` above 512 KB, `too_many_files` above 40 files, `too_deep` beyond 12 levels, `too_many_tokens` above 5,000 tokens, or `nothing_usable`. Otherwise one bad token MUST NOT refuse the file: it MUST be skipped with its reason, and the report MUST name at most 200 of them, with plain-text paths and the full count. A reference cycle MUST be found, a chain of more than 16 references MUST end as `reference_too_long`, and a `$ref` to another file or address MUST be skipped as `ref_not_supported` without opening anything. Every value, the text the plugin kept included, MUST pass the validator of its role; a hostile value MUST never come out, and a token of an unknown type MUST never become a role.

#### Scenario: Refusals and caps
- GIVEN no files, `{ not json`, `[1, 2]`, a file with nothing usable, a file over 512 KB, 41 files, a file 40 levels deep and a group of 5,001 tokens
- WHEN each is read
- THEN they MUST be refused with `empty`, `invalid_json`, `not_an_object`, `nothing_usable`, `too_large`, `too_many_files`, `too_deep` and `too_many_tokens`

#### Scenario: Hostile values never come out
- GIVEN every hostile value as the primary colour, the font and the radius, in the CSS-only list and as a dark value, and `red; } body { display:none` as the primary
- WHEN each file is read
- THEN only the ink `#111111` MUST come out with no dark values AND the brace value MUST be skipped as `value_refused`
