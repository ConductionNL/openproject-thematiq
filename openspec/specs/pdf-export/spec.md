# PDF exports in the house style

## Purpose

PDF exports of work packages, lists and projects carry the house style of what is exported: the logo, the cover picture, the footer picture, the fonts and the cover text colour of its design system. OpenProject reads these from the Enterprise design record in four core files with no extension point, so the plugin prepends small readers to them, only when those files are the ones it was written against. Reverse-specced from the shipped code (`OpenProject::Thematiq::PDFExport`, `PDFExport::Patches`, the `pdf_export` part of `Shell::CoreGuard`) for story #228.

## Requirements

### Requirement: An export takes the PDF files and cover colour of its design system

An export MUST take its logo, cover picture and footer picture from the uploads of their own kind of the design system of what is exported, the newest file of a kind winning, and only files of that design system. A design system without PDF files, and every catalogue design system, MUST leave everything to OpenProject. The four font cuts MUST fall back as OpenProject does (bold and italic to regular, bold italic to bold or italic); without a regular cut the fonts MUST stay OpenProject's. The cover text colour MUST be the role `pdf-cover-text` written as a Prawn colour; a colour Prawn cannot take (a see-through one, a name) MUST be left to OpenProject. The role MUST travel with the design system and MUST have no dark value.

#### Scenario: Each picture comes from its own kind and the fonts fall back as core does
- GIVEN a custom design system with an export logo, cover and footer, two logos, and the regular, bold and italic cuts
- WHEN an export's styling is made
- THEN each picture MUST come from its own kind AND the newer logo MUST win AND bold italic MUST fall back to bold AND with no regular cut the fonts MUST stay OpenProject's

#### Scenario: The cover colour is a Prawn colour or left to core
- GIVEN the cover colours `#1a2b3c`, `#fc0`, `rgb(10, 20, 30)`, `rgba(10, 20, 30, 0.5)`, `teal` and `#1a2b3c; } x`
- WHEN each is written for Prawn
- THEN the first three MUST be `1A2B3C`, `FFCC00` and `0A141E` AND the rest MUST be left to OpenProject

### Requirement: The design system is the one of the exported project

The design system of an export MUST be the one of the project of what is exported: a work package, a query's project or the project itself. An export without a project MUST have the instance's design system.

#### Scenario: The project comes from what is exported
- GIVEN a work package, a list and a project of `demo`, a list without a project, and an unrelated object
- WHEN the project of each export is asked
- THEN the first three MUST give `demo` AND the others none

### Requirement: Files for Prawn are written once, privately, and only when they match

A file handed to Prawn MUST be written once, under its checksum with the extension Prawn reads its type from, in a folder only the plugin may read and write, as binary bytes whatever encoding is set. Bytes that do not match the stored record MUST give no file and leave nothing behind, a file changed on disk MUST be written again, a folder others may write to MUST NOT be used, and something that is not a stored record MUST give no file.

#### Scenario: A file is written once under its checksum
- GIVEN a stored PNG logo
- WHEN its file is asked twice
- THEN it MUST be written once under its checksum with `.png`, in a folder of mode 700 as a file of mode 600 AND wrong bytes, a writable folder and the text `../../etc/passwd` MUST give no file

### Requirement: The readers are installed only on the core files they were written for

The four core exporter files MUST be one part of the core guard. When one of them differs from the checksum the plugin was written against, the PDF readers MUST NOT be installed, the log MUST name the file, and only that part MUST switch off.

#### Scenario: A changed exporter file switches only this part off
- GIVEN a core whose PDF view file differs
- WHEN the readers would be installed
- THEN they MUST NOT be installed AND the log MUST name `view.rb` AND the other parts MUST only see their own files
