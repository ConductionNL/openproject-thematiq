# Own CSS and own tokens

## Purpose

An organisation can say what design tokens cannot: its own tokens as `--thematiq-org-<name>`, light and dark, for its own CSS and other plugins, and its own CSS, off by default and served last. Both are hostile input of the highest kind, so what is stored and served is written anew from checked parts. Reverse-specced from the shipped code (`OpenProject::Thematiq::CustomCss`, `Store#own_tokens`, `#save_own_token`, `#delete_own_token`, `#own_tokens_css`, `#custom_css`, `#served_custom_css`, `#save_custom_css`, `AdminController#update_custom_css`, `#update_own_token`, `APIController#own_tokens`, the page head) for story #228.

## Requirements

### Requirement: Own tokens are checked values served as --thematiq-org-<name>

An own token MUST have a name of a lowercase letter followed by at most 40 lowercase letters, digits and dashes, a kind of `color`, `length`, `number`, `font_family` or `duration`, a value the design token validator accepts for that kind, an optional dark value for a colour, and a label of at most 80 characters that defaults to the name. An organisation MUST be able to hold at most 100. A token that breaks a rule MUST be refused with the code of the rule (`name`, `kind`, `value`, `dark`, `label`, `too_many`) and MUST change nothing, and stored tokens MUST be checked again when they are read. Every page MUST carry them as `:root` custom properties named `--thematiq-org-<name>`, with the dark values in OpenProject's dark theme, and `GET /thematiq/api/v1/own_tokens` MUST answer them to a signed-in person. A configuration file MUST check them by the same rules.

#### Scenario: An own token is written light and dark
- GIVEN the colour `brand-ribbon` `#C8102E` with the dark value `#ff8099`, and the length `card-gap` `12px`
- WHEN both are saved and the page's CSS is made
- THEN `:root` MUST hold `--thematiq-org-brand-ribbon: #c8102e` and `--thematiq-org-card-gap: 12px` AND the dark theme MUST hold `--thematiq-org-brand-ribbon: #ff8099`

#### Scenario: A token that breaks a rule is refused
- GIVEN the name `Bad Name`, a name of 42 characters, the kind `url`, the dark value `url(x)` and every hostile value
- WHEN each is saved
- THEN they MUST be refused with `name`, `name`, `kind`, `dark` and `value` AND there MUST be no own-token CSS AND a configuration file with a hostile own-token value MUST be refused

### Requirement: Own CSS is written anew from checked parts and refused whole when one part fails

Own CSS MUST be read into rules and declarations by an allow-list parser and written anew from the parts: style rules, and `@media` blocks around them. Any other at-rule, a nested at-rule or block, `url()`, `expression()`, `image-set()`, `attr()`, a `javascript:` address, a binding or behaviour property, an escape, markup, an unclosed block or quote, and text outside a block MUST each refuse the whole submission with the reasons, and nothing MUST be stored. It MUST hold at most 64 KB and 1,000 rules. An empty text MUST be accepted and clear it. The output MUST never be able to close its style element.

#### Scenario: Rules and media are written anew
- GIVEN a comment, a rule with odd spacing, a rule with two selectors and `!important`, an `@media` block and a custom property on `:root`
- WHEN the CSS is checked
- THEN it MUST be accepted AND written back without the comment, one rule a line, the media block indented

#### Scenario: Every attack refuses the whole submission
- GIVEN `@import url(...)`, `@font-face`, `url(javascript:...)`, a tracking `url()`, `expression()`, `behavior`, `-moz-binding`, `</style><script>`, an escape, an unclosed block, a nested block, a nested `@media` and `attr()`
- WHEN each is checked
- THEN each MUST be refused with no CSS and the reason named AND a text over 64 KB MUST be refused as `too_large`

### Requirement: Own CSS is off by default and served last

Own CSS MUST be off until an administrator turns it on. The page MUST carry it only when it is on and not empty, after every other style of the plugin so it wins, and the stored CSS MUST be checked again on the way out, serving nothing when it no longer passes.

#### Scenario: Own CSS is served only when it is on
- GIVEN stored own CSS with the switch off, and then on
- WHEN the page's CSS is asked
- THEN nothing MUST be served while it is off AND the checked CSS MUST be served once it is on
