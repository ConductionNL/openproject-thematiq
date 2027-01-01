# History

## Purpose

Every change to the plugin's setup leaves a row with who made it, what and when, and the setup after it, so an administrator can see what happened and go back to an earlier version after seeing what that changes. Reverse-specced from the shipped code (`Thematiq::Change`, `AdminController#history`, `#history_version`, `#restore`, `#history_export`, `#record_change`) for story #228. The checks are end-to-end tests against a running OpenProject (test/e2e/specs/history.spec.js, bundle.spec.js) and the request-level script test/integration/admin_page_check.rb, because the history needs the database.

## Requirements

### Requirement: Every change leaves one append-only row with who, what and when

Every change an administrator makes to the setup, and every planned switch the plugin makes, MUST write one row with the action, the person, a short detail and the setup after it as a configuration file. A row MUST never be changed or deleted through the application. The configuration files of the 50 newest rows MUST be kept so each can be restored; older rows MUST keep who, what and when. A failure to write the history MUST NOT fail the change, and MUST be logged. Only administrators MUST see the history, and it MUST download as CSV.

#### Scenario: A change is listed with who made it
- GIVEN an administrator on the plugin's page
- WHEN they change the design system in use and open the history
- THEN the newest row MUST name the change and the administrator AND the history MUST download as CSV

### Requirement: An earlier version is restored only after a dry run

Opening a version MUST show what restoring it changes before anything is written, through the same checks as a configuration file uploaded by hand; a version that no longer reads MUST be refused whole, and one whose configuration file was cleared MUST NOT be restorable. Restoring MUST apply the settings and every choice per project and module in one transaction, and MUST itself leave a row. An unknown version MUST answer 404.

#### Scenario: Restoring a version shows what it changes first
- GIVEN a history with an earlier version
- WHEN the administrator opens it and restores it
- THEN the changes MUST be listed before the restore AND after it the earlier design system MUST be in use with a new row for the restore AND an unknown version MUST answer 404
