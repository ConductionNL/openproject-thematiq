## Why

Nextcloud with Thematiq draws its top bar in the workplace header colour (`component-header-background-color`, `component-header-color`) when the token set has one. The plugin read only the website header colours (`color-header-background`, `color-header-text`), so for a set with both, such as `conduction-new` (white website header `#FFFFFF`, workplace bar cobalt `#21468B`), OpenProject's bar differed from Nextcloud's in the same workplace.

Found and fixed by Gina in a private fork (`openproject-gina`, branch `fix/top-bar-workplace-colour`, commit 6705162). Re-specified here.

## What Changes

- The bar colour is picked in this order: `component-header-background-color` when it is an opaque colour, then `color-header-background` when opaque, then the primary colour.
- The bar text: the first of `component-header-color`, `color-header-text` that reaches the contrast minimum on the chosen bar, else the best of white, the set's ink and `#1b1c1d`.
- `component-header-background-color` and `component-header-color` move from "carried" to "drawn" in the vocabulary.

## Impact

`Variables::Generator` (`BAR_KEYS`, `bar_colour`, the bar text), `Tokens::Vocabulary`, the generated `docs/token-reference.md`, `docs/shell-structure.md`, the e2e helper `barColour`. The logo choice (light or dark) follows the same bar colour. Every set with a workplace bar colour changes its OpenProject bar to match Nextcloud.
