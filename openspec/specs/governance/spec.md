# Governance

## Purpose

What an organisation needs to run the house style across test, acceptance and production: the environment can name the design system, a marker says which environment a page is on, tokens the organisation is moving away from are announced before they go, and the legal links under every page take only web addresses. Reverse-specced from the shipped code (`Store#environment_value`, `#environment_id`, `#environment_marker`, `#save_environment_marker`, `#deprecations`, `#save_deprecation`, `#delete_deprecation`, `#footer_links`, `#save_footer_links`, `AdminController#update_environment_marker`, `#update_deprecation`, `#update_footer_links`) for story #228.

## Requirements

### Requirement: The environment can name the design system, and it wins

When `THEMATIQ_DESIGN_SYSTEM` names a design system there is, a catalogue set or a custom design system, it MUST be the one in use whatever the admin page chose, and the admin page MUST NOT switch it. An unknown or hostile value MUST be ignored, the admin page's choice kept, and the value MUST be shown as it was given, cut at 64 characters, so the health report can say so. An empty value MUST count as none.

#### Scenario: The environment names the design system and wins
- GIVEN `amsterdam` chosen on the admin page and `THEMATIQ_DESIGN_SYSTEM=zuiddrecht`, and then `custom-2` with a custom design system of that id
- WHEN the design system in use is asked
- THEN it MUST be `zuiddrecht` AND then the custom one AND without the variable `amsterdam`

#### Scenario: An unknown or hostile value is ignored
- GIVEN the values `nothing-like-this`, `red; } body {`, `../../etc/passwd` and `custom-7`
- WHEN the design system in use is asked
- THEN each MUST be ignored with `amsterdam` kept AND an empty value MUST count as none

### Requirement: A marker says which environment a page is on

An administrator MAY give a label of at most 30 characters, plain text, and a colour; every page MUST then show it, with text in the best contrasting of white and `#1b1c1d`. An empty label MUST clear it. A label with markup, over 30 characters or trying to break out of CSS, and a colour the validator refuses, MUST be refused. `THEMATIQ_ENVIRONMENT_LABEL` MUST win over the admin page, and a bad value in it MUST be ignored. A configuration file MUST carry the marker and refuse a hostile one.

#### Scenario: The marker is saved, cleared and checked
- GIVEN no marker
- WHEN `Test` in `#008800` is saved, then an empty label, then `<script>`, a label of 31 characters and a colour `red; } body {`
- THEN the marker MUST be `Test` with white text AND then gone AND the rest MUST be refused AND `THEMATIQ_ENVIRONMENT_LABEL=Acceptance` MUST win over a saved `Test`

### Requirement: A deprecation announces a token before it goes, and changes nothing

An administrator MAY mark a token as deprecated, with a severity of `info`, `warning` or `critical`, an optional replacement that is another known token, an optional removal date in the future and a message. An unknown token, severity, replacement or date MUST be refused with `unknown_key`, `severity`, `replacement` or `removal`. Past its date a deprecation MUST read as due. A deprecation is a notice: it MUST NOT change or remove any value. A configuration file MUST carry deprecations and refuse a hostile one.

#### Scenario: A deprecation is saved with its rules and changes no value
- GIVEN the token `accent`
- WHEN it is deprecated as a warning with the replacement `color-error` and a removal date, and then with `nope`, the severity `fatal`, itself as replacement and the date `2020-01-01`
- THEN it MUST be listed and not due, and due after its date AND the others MUST be refused AND a critical deprecation of `primary` MUST leave every value as it was

### Requirement: The legal links take only web addresses

The privacy, imprint and accessibility links under every page MUST take only `http` or `https` addresses of a sensible length; an empty one MUST leave that link out. A `javascript:` or `data:` address, a protocol-relative address, another scheme or an address that is too long MUST refuse the save and keep the links of before.

#### Scenario: Footer links only take web addresses
- GIVEN a privacy link, an empty imprint and an accessibility link
- WHEN they are saved, and then `javascript:alert(1)`, `data:text/html,x`, `//evil.example`, `ftp://x` and a very long address
- THEN the two links MUST be kept AND every later save MUST be refused with the two links still there
