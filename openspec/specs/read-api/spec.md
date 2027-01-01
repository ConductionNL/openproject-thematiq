# Read API

## Purpose

Other apps on the same OpenProject, and Thematiq for Nextcloud, read the plugin's design systems without administrator rights: the catalogue for a picker of their own, one design system with its style sheets, a contrast check, and the public shell-tokens answer in the shape Thematiq for Nextcloud serves. Nothing here writes. Reverse-specced from the shipped code (`OpenProject::Thematiq::ReadAPI`, `Thematiq::APIController`, `Thematiq::ShellTokensController`, docs/api.md) for story #228.

## Requirements

### Requirement: Signed-in people read the catalogue

`GET /thematiq/api/v1/sets` MUST answer, to anyone signed in, `version` 1 and one row per design system with its `id`, `name`, whether it is `custom`, whether it is `active` (the one in use), its `primary` colour and whether it is `dark`. A visitor who is not signed in MUST NOT get it.

#### Scenario: A summary names the active one
- GIVEN the design system `zuiddrecht` is in use
- WHEN its catalogue row is made
- THEN `active` MUST be true AND `primary` MUST be the set's primary colour

### Requirement: One design system, its style sheet and its manifest

For a design system id that exists, `GET /thematiq/api/v1/sets/<id>` MUST answer the set in the shape an export holds, `GET /thematiq/api/v1/sets/<id>/stylesheet.css` MUST answer the plugin's whole style sheet for it as `text/css` with `X-Content-Type-Options: nosniff`, the variable layer first, and `GET /thematiq/api/v1/sets/<id>/manifest` MUST answer `version` 1, the id and the style sheets a page needs to wear that design system, in cascade order, with the style tags they replace. An id that does not exist MUST answer 404.

#### Scenario: An unknown design system
- GIVEN no design system has the id `no-such-set`
- WHEN a signed-in person requests `/thematiq/api/v1/sets/no-such-set`
- THEN the answer MUST be 404

### Requirement: The contrast of two colours

`GET /thematiq/api/v1/contrast?foreground=<colour>&background=<colour>` MUST answer both colours as the validator reads them, their contrast `ratio`, the `minimum` 4.5 and the `large_text_minimum` 3.0, and a `verdict`: `pass` at 4.5:1 or more, `large_text_only` at 3:1 or more, `fail` below, and `unknown` with a null ratio when either colour cannot be read. A hostile value MUST NOT be answered back.

#### Scenario: The contrast check
- GIVEN the colour pairs black on white, `#888888` on white and `#cccccc` on white
- WHEN their contrast is asked
- THEN the verdicts MUST be `pass`, `large_text_only` and `fail` AND a hostile value MUST get a verdict and MUST NOT come back as a colour

### Requirement: The shell-tokens answer matches Thematiq for Nextcloud

`GET /thematiq/api/shell-tokens` MUST answer without a session, with `Cache-Control: public, max-age=60`, the design system in use in the shape Thematiq for Nextcloud serves at `/apps/thematiq/api/shell-tokens`: `version` 1, `id`, `name`, a 16-character `revision`, one value for each of the eighteen token roles (the default where the set has none) and the `logo` with its `url` and `inverse_url`. The `revision` MUST change when, and only when, the set, a token value or a logo address changes. When making the answer fails it MUST answer 503 and log the error.

#### Scenario: Shell tokens have Thematiq's shape
- GIVEN the design system `zuiddrecht` with a logo address
- WHEN the shell-tokens answer is made
- THEN its keys MUST be `version`, `id`, `name`, `revision`, `tokens` and `logo` AND `tokens` MUST hold a non-empty value for each of the eighteen roles

#### Scenario: The revision changes only when a value changes
- GIVEN the shell-tokens answer of `zuiddrecht`
- WHEN it is made again, for another design system, and with another logo address
- THEN the revision MUST be the same the second time AND differ in the other two cases
