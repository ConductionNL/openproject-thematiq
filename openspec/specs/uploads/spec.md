# Uploads

## Purpose

An administrator can upload logos, icons, a sign-in background, fonts and the pictures and fonts of PDF exports for a custom design system. The plugin decides what a file is by its content, rebuilds SVG files from an allow-list, and serves every file from one public address that cannot reach anything else. Reverse-specced from the shipped code (`OpenProject::Thematiq::Uploads` with `Inspector`, `Svg`, `Record`, `FontFace` and `Response`, and `Thematiq::FilesController`) for story #228., and how uploads reach the page (`Assets`, `Shell::Logo`, the page head and `Transfer`'s note on what an export leaves behind).

## Requirements

### Requirement: Each kind takes only what it can use, judged by the content

The plugin MUST offer fourteen kinds: `logo`, `logo_inverse`, `logo_mobile`, `favicon`, `touch_icon`, `login_background`, `font`, `export_logo`, `export_cover`, `export_footer` and the four `export_font_*` cuts. Every kind MUST be one file per design system, except `font`, of which a design system MAY hold up to twelve. Each kind MUST have a size cap between 64 KB and 2 MB, counted in units of 1024 bytes, and a list of formats; the PDF kinds MUST take only PNG and JPEG pictures and TrueType fonts, and an interlaced PNG MUST be refused for a PDF kind only. The format MUST be decided from the content, never from a name or a declared type, and the whole file MUST be checked: a file that starts like a known format and is not whole, or carries anything after its end, MUST be refused as `broken`. A picture's declared size MUST be read without decoding it and checked against the kind's smallest side and largest width and height, a picture too wide or too tall counting as `too_wide`. Every refusal MUST name its code (`empty`, `unknown_type`, `wrong_type`, `broken`, `too_large`, `too_small`, `too_wide`, `interlaced`), and an unknown kind MUST be refused.

#### Scenario: A file is recognised by its content and checked whole
- GIVEN whole PNG, JPEG, WebP, ICO, SVG and font files, and files that borrow only a first line from one of them
- WHEN each is uploaded for a kind that takes it
- THEN the whole files MUST be recognised with their size AND every borrowed first line MUST be refused as `broken`

#### Scenario: A known type in the wrong kind is refused
- GIVEN a WOFF2 font and an ICO file for a logo, a PNG for a font, a JPEG for a touch icon and an SVG for a PDF logo
- WHEN each is uploaded
- THEN each MUST be refused as `wrong_type`

#### Scenario: Limits refuse without decoding
- GIVEN a file one byte over a kind's cap, an empty file, a picture smaller than its kind allows, and a picture of under 200 bytes that declares 65,000 by 65,000 pixels
- WHEN each is uploaded
- THEN they MUST be refused as `too_large`, `empty`, `too_small` and `too_wide` AND a picture exactly at the limit MUST be accepted

### Requirement: An SVG upload is rebuilt from an allow-list

An SVG file MUST be parsed and written anew from allowed elements and attributes only, every name and value written by the plugin and escaped, so nothing of the upload is copied through as text. Scripts, `foreignObject`, links, animation, event handlers, references that leave the file, `javascript:` addresses however spelled, CSS that reaches outside and embedded data that is not a picture by its own bytes MUST be removed. A file that declares entities, draws itself many times over, is nested deeper than 40 levels or is not SVG MUST be refused whole, with `svg_declares`, `svg_too_complex` or `svg_not_svg`. Rebuilding a rebuilt file MUST change nothing, and a clean logo MUST keep its drawing.

#### Scenario: A clean logo keeps its drawing
- GIVEN a clean SVG logo
- WHEN it is rebuilt, and rebuilt again
- THEN it MUST keep its drawing AND the second rebuild MUST change nothing

#### Scenario: A hostile file loses its payload or is refused
- GIVEN SVG files with a script, an event handler, a `foreignObject`, an outside reference, a `javascript:` address, an animation that sets a reference, an entity declaration and a drawing that uses itself many times over
- WHEN each is rebuilt
- THEN each MUST come out without its payload or be refused whole

### Requirement: A file is served from one address that reaches nothing else

Every stored file MUST be served at `/thematiq/files/<token>` (after the relative root), where the token is 64 lowercase hex characters from the system's random source; nothing else MUST count as a token, and the address with a slash after the token MUST answer 404. The token MUST be looked up as a value, never used in a path. A stored row whose kind, format, checksum or font face does not hold together MUST NOT be served. The answer MUST be readable without a session and MUST carry the content type decided at upload, `nosniff`, a content security policy of `default-src 'none'` with `sandbox` and no script, an inline disposition with a file name fixed by kind and format, a year-long immutable cache and the checksum as ETag; a browser that sends that ETag MUST get 304. A database that fails MUST answer 503.

#### Scenario: Only a token reaches a file
- GIVEN the text `../../etc/passwd`, a token in upper case, a token with a slash or a newline after it and a token of 63 characters
- WHEN each is used as a file's address
- THEN none MUST count as a token AND a real token MUST give `/thematiq/files/<token>`

