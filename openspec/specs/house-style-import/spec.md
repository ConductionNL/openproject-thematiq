# Importing a house style

## Purpose

An organisation that already has its house style as design tokens can bring it in as a new custom design system, instead of typing every value. This spec covers a CSS file of design tokens, the way thematiq writes a token set; the Figma and NL Design System routes follow in later slices. Reverse-specced from the shipped code (`OpenProject::Thematiq::CssTokens`, `AdminController#css_upload`) for story #228.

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
