# Gallery and the shared appearance link

## Purpose

The plugin's only ways to reach past its own instance, both off until an administrator turns them on: a gallery of thematiq's design systems with a notice when thematiq publishes a newer catalogue, and a link another product, such as Nextcloud with thematiq, can send a person to so their light or dark choice matches. Reverse-specced from the shipped code (`OpenProject::Thematiq::Gallery`, `Gallery::Client`, `Store#gallery_enabled?`, `#save_gallery_settings`, `#gallery_notice`, `#record_gallery_status`, `#dismiss_gallery_notice`, `#appearance_link_enabled?`, `#save_appearance_link`, `Thematiq::AppearanceController`, `AdminController#update_gallery`) for story #228. Pulling the setup of another instance, which uses the same client, is in openspec/specs/transfer/spec.md.

## Requirements

### Requirement: The gallery reads one https address, only when turned on

The gallery MUST be off until an administrator turns it on, and while off no connection MUST be opened and no web client loaded. It MUST read only one `https` address the administrator can see and change, without credentials and of at most 500 characters, defaulting to thematiq's; any other address MUST be refused. The client MUST use short timeouts, follow no redirect and read at most a set number of bytes. The answer MUST be read by the catalogue's own loader, which checks every value, and MUST be refused when it is not a catalogue; the gallery MUST list the design systems that are new or changed compared with the plugin's own catalogue.

#### Scenario: Off by default and only https addresses
- GIVEN a fresh instance, and the addresses `http://example.org/c.json`, `https://user:pw@example.org/c.json`, `javascript:alert(1)` and `file:///etc/passwd`
- WHEN the gallery is asked while off, and each address is saved and fetched
- THEN nothing MUST be opened while off AND every address MUST be refused AND an empty address MUST fall back to thematiq's

#### Scenario: The answer is read by the catalogue's own loader
- GIVEN a newer catalogue with a new design system and a changed `zuiddrecht`, an HTML page and an empty catalogue
- WHEN each is read
- THEN the gallery MUST list the new one and `zuiddrecht` AND the other two MUST be refused

### Requirement: A newer catalogue shows a notice until it is dismissed

With the gallery on, the plugin MUST check at most once a day whether thematiq published a newer catalogue, and MUST show a notice with the number of new design systems until the administrator dismisses it. A catalogue the plugin already has MUST show no notice.

#### Scenario: The notice until dismissed
- GIVEN the gallery on and a check that found three new design systems in a newer catalogue
- WHEN the notice is asked, dismissed, and a later check finds the plugin's own catalogue
- THEN it MUST show three AND be gone after the dismissal AND stay gone for the plugin's own catalogue AND a check MUST be due only once a day

### Requirement: The shared appearance link is off by default and sets only that person's choice

An administrator MAY turn on `GET /thematiq/appearance?mode=light|dark|system&return_to=...`; until then it MUST do nothing. It MUST change only the signed-in person's own light or dark choice and MUST open no connection to the other product. It MUST send the person back only to a path on this OpenProject or an address under the Nextcloud address the administrator gave, else home.

#### Scenario: The appearance link is off by default
- GIVEN a fresh instance
- WHEN the link is asked, and then turned on
- THEN it MUST be off at first AND on afterwards
