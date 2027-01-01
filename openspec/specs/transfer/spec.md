# Transfer

## Purpose

An administrator can move a design system, or the whole setup, from one installation to another: test to production, or one organisation to the next. One design system travels as a JSON file in the set shape; the whole setup travels as a configuration file, which is also what every version in the history holds. Both files are read as hostile input. Reverse-specced from the shipped code (`OpenProject::Thematiq::Transfer`, `OpenProject::Thematiq::Bundle`, `Store#replace_setup`, `AdminController#export`, `#import`, `#bundle_export`, `#bundle_import`) for story #228. How an export names the uploads it leaves behind is in openspec/specs/uploads/spec.md.

## Requirements

### Requirement: A design system is exported as a file in the set shape and imports as it was

An exported design system MUST be a JSON file in the set shape and nothing else (`id`, `name`, `tokens`, and `logo` when it has one), named `thematiq-<id>.json` with any character other than letters, digits, `_` and `-` replaced by a dash. Importing an export MUST give the same id, name and tokens, for every bundled set and for a custom design system, whose overrides MUST again be only the values that differ from its base. Every set entry of the catalogue files MUST import as it is written there.

#### Scenario: Export then import gives the same design system
- GIVEN a design system with the accent `#cc0000`, every bundled set, and a custom design system with two overrides
- WHEN each is exported and the export imported
- THEN each MUST come back with the same tokens AND the custom one with the same overrides AND the file name MUST be `thematiq-house-style.json` for the id `house-style`

### Requirement: An imported design system is hostile input and one bad value refuses the file

An import MUST be refused with `empty` for anything that is not text with content, `too_large` above 64 KB, `invalid_json` for text that is not JSON, not UTF-8 or nested deeper than four levels, `not_an_object` for JSON that is not an object, `id_invalid`, `name_invalid`, `tokens_missing` or `logo_invalid` for a set that does not hold together, and `unknown_keys` for a key the set shape does not have, at every level. One hostile token value MUST refuse the whole file, also when a duplicate key tries to carry it past the check. A token that is `null` MUST count as missing. A logo reference that leaves the plugin's folder MUST be dropped, not followed, and a name MUST be kept as plain text that never reaches the CSS.

#### Scenario: Broken and hostile files are refused whole
- GIVEN an empty text, a file padded over the cap, `{ not json`, `[]`, a set with the id `../../etc`, a set with the key `script`, and a set whose `primary` is given twice, the second time as `red; } body { display:none`
- WHEN each is imported
- THEN they MUST be refused with `empty`, `too_large`, `invalid_json`, `not_an_object`, `id_invalid`, `unknown_keys` and `token_invalid`

#### Scenario: A hostile logo reference is dropped and a hostile name stays text
- GIVEN a set whose logo file is `../../../etc/passwd` and whose inverse logo is an outside address, and a set named `<script>alert(1)</script>`
- WHEN each is imported
- THEN both logo references MUST be dropped AND the name MUST be kept as text AND the design system's CSS MUST NOT hold `script`

### Requirement: The whole setup travels as one configuration file

The configuration file MUST carry the format `openproject-thematiq-bundle`, version 1, the plugin's version, the settings that make up the setup and nothing else, and the choices per project and module with the project named by its identifier, sorted. Uploaded files MUST NOT travel in it. A file in the shape with one custom design system MUST move it into the list of custom design systems. Reading a file back MUST give the same settings and choices and no changes. A store that takes a file MUST replace only the setup's part of its settings and keep everything else.

#### Scenario: A configuration file reads back as it was written
- GIVEN a setup with a custom design system `Town hall`, a choice for the meetings module and one for the project `demo-project`, and a setting that is not part of the setup
- WHEN the configuration file is written, read back and given to a store
- THEN it MUST hold both choices and not the other setting AND read back with no changes AND the store MUST keep the other setting and make `custom-2` active

### Requirement: A configuration file is checked whole and shows what it changes before it is applied

