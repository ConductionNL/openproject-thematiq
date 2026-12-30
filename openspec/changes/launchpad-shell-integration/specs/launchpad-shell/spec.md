## ADDED Requirements

### Requirement: An administrator makes Launchpad the start page

The admin page MUST offer a checkbox "Launchpad is the start page" (nl: "Launchpad is de startpagina") under the Nextcloud address, off by default. It MUST take effect only when a Nextcloud address is set. With it off, or without an address, the shell MUST be unchanged. The setting MUST travel in the setup bundle as `launchpad_start` and an unreadable value MUST fail the import with nothing changed.

#### Scenario: Turning it on
- GIVEN the Nextcloud address is `https://cloud.example.org`
- WHEN an administrator ticks "Launchpad is the start page" and saves
- THEN the logo in the top bar MUST link to `https://cloud.example.org/apps/launchpad/`
- AND the change log MUST record "Launchpad becomes the start page."

#### Scenario: Without an address it has no effect
- GIVEN no Nextcloud address is set and the setting is on
- WHEN any page renders
- THEN the logo MUST link to OpenProject's own home and the app switcher MUST be OpenProject's

#### Scenario: Bundle with a broken value
- GIVEN a setup file whose `launchpad_start` is the text "maybe"
- WHEN an administrator imports it
- THEN the import MUST fail with the message for `launchpad_start` and no setting MUST change

### Requirement: The bar and the app menu are Launchpad's

With Launchpad as the start page, the top bar MUST show, in order: the brand block (the token set's emblem or the generic Launchpad icon, the organisation name and "Projects" / "Projecten"), the app switcher, the person's tabs, the search, the quick add button labelled "New" / "Nieuw", the bell and the account. The app switcher MUST hold Launchpad's base apps (design.md) with OpenProject as "Projects" marked current, followed by the fleet apps Nextcloud offers the person, with the names Nextcloud gave them, the first 8 visible and the rest under "More". The plugin MUST NOT carry a fixed entry for any fleet app. The switcher MUST also hold a section "Create" (nl: "Maken") with exactly the entries core's quick add menu offers this person on this page. Every link of the bar and the app menu MUST open in the same browser tab. The modules of OpenProject MUST stay in the menu beside the page.

#### Scenario: The app menu
- GIVEN Launchpad is the start page
- WHEN a signed-in user opens the app switcher
- THEN it MUST list Launchpad, Projects, Activity, Files, Office, Photos, Teams and Mail, then "More"
- AND activating "More" MUST reveal Talk, Calendar, Contacts and Tasks, followed by the fleet apps Nextcloud offered the user
- AND a section "Create" MUST list a new project only when core's quick add offers it

#### Scenario: Same tab
- GIVEN Launchpad is the start page
- WHEN the user clicks the tab "Files" in the bar
- THEN Files in Nextcloud MUST open in the same browser tab

#### Scenario: Fleet apps come from Nextcloud
- GIVEN Launchpad is the start page and Nextcloud offered Anna `openregister` ("Register"), `dossiq` ("Zaken") and `pipelinq` ("Pipelinq")
- WHEN Anna opens "More" in the app switcher
- THEN it MUST list Register, Zaken and Pipelinq after Tasks, each linking to its path on the Nextcloud address in the same browser tab

#### Scenario: An app Nextcloud does not offer
- GIVEN Nextcloud offered Bob only `openregister`
- WHEN Bob opens "More"
- THEN Pipelinq and Zaken MUST NOT be listed

#### Scenario: No list from Nextcloud yet
- GIVEN Nextcloud never sent an offered list for Carla
- WHEN Carla opens the app switcher
- THEN it MUST list the base apps only, and nothing MUST raise

### Requirement: A person arranges their own bar

With Launchpad as the start page, a signed-in person MUST be able to drag an app from the open app switcher onto the bar to pin it at the drop place, drag a tab off the bar to remove it (OpenProject's own tab included), and drag a tab along the bar to move it; Escape MUST cancel a drag. By keyboard, Alt+P on an app or tab MUST pin or remove it and Alt with an arrow key MUST move a focused tab. The bar MUST hold at most 6 tabs; pinning a seventh MUST be refused with the message "The top bar is full: at most 6 apps. Drag one off first." Every change MUST be announced in a live region and stored for that person only. Until a person changes their bar they MUST see the administrator's row, where OpenProject always has a place. A failed save MUST restore the last saved bar and say so.

#### Scenario: Pin by dragging
- GIVEN a person whose bar shows Launchpad, Files, Mail, Calendar and Projects
- WHEN they drag "Talk" from the app switcher onto the bar between Files and Mail
- THEN the bar MUST show Launchpad, Files, Talk, Mail, Calendar, Projects
- AND after a reload it MUST still show that order
- AND another person MUST still see the administrator's row

#### Scenario: Full bar
- GIVEN a person with 6 tabs
- WHEN they press Alt+P on "Tasks" in the app switcher
- THEN the bar MUST stay as it was and the message "The top bar is full: at most 6 apps. Drag one off first." MUST be announced

#### Scenario: Move by keyboard
- GIVEN focus on the tab "Mail", place 3 of 5
- WHEN the person presses Alt+ArrowLeft
- THEN "Mail" MUST be in place 2 and "Mail: place 2 of 5." MUST be announced

#### Scenario: Cancel a drag
- GIVEN a person is dragging the tab "Files" along the bar
- WHEN they press Escape
- THEN "Files" MUST be back in its place and nothing MUST be saved

#### Scenario: Save fails
- GIVEN the save request answers 500
- WHEN a person removes "Mail" from the bar
- THEN "Mail" MUST be back and "The top bar could not be saved. It is back as it was." MUST be announced

#### Scenario: A page left open takes over a change
- GIVEN a person has OpenProject open in one browser tab and changes their pins in Nextcloud in another
- WHEN they return to the OpenProject tab
- THEN its bar MUST show the new tabs without a reload

### Requirement: The account button has the person's Nextcloud name

With Launchpad as the start page and a Nextcloud name stored for the person, the account button MUST show that name, and an avatar without a picture MUST show its initials. No other person MUST see it, and lists, comments, mails and the user record MUST keep the OpenProject name. Without a stored name the OpenProject name MUST show.

#### Scenario: Name from Nextcloud
- GIVEN OpenProject user "anna" named "A. de Vries" and Nextcloud stored the name "Anna de Vries" for her bar
- WHEN Anna opens any page
- THEN her account button MUST read "Anna de Vries" with initials "AV"
- WHEN another user opens a work package Anna commented on
- THEN the comment MUST be by "A. de Vries"
