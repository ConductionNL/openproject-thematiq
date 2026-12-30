## Decisions

- Opaque means `Contrast.rgba(value)` gives alpha 1.0; a transparent or unmeasurable value is skipped.
- The contrast minimum is `Contrast::MINIMUM` (4.5:1), as for the existing text rule.
- Only the light scope is generated from these keys; other colour modes keep `--thematiq-bar: var(--header-bg-color)` (unchanged).
- The rule mirrors Thematiq for Nextcloud, so one token set gives one bar colour in both products. A demo that wants a white bar in both (Northwind) gets it by its token set, not by a plugin exception.

## Risk

`conduction-new` (Northwind, Conduction NL) turns from a white to a cobalt bar in OpenProject. That matches its Nextcloud bar; see the open question in the epic about Northwind's white header boards.