#### Scenario: Every answer carries the locks
- GIVEN a stored SVG logo and a stored font
- WHEN the public endpoint answers for them
- THEN both MUST carry the same headers AND the logo's MUST be `image/svg+xml`, `nosniff`, a policy of `default-src 'none'` with `sandbox`, `inline; filename="logo.svg"` and its checksum as ETag AND the same ETag sent back MUST count as fresh

### Requirement: An uploaded font is served under a clean family, weight and style

An uploaded font MUST carry a family of at most 60 letters, digits, spaces, dots, dashes and underscores, a weight of 100 to 900 in hundreds or the range `100 900`, and the style `normal` or `italic`; anything else MUST be refused with `font_family_invalid`, `font_weight_invalid` or `font_style_invalid`. Each font MUST give one `@font-face` rule with `font-display: swap` pointing at its public address. A family whose licence reserves it for an entitled organisation, such as Marianne, MUST be refused with `font_not_entitled` unless the uploader confirms the entitlement.

#### Scenario: A font gives one rule with swap and hostile names are refused
- GIVEN a WOFF2 font of the family `House Sans`, weight 400, style normal, and families such as `x'; } body { display:none`, `</style>` and `url(x)`
- WHEN the font face is made and the families are cleaned
- THEN the font MUST give one `@font-face` rule with swap and its address AND every hostile family MUST be refused with `font_family_invalid`

### Requirement: Only a custom design system has uploads, and a failing source means none

Uploads MUST be read only for a custom design system, whose id no catalogue design system can have, and only records of that design system that hold together MUST count. A source that fails or answers anything else MUST give no uploads, and the page MUST then be drawn as if nothing was uploaded.

#### Scenario: Uploads come from the source for a custom design system only
- GIVEN a source with one logo for the custom design system
- WHEN the uploads of the custom design system and of `zuiddrecht` are read, and then with a source that raises or answers nonsense
- THEN the custom design system MUST have one upload AND `zuiddrecht` none AND the source MUST be asked only for the custom one AND the failing or nonsense source MUST give none with the bundled logo kept

### Requirement: An uploaded logo, icon and background win over the bundled ones

An uploaded logo MUST win over the bundled logo as a whole, the variant for the coloured bar first; once a logo is uploaded only uploads MUST count, so a variant that was not uploaded falls back to OpenProject's own. An uploaded mobile logo MUST get a rule for the element narrow screens show; without one, a bundled emblem MUST be the mark. An uploaded favicon and touch icon MUST become link attributes with the type and size read from the file (`any` for SVG). An uploaded sign-in background MUST give one rule for the sign-in pages only.

#### Scenario: An uploaded logo wins and the bar's variant comes first
- GIVEN a custom design system based on `zuiddrecht`, with an uploaded logo, and then with an uploaded logo for dark backgrounds too
- WHEN the logo address is asked
- THEN it MUST be the upload's address after the relative root AND with both uploads the one for dark backgrounds MUST come first AND with only that one the light variant MUST be nil

#### Scenario: The icons become link attributes
- GIVEN an uploaded PNG favicon of 32 by 32 and a touch icon of 180 by 180
- WHEN the page head's links are made
- THEN they MUST be an `icon` and an `apple-touch-icon` link with type `image/png` and sizes `32x32` and `180x180` AND a catalogue design system MUST give none

### Requirement: Uploaded fonts reach every design system whose stack names them

Uploaded fonts MUST give one plain `@font-face` rule each, with swap. A family that was uploaded MUST NOT also be loaded from the bundled files. A font uploaded to the organisation's library MUST reach every design system whose font stack names its family, and a design system's own upload of a family MUST win over the library's.

#### Scenario: A library font reaches a design system and its own upload wins
- GIVEN a library with `House Sans` and `Other`, and a design system whose stack names `House Sans`
- WHEN its font rules are made, and then with its own upload of `House Sans`
- THEN only the library's `House Sans` MUST be loaded AND with its own upload only that one MUST be loaded

#### Scenario: An uploaded family replaces the bundled files
- GIVEN a custom design system based on `groningen`, whose bundled font is Fira Sans, with an uploaded Fira Sans
- WHEN its font rules are made
- THEN no bundled Fira Sans file MUST be loaded AND Fira Sans MUST have one rule

### Requirement: An export names the kinds of upload it leaves behind

An exported design system MUST hold no uploaded file and no token, and MUST name the kinds it leaves behind with a note, so the person importing it knows what to upload again. An export without uploads MUST have no note. Reading the note MUST keep only known kinds, and a note that is not an object MUST make the import refused with `uploads_invalid`.

#### Scenario: An export names what it leaves behind
- GIVEN a custom design system with two fonts and a logo uploaded
- WHEN it is exported and the export is read back, also with a note that names unknown kinds
- THEN the export MUST name `logo` and `font`, hold no token, and import with the same tokens AND the unknown kinds MUST be left out
