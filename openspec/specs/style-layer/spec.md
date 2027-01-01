# The style layer

## Purpose

A design system reaches OpenProject's pages as one style sheet in the page head: a layer of custom properties generated from the design system, mapped onto OpenProject's and Primer's own variables, then the plugin's static layers, which read only those properties. Reverse-specced from the shipped code (`OpenProject::Thematiq::Variables::Generator`, `OpenProject::Thematiq::Stylesheet`, `stylesheets/`) for story #228.

## Requirements

### Requirement: The variable layer maps the roles onto OpenProject's and Primer's variables, light only

The variable layer MUST write three blocks: `:root`, OpenProject's other colour modes, and the light theme. The colours MUST be mapped onto OpenProject's and Primer's variables in the light theme only; the radius and the font MUST apply in every mode, and the other modes MUST get the plugin's aliases from Primer's own variables. A missing token MUST leave its variables out rather than write a guess. A hostile value, one or every one at once, MUST never reach the CSS. The top bar MUST take the header colours of the vocabulary when the set has them, else the primary with a layer of its text, and text on the bar, on a dark menu and on the selected entry MUST follow the contrast rule; a menu colour that fails the validator MUST be dropped.

#### Scenario: The colours land in the light theme only
- GIVEN a full design system with the primary `#3669a5` and the ink `#1b1c1d`
- WHEN its variable layer is written
- THEN the light theme MUST set the header, the primary button, the selected menu entry and the default text from it AND neither colour MUST appear in `:root` or the other modes AND the radius and font MUST be in `:root`

#### Scenario: Hostile values never reach the CSS
- GIVEN every hostile value in every token, and all of them at once
- WHEN the variable layer is written
- THEN none MUST appear in the CSS

### Requirement: The dark theme takes the dark block, or stays OpenProject's

Without a dark block the dark theme MUST get nothing from the plugin. A dark block MUST write its colours to the dark theme only, with text that follows the contrast rule, and MUST NOT carry the light theme's white surfaces or name what it does not set. A dark block whose main text does not read on its page background MUST NOT be used. A hostile dark value MUST be dropped and listed; a dark block that is not an object MUST refuse the set. A custom design system MUST keep its base's dark block for what it does not set.

#### Scenario: A dark block writes its colours to the dark theme only
- GIVEN a dark block with a primary `#0b1f33`, an ink `#f0f6fc` and an action `#2ea043`
- WHEN the variable layer is written
- THEN the dark theme MUST set the header, the default text and the primary button from it, with dark text on the green button AND it MUST NOT set the button background or the menu colour

### Requirement: The vocabulary reaches the components it names

Vocabulary values MUST reach the variables of the components they name: status colours on Primer's scales, badge text, text, lines and corners, an opaque focus ring, buttons with the main button staying the action colour, the table and the workspace, the navigation wash, heading sizes and the body font, and form controls with the secondary button. A set without vocabulary MUST write no vocabulary variable, a set without a component value MUST keep OpenProject's, the dark theme MUST keep OpenProject's status colours, and a hostile value MUST never reach the layer.

#### Scenario: A set without vocabulary writes no vocabulary variable
- GIVEN a set without vocabulary, and the bundled catalogue
- WHEN their layers are written
- THEN the first MUST write no vocabulary variable AND the bundled sets MUST change only the vocabulary variables

### Requirement: The static layers read only what the variable layer writes

The style sheet MUST be the variable layer followed by the static files in file-name order, built once per design system and kept. No static file MUST be able to close the style element, its braces MUST balance, no text MUST be written with generated content, every colour MUST come from a variable, and only aliases the variable layer defines MUST be used.

#### Scenario: No file can close the style tag and every colour comes from a variable
- GIVEN every static layer
- WHEN it is read
- THEN it MUST hold no `</style`, balanced braces, no generated text, and colours only from the variable layer's aliases
