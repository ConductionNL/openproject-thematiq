# Design tokens

## Purpose

Every value of a design system, wherever it comes from (the catalogue, the editor, an import, a configuration file), passes one validator before it reaches a style. A design system is a token set in thematiq's set shape: its roles, thematiq's fuller vocabulary, and dark values for both. Reverse-specced from the shipped code (`OpenProject::Thematiq::Tokens::Validator`, `Tokens::TokenSet`, `Tokens::Vocabulary`, `Tokens::Defaults`) for story #228.

## Requirements

### Requirement: One validator decides every value, by kind

A colour MUST be a hex colour of 3, 4, 6 or 8 digits, a named colour, `transparent`, or a well-formed `rgb()`, `rgba()`, `hsl()` or `oklch()`, and MUST be written back in lower case. A length MUST be zero or a non-negative number with a unit the plugin allows, within a sensible size. A font stack MUST be at most 20 families of plain names, quotes normalised to single quotes. A file name MUST be a plain name with an image extension, a generator's path giving the name only, and never climb out of its folder. A label MUST be plain text of at most 120 characters, line breaks turned into spaces. Every other value, every hostile value included, MUST be refused.

#### Scenario: Colours, lengths and font stacks are accepted and cleaned
- GIVEN `#1A67A3`, `RebeccaPurple`, `rgb(26 103 163 / 50%)`, `0.5REM` and `"Fira Sans", system-ui, sans-serif`
- WHEN each is validated
- THEN they MUST come back as `#1a67a3`, `rebeccapurple`, the same function, `0.5rem` and `'Fira Sans', system-ui, sans-serif`

#### Scenario: Hostile and broken values are refused
- GIVEN every hostile value, `inherit`, `rgb(1,2)`, `rgb(1,2,3`, `-3px`, `3 px`, `9999px`, 21 font families, `../a.svg` and a label of 121 characters
- WHEN each is validated for its kind
- THEN each MUST be refused

### Requirement: A token set reads the set shape and falls back value by value

A token set MUST read thematiq's set shape: an id, a name, the tokens, optional dark tokens, a vocabulary and its dark values, and a logo. A missing token MUST fall back to the base or the last-resort value without being listed; a token the validator refuses MUST fall back and be listed as rejected. Unknown token keys MUST be ignored, and a hash outside the set shape refused. In strict mode, used for imports, an unknown key or any invalid value MUST refuse the whole set. A logo MUST be kept only when it is marked redistributable and has a plain file name. A token set MUST come back the same through the set shape.

#### Scenario: Hostile tokens fall back and are listed
- GIVEN a set whose primary and radius are hostile and whose link is missing
- WHEN it is read, and then read in strict mode
- THEN the primary and radius MUST fall back and be listed as rejected AND the link MUST fall back without being listed AND strict mode MUST refuse the set

### Requirement: The vocabulary carries thematiq's fuller set of values, light and dark

The vocabulary MUST hold thematiq's values beyond the roles, each with a kind that has its own validator, none a role or a role's name, none an address, each with a CSS name that maps both ways and a three-part path. A value that fails MUST be dropped, a key the plugin does not carry MUST be left out rather than refused, and nothing MUST be worked out for a key a set leaves out. Dark vocabulary values MUST be drawn in the dark theme where the light ones are. The whole vocabulary MUST survive export, import and every Figma format, and an import MUST refuse an unknown key, a role's name or a bad value in it. A custom design system MUST keep only the vocabulary values that differ from its base, and a bad value in the editor MUST be an error on its key.

#### Scenario: A set keeps its vocabulary and drops what fails
- GIVEN a set with a good error colour, a bad success colour and a key the plugin does not carry, light and dark
- WHEN it is read
- THEN the error colour MUST be kept light and dark AND the bad value and the unknown key MUST be left out AND the bundled catalogue's vocabulary MUST pass whole
