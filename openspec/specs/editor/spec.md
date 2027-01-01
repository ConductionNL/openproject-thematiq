# The style editor and custom design systems

## Purpose

An administrator makes the organisation's own design system in the editor: a design system of the catalogue as the base, with the values that differ typed in, light and dark. The editor groups the tokens as thematiq's editor does, shows the contrast checks next to the colours they concern, and previews the result; nothing typed reaches a style before it passes the validator. Reverse-specced from the shipped code (`OpenProject::Thematiq::CustomDraft`, `OpenProject::Thematiq::Editor`, `OpenProject::Thematiq::Preview`, `OpenProject::Thematiq::ShortForm`, `ThematiqHelper`, `Store#custom_drafts`, `#custom_draft`, `#custom_set`, `#save_custom`, `#delete_custom`, `#next_custom_id`, `#custom_active?`, the editor page and its script) for story #228.

## Requirements

### Requirement: A custom design system is a base with checked overrides

A custom design system MUST be a design system of the catalogue as its base, a name of at most 80 characters with line breaks turned into spaces, and the values that differ from the base. An empty field, or a value equal to the base's, MUST NOT be an override. A value the validator refuses, or one over the length limit, MUST be an error on its field, MUST never reach the token set or its CSS, and MUST come back in its field to be corrected. Unknown keys and wrong shapes MUST be ignored. A dark value typed in the editor MUST be checked the same way, with its own error, and an empty dark field MUST keep the base's dark value without working one out. What the store keeps MUST be the name, the base and the overrides, and stored overrides MUST be checked again on the way out; a custom design system whose base left the catalogue MUST use the catalogue's default as base.

#### Scenario: Valid overrides win over the base and invalid ones never reach it
- GIVEN the base `zuiddrecht` with the overrides primary `#aa0055`, radius `12px` and a font, and then a primary `red; } body { display:none`
- WHEN the custom design system is made
- THEN the three MUST win with the rest from the base AND the bad primary MUST be an error with the base's primary kept and the typed text back in its field

#### Scenario: A dark value from the editor is kept or is an error of its own
- GIVEN a dark primary `#123456` and a dark error colour, an empty dark field, and a dark value the validator refuses
- WHEN each custom design system is made
- THEN the first two MUST reach the dark block AND the empty field MUST keep the base's dark value AND the refused one MUST be an error on `dark.primary` with the base's dark value kept

### Requirement: An organisation keeps up to fifty custom design systems, each under its own id

Each new custom design system MUST get its own id, `custom` and then `custom-2` up to `custom-50`, none replacing another, and no catalogue design system MUST be able to take such an id. Saving under an existing id MUST change that one only. Saving MUST NOT apply it; activating it MUST make it the one in use, picking a catalogue set MUST turn it off but keep it, and deleting the active one MUST fall back to the chosen catalogue set. An invalid custom design system MUST NOT be stored, a broken stored one MUST be ignored, and an id from outside MUST NOT be taken as it is.

#### Scenario: Each new custom design system gets its own id
- GIVEN no custom design systems
- WHEN two are saved, one is activated, a catalogue set is picked and the active one is deleted
- THEN they MUST be `custom` and `custom-2` with their own values AND activating MUST make it the one in use AND picking a catalogue set MUST keep it AND deleting MUST fall back to the catalogue set

### Requirement: The editor groups every token once and shows the checks next to their colours

Every token MUST be in exactly one group of the editor, the roles first in the groups of thematiq's editor (branding, content area, buttons, typography) and the vocabulary in groups of its own under "More values". Every vocabulary key MUST have a label and every kind a hint and an error text. Every contrast check MUST be one the contrast report knows, MUST be shown next to a token with its ratio and verdict, and the menu check MUST NOT apply without a menu colour. Every colour MUST have a dark field and nothing else MUST have one. The editor's script MUST be inlined with a nonce, use the validator's own patterns, hold only the plugin's own data, never be able to close its tag, write only the properties the preview reads, and the page MUST have no event-handler attribute.

#### Scenario: Every token is in exactly one group
- GIVEN every role and every vocabulary key
- WHEN the editor's groups are read
- THEN each MUST be in one group only, the roles first AND every group MUST have a label and a hint

#### Scenario: The script cannot close its tag and uses the validator's patterns
- GIVEN the editor page and its script
- WHEN their data and patterns are read
- THEN the data MUST hold only the plugin's own data and no `</script>` AND the patterns MUST be the validator's AND the page MUST carry the script with a nonce and no handler attribute

### Requirement: The preview draws every design system from validated values only

The small picture and the shell preview of a design system MUST use its tokens, with a property for every token and every colour worked out from them, readable text on a dark menu, and a neutral value for a token the set does not have, never a value from outside. Every style of every bundled set MUST be safe, and a hostile value, one or all at once, MUST never reach a style. A swatch for an optional role the set does not have MUST be white, and a dark swatch MUST show the dark value or a bare checkerboard.

#### Scenario: Hostile values never reach a style
- GIVEN every hostile value in every token, and all of them at once
- WHEN the pictures are drawn
- THEN no style MUST hold any of them AND every style of every bundled set MUST be safe

### Requirement: A house style can start from two colours

"Start from your colours" MUST take a main colour and a background colour, each a six-digit hex colour, and MUST refuse anything else. From them it MUST work out the brand roles only: the primary and the action colour, the ground, a hover and border shade with a quarter black, a selected-entry tint, and a link colour that reaches 4.5 to 1 on the background, darker when the main colour is too light. Every value MUST be one the validator takes, the rest MUST come from the default design system, and the result MUST open in the editor unsaved.

#### Scenario: Two colours give the brand roles
- GIVEN the main colour `#c8102e` and the background `#ffffff`, and then a light main colour
- WHEN the short form is worked out
- THEN the primary and action MUST be `#c8102e`, the ground `#ffffff` and the hover `#960c23` AND the link MUST read on the background in both cases AND anything but two hex colours MUST be refused