A configuration file MUST be refused whole when it is empty, not JSON, larger than 2 MB, not the bundle format, of another version, or holds an unknown key or setting. Every custom design system, setting, project choice and per-module choice MUST be checked again as the store checks what it reads: a hostile value, an id from outside, an active design system that does not exist, an address that is not a web address, a module that does not exist, a duplicate choice or a project this installation does not have MUST each refuse the file with its own code. Before it is applied, the changes it makes MUST be listed by name, and nothing MUST be written until the administrator confirms.

#### Scenario: Broken and hostile configuration files are refused whole
- GIVEN an empty file, `{nope`, a file of another format, of version 2, with a key `script`, and with a setting `base_url`
- WHEN each is read
- THEN they MUST be refused with `empty`, `invalid_json`, `not_a_bundle`, `version`, `unknown_keys` and `settings`

#### Scenario: Names and ids from outside are checked
- GIVEN configuration files with the custom design system id `../etc`, the active design system `nothing-like-this`, the Nextcloud address `javascript:alert(1)`, a choice for the module `evil`, a duplicate choice and a project this installation does not have
- WHEN each is read
- THEN they MUST be refused with `customs`, `active`, `nextcloud_url`, `scopes`, `scopes` and `scope_project`

#### Scenario: The changes name what a restore does
- GIVEN a setup with only `cunningham` active, and a configuration file with a custom design system and two choices
- WHEN the changes are listed
- THEN they MUST start with the active design system changing from `cunningham` to `custom-2` AND name every change, the two choices included

### Requirement: A configuration file named at start-up applies itself once per change

When `THEMATIQ_BUNDLE_FILE` names a configuration file, the plugin MUST make it the setup when OpenProject starts, through the same checks as a file uploaded by hand, and only when the file changed since it was last applied, so an administrator's later changes stay until the file changes again. One process at a time MUST apply it. It MUST never fail a start: without the setting it is off, before the plugin's tables are ready it waits, and a missing or refused file MUST change nothing and say why.

#### Scenario: Applied once, and again only when the file changes
- GIVEN a file that makes `zuiddrecht` active
- WHEN OpenProject starts, an administrator then makes `amsterdam` active, OpenProject starts again, and the file is changed to `rotterdam` before the next start
- THEN the first start MUST apply it AND the second MUST leave `amsterdam` as unchanged AND the third MUST apply it again

#### Scenario: Off, not ready, missing and refused
- GIVEN no setting, tables that are not ready, a file that is not there, and a file whose active design system is `nope`
- WHEN OpenProject starts with each
- THEN the outcome MUST be off, not ready, missing, and refused naming `active`, with nothing applied

### Requirement: Two instances can share the setup, read only and off by default

An instance MAY serve its configuration file at `GET /thematiq/api/v1/setup` and another MAY pull it; both MUST be off until an administrator of that instance turns them on, and only administrators MUST reach the share page. Serving MUST need no session, MUST answer 404 while off, 403 without the right share key in `X-Thematiq-Share-Key` (compared whole, in constant time) and the file, never cached, with it; it MUST have no write route. Turning serving on MUST make a key of 32 to 128 letters, digits, `_` and `-`, and a new key MUST replace it. Pulling MUST take only an `https` address without credentials and a valid key, MUST refuse a bad key before it connects, MUST follow no redirect and stop at the configuration file's size limit, and MUST hand the file to the same checks and preview as a file uploaded by hand, applying nothing before the administrator confirms. The last pull's time and error MUST be kept. The share settings MUST never travel in a configuration file, and taking a file in MUST keep them.

#### Scenario: Both sides are off by default and keys are compared whole
- GIVEN a fresh instance
- WHEN serving and pulling are asked, a pull is tried, and keys are compared
- THEN both MUST be off with no key AND the pull MUST be refused without loading a web client AND a key with a character more or less MUST NOT match

#### Scenario: Pulling takes only an https address and a share key
- GIVEN the addresses `http://other.example.org/setup` and `https://user:pw@other.example.org/setup`, the key `not a key` and an empty address
- WHEN each is saved for pulling
- THEN each MUST be refused AND an https address with a valid key MUST be kept AND an empty key afterwards MUST keep the stored one
