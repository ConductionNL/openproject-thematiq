# Importing a house style

## Purpose

An organisation that already has its house style as design tokens can bring it in as a new custom design system, instead of typing every value. This spec covers a CSS file of design tokens, the way thematiq writes a token set, and an NL Design System theme converted by thematiq's table; the Figma route follows in a later slice. Reverse-specced from the shipped code (`OpenProject::Thematiq::CssTokens`, `OpenProject::Thematiq::NldsConverter`, `data/mapping/nlds-to-nextcloud.json`, `AdminController#css_upload`, `#nlds_upload`) for story #228.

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
