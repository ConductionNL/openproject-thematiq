## ADDED Requirements

### Requirement: The top bar has the workplace header colour, as in Nextcloud

In the light theme, `--thematiq-bar` MUST be the token set's `component-header-background-color` when it is an opaque colour, else `color-header-background` when opaque, else the primary colour. `--thematiq-on-bar` MUST be the first of `component-header-color` and `color-header-text` whose contrast with the bar is at least 4.5:1, else the best contrasting of white, the set's ink and `#1b1c1d`. Logo variant, app button fill, search fill and bar lines MUST follow the chosen bar colour.

#### Scenario: Workplace bar wins over the website header
- GIVEN a token set with `color-header-background` `#ffffff`, `color-header-text` `#152d5c`, `component-header-background-color` `#21468b` and `component-header-color` `#ffffff`
- WHEN the variable layer is generated
- THEN the light block MUST contain `--thematiq-bar: #21468b;` and `--thematiq-on-bar: #ffffff;`

#### Scenario: Only a website header
- GIVEN a token set with `color-header-background` `#ffffff` and `color-header-text` `#1b1c1d` and no component header colours
- WHEN the variable layer is generated
- THEN the light block MUST contain `--thematiq-bar: #ffffff;` and `--thematiq-on-bar: #1b1c1d;`

#### Scenario: Text that fails contrast is skipped
- GIVEN `component-header-background-color` `#21468b` and `component-header-color` `#2a2a2a`
- WHEN the variable layer is generated
- THEN `--thematiq-on-bar` MUST NOT be `#2a2a2a` and MUST be a colour with at least 4.5:1 contrast on `#21468b`

#### Scenario: Same colour as Nextcloud
- GIVEN the token set `conduction-new` is active in OpenProject and in Thematiq for Nextcloud
- WHEN a person opens a page in each
- THEN both top bars MUST have the same background colour
