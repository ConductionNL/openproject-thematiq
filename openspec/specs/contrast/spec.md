# Contrast

## Purpose

Text in the house style must be readable. The plugin measures the contrast of every pair of text and background the shell draws, light and dark, picks text that reads on each background, and gives an administrator evidence for an audit against WCAG 2.1 success criterion 1.4.3 (4.5 to 1). Two documents are generated from the code so they cannot drift. Reverse-specced from the shipped code (`OpenProject::Thematiq::Contrast`, `OpenProject::Thematiq::Compliance`, `AdminController#compliance`, `#design_systems_in_use`, docs/contrast-report.md, docs/token-reference.md) for story #228. The public contrast check of the read API is in openspec/specs/read-api/spec.md.

## Requirements

### Requirement: The contrast ratio is measured as WCAG defines it, or not at all

The ratio MUST be WCAG's, rounded to two decimals, for hex colours and `rgb()`/`rgba()` in comma and space syntax. A see-through text colour MUST be mixed with its background first. What cannot be computed (a colour name, `hsl()`, a see-through background, a channel out of range, a malformed value) MUST give nothing, never a passing ratio, and a long run of spaces MUST be read in linear time.

#### Scenario: Known ratios, and nothing for what cannot be computed
- GIVEN black on white, `#767676` on white, `rgba(0, 0, 0, 0.68)` on white, and `red`, `hsl(0 0% 0%)` and `rgb(300, 0, 0)` on white
- WHEN the ratios are measured
- THEN they MUST be 21, 4.54 and that of `#525252` AND the last three MUST give nothing

### Requirement: Text goes where it reads

Text on a background MUST be the first candidate that reaches 4.5 to 1, else the candidate with the best contrast; on a background that cannot be read the first candidate MUST be kept. White MUST stay on the primary and action colours of every set generated from thematiq, and the text on every menu colour and every selected entry MUST read in both themes; a set's own selected-entry colour that does not read on its menu MUST give way to the rule. A set's dark block MUST be used only when its main text reads on its page background, and every dark block that is used MUST reach the minimum on every pair.

#### Scenario: The first candidate that reads is kept
- GIVEN the backgrounds `#1a67a3`, `#fafafa`, `#0e2045` and `not a colour`
- WHEN the text is picked from white and black
- THEN it MUST be white, black, white and white AND white MUST read on the primary and the action of every bundled set

#### Scenario: Every pair of every bundled set is computed and the known failures are exactly these
- GIVEN every bundled set, light and dark
- WHEN every pair is measured
- THEN none MUST be unknown AND the sets under the minimum MUST be exactly the recorded ones AND every dark block in use MUST reach the minimum

### Requirement: An audit report names every design system in use and its verdicts

The compliance report MUST list every design system in use with where it is used (the instance, a project, a module), each pair light and dark with its ratio and a `pass` or `fail` verdict against 4.5 to 1, and whether everything passes; it MUST download as JSON. The contrast of every shipped set and the reference of every token MUST be documents generated from the code, and a test MUST fail when either is out of date.

#### Scenario: The report marks failures and names where a design system is used
- GIVEN the default design system for the instance and a weak one for two projects
- WHEN the report is made
- THEN it MUST NOT pass AND the weak one MUST name both projects AND its muted text on the ground MUST fail AND it MUST be listed once
