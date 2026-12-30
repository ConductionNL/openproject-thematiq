## Context

Thematiq for Nextcloud already has an app menu with pins (at most six apps in the top bar, dragged on and off). Launchpad is the start page of the workplace. integration_openproject connects a Nextcloud user to OpenProject with an OAuth token per person. This change makes OpenProject's shell behave as one app of that workplace.

## Decisions outside the API

### The setting
- Plugin setting key `launchpad_start` (`true` or absent) in `Setting.plugin_openproject_thematiq`, written by `Store#save_launchpad_start` from a checkbox under the Nextcloud address on the admin page, with the hint text in the locales. `Shell.launchpad_start?` is true only when the key is `true` AND `Shell.nextcloud_url` is set.
- The setting travels in the setup bundle (download, share, pull) as `launchpad_start`; an unreadable value fails the import with error code `launchpad_start` and changes nothing. The change log records "Launchpad becomes the start page." / "Launchpad is no longer the start page."

### The app menu: Nextcloud's base apps fixed, fleet apps from Nextcloud

Ruben decided on 30 Dec 2026: Pipelinq stays in OpenProject's app menu, but the menu shows whichever Conduction fleet apps the Nextcloud side offers the person, not a hard-coded entry per app.

`Shell::LaunchpadMenu::ENTRIES` holds the base apps, in this order; the first 8 show, the rest under "More" (nl: "Meer") / "Fewer" (nl: "Minder"):

launchpad, projects (OpenProject itself, no Nextcloud path, links to OpenProject's project list and is marked current), nextcloud_activity, files, office, photos, teams (`/apps/circles/teams`), mail | talk (`/apps/spreed/`), calendar, contacts, tasks.

After the base apps, under "More", come the fleet apps Nextcloud offered this person (`offered`, see the API below), in the order Nextcloud sent them, with the name Nextcloud gave them in the person's language (so Dossiq reads "Cases" / "Zaken" when Nextcloud names it so). Nothing in the plugin names a fleet app: there is no fixed entry for Register, Dossiq, Pipelinq or any other. An offered app whose id is already a base app is skipped.

Without an `offered` list for the person (an older Thematiq for Nextcloud, or no sync yet) the menu holds the base apps only. Icons are filled path data in the plugin, generic (no third-party logos): `LaunchpadMenu::ICONS` maps a Nextcloud app id to its path data for the base apps and the fleet apps the plugin knows (openregister, dossiq, pipelinq, and others as they are added); any other offered app gets the generic app icon. Gina's draft #242 (a fixed Pipelinq entry) is replaced by this rule.

The "Create" section (nl: "Maken") lists what core's quick add menu offers this person on this page (new project first, then a work package of each type, then the rest such as invite), so core decides who may create what. The first 3 show, the rest behind "More". The footer says "Drag an app to the top bar to pin it, or press Alt+P." and, for administrators, links "Menu settings" to the admin page anchor `#thematiq-top-bar`.

### The bar
- Order: brand block, app switcher, tabs, then search, New (core's quick add with the label "New" / "Nieuw"), bell, account.
- Brand block: the emblem `<set id>-emblem-white.svg` when the set ships it and the bar is dark, else the set's emblem, else the generic Launchpad icon; text: `Setting.app_title` above, "Projects" in bold; it links to `<nextcloud>/apps/launchpad/` in the same tab with the screen reader suffix ", go to Launchpad".
- Tabs: Nextcloud apps link to `<nextcloud>/apps/<id>/`; "projects" links to OpenProject's project list and is always current. A module of OpenProject has no tab (it is in the menu beside the page). Tabs that do not fit wrap out of sight and become `inert`.
- Same tab: every link of the bar and the app menu carries `data-allow-external-link` and `data-thematiq-same-tab`; `assets/app_switcher.js` stops core's external-link handling from opening a new tab for them.

### The administrator's row and the person's row
- The admin row "Tiles in the top bar" holds at most 6 places with Launchpad on, offering the menu keys; OpenProject (`projects`) always gets a place in the admin row. Empty means `launchpad, files, mail, calendar, projects`.
- A person who never changed their bar sees the admin row. Once they change it (in OpenProject or through Nextcloud) their own row is used and the admin row no longer affects them; they may take OpenProject off their own bar.

### Dragging (assets/launchpad_tabs.js)
- Pointer: a press that moves 6 px is a drag. Dragging an app from the open app menu onto the bar pins it at the drop place ("Drop to pin" / "Loslaten om vast te zetten"); dragging a tab off the bar removes it ("Release to remove" / "Loslaten om te verwijderen"); dragging along the bar moves it, following the pointer. Escape cancels and puts it back. A click right after a drag is swallowed.
- Keyboard: Alt+P on an app in the menu or on a tab pins or removes it; Alt+ArrowLeft/Right moves a focused tab.
- Full bar: "The top bar is full: at most 6 apps. Drag one off first." / "De bovenbalk is vol: maximaal 6 apps. Sleep er eerst een af."
- Announcements in a `role="status"` region (inside the menu while it is open): "<app> pinned to the top bar." / "<app> vastgezet in de bovenbalk.", "<app> removed from the top bar." / "<app> uit de bovenbalk gehaald.", "<app>: place <n> of <total>." / "<app>: plek <n> van <totaal>.".
- Each change is posted to `POST /thematiq/tabs` in sequence (last change wins); a refused save restores the last saved bar and says "The top bar could not be saved. It is back as it was." / "De bovenbalk kon niet worden opgeslagen. Hij staat weer zoals hij was.".
- When the page becomes visible again (at most once a second, not during a drag) it reads `GET /thematiq/tabs` and takes the bar over when it changed elsewhere.

### The account name
`Thematiq::PersonalTabs.name_of(user)`: with Launchpad on, the stored `display_name` when present, else `user.name`. The account button shows it, and an avatar without a picture shows its initials. Only that person sees it; lists, comments, mails and the user record keep the OpenProject name.

### Storage choice
A plugin table, not a key in core's user preferences: core refuses to save preferences with an unknown key, so a key left behind after removing the plugin would block the person's own settings page. `PersonalTabs.ready?` checks the table and the `display_name` column; before the migrations everyone gets the admin row, `POST /thematiq/tabs` answers 503 and the API 404. The admin page's table state list includes `personal_tabs`.

## The shared bar API (contract with Thematiq for Nextcloud)

Contract between **openproject-thematiq** (OpenProject plugin, ConductionNL/openproject-thematiq, change
`launchpad-shell-integration`) and **thematiq** (Nextcloud app, ConductionNL/thematiq, spec `apps-menu-pins`).
Read from Gina's branches `openproject-gina` `feat/launchpad-cases-name` (commits d705178, 2626739) and
`thematiq-gina` `feature/user-name-shared-with-openproject` (`lib/Service/AppMenuSharedPins.php`).
Both sides MUST implement exactly this. Written by spec agent S1, 30 Dec 2026.

### 1. Who owns what

| Data | Owner and store | Who writes it |
|---|---|---|
| The person's bar in OpenProject (ordered app list) | OpenProject plugin, table `thematiq_personal_tabs` (`user_id` unique, FK to `users` with `ON DELETE CASCADE`; `app_keys` text, null until the person changes the bar; `display_name` string(255), null; `offered` text (JSON list of the fleet apps Nextcloud offers the person), null until Nextcloud sends one; `created_at`, `updated_at`) | The person in OpenProject (drag, `POST /thematiq/tabs`), and Nextcloud on their behalf (`POST /api/v3/thematiq_bar`) |
| The administrator's starting row of the bar | OpenProject plugin setting `top_bar_apps` (default `launchpad, files, mail, calendar, projects`) | OpenProject administrator |
| The person's pins in Nextcloud | thematiq, user value (as today, `AppMenuPins`) | The person in Nextcloud |
| What both sides last agreed on | thematiq, user value `thematiq` / `menu.pinned_shared` = JSON `{"pins": string[], "version": string, "retry": int}` | thematiq only |
| The person's display name in Nextcloud | Nextcloud user manager (source of truth). A copy for the OpenProject bar only, in `thematiq_personal_tabs.display_name` | thematiq sends it, one way. OpenProject never sends a name back |

OpenProject (the plugin) **opens no connection** to Nextcloud. Nextcloud (thematiq) is the only caller: it reads and
writes the bar in OpenProject. No secret is shared between the two apps.

### 2. Endpoint

`/api/v3/thematiq_bar`, mounted into OpenProject's own API v3 (`add_api_endpoint "API::V3::Root"`), so it gets
OpenProject's API authentication, error format and JSON handling.

### Authentication

- Any authentication OpenProject's API v3 accepts. Nextcloud MUST use the person's own OAuth token of the
  **integration_openproject** app: thematiq calls `OCA\OpenProject\Service\OpenProjectAPIService::request($userId, 'thematiq_bar', $params, $method)`
  (resolved by class name through the container, since the app may be absent). No admin token, no technical user.
- The endpoint acts only on the **current user** (the token's owner). There is no user id in the path or body.
- Not signed in (anonymous): `401` (or `403` when OpenProject's login-required setting answers so). Callers treat both as "not available".

### Availability

`404` (OpenProject's `NotFound` error) unless both:
- the plugin setting **Launchpad is the start page** (`launchpad_start: true`) is on AND a Nextcloud address is set;
- the migrations of `thematiq_personal_tabs` have run (table exists with the `display_name` column).

thematiq MUST treat 404 as "this OpenProject has no shared bar" and keep its pins local.

### GET /api/v3/thematiq_bar

`200`, `Content-Type: application/json`:

```json
{
  "_type": "ThematiqBar",
  "apps": ["launchpad", "files", "integration_openproject"],
  "known": ["launchpad", "integration_openproject", "activity", "files", "office", "photos", "circles",
            "mail", "spreed", "calendar", "contacts", "tasks", "openregister", "dossiq", "pipelinq"],
  "offered": [{"app": "openregister", "name": "Register", "path": "/apps/openregister/"},
              {"app": "dossiq", "name": "Zaken", "path": "/apps/dossiq/"},
              {"app": "pipelinq", "name": "Pipelinq", "path": "/apps/pipelinq/"}],
  "name": "Anna de Vries",
  "changedAt": "2026-12-30T14:03:11.123456Z"
}
```

| Field | Type | Meaning |
|---|---|---|
| `_type` | `"ThematiqBar"` | Fixed |
| `apps` | `string[]` or `null` | The person's bar, in order, as Nextcloud app ids. `null`: the person never changed the bar (they see the administrator's row). `[]` is a choice: an empty bar |
| `known` | `string[]` | Every app this bar can hold, as Nextcloud app ids, in menu order: the base apps, then the offered ones |
| `offered` | `object[]` or `null` | The fleet apps Nextcloud last offered this person, as stored: `{app, name, path}` each. `null` when Nextcloud never sent a list (the menu then holds the base apps only) |
| `name` | `string` or `null` | The Nextcloud name stored for this person's bar, or `null` when none was sent. The key is always present in this version; a caller MUST treat a missing key as "this OpenProject does not support names" and send none |
| `changedAt` | `string` or `null` | ISO 8601 UTC with microseconds (`iso8601(6)`) of the last change of `apps`. `null` when `apps` is `null`. Storing a name does NOT change it. It is the version thematiq compares against |

### POST /api/v3/thematiq_bar

Body `application/json`, at least one of:

| Body | Effect |
|---|---|
| `{"apps": ["files", "spreed"]}` | Replaces the person's bar. Ids not in `known` are dropped, duplicates keep the first, at most **6** stay (in order). Sets `changedAt` |
| `{"name": "Anna de Vries"}` | Stores the person's Nextcloud name for their own bar: one line (control characters and runs of whitespace become one space, trimmed), at most 255 characters. Empty after cleaning removes it (`name` becomes `null`). `changedAt` stays |
| `{"offered": [{"app": "pipelinq", "name": "Pipelinq", "path": "/apps/pipelinq/"}]}` | Replaces the fleet apps of the person's app menu. An entry is kept only when `app` matches `^[a-z0-9_]+$`, is not a base app and not a duplicate, and `path` starts with `/apps/<app>` (a path on the Nextcloud address, never a full URL); `name` is cleaned like a name, at most 64 characters, the app id when empty. At most 30 entries stay, in order. `[]` empties the list. `changedAt` stays. A tab in `apps` whose app is no longer known stays stored and is not drawn |
| more keys | Each, in the order offered, apps, name |

Answers:
- `200` with the same body as GET, after the change.
- `400` (OpenProject `BadRequest`) when `apps` is present and not an array, `name` is present and not a string, `offered` is present and not an array of objects, or none of the three is present.
- `401`/`403`/`404` as above.

POST is idempotent: the same body twice gives the same state (only `changedAt` moves when `apps` is sent).

### App ids (the plugin's menu keys and the Nextcloud ids)

| Menu key (OpenProject) | Nextcloud app id | Label EN / NL |
|---|---|---|
| `launchpad` | `launchpad` | Launchpad / Launchpad |
| `projects` | `integration_openproject` | Projects / Projecten |
| `nextcloud_activity` | `activity` | Activity / Activiteit |
| `files` | `files` | Files / Bestanden |
| `office` | `office` | Office / Office |
| `photos` | `photos` | Photos / Foto's |
| `teams` | `circles` | Teams / Teams |
| `mail` | `mail` | Mail / Mail |
| `talk` | `spreed` | Talk / Talk |
| `calendar` | `calendar` | Calendar / Agenda |
| `contacts` | `contacts` | Contacts / Contacten |
| `tasks` | `tasks` | Tasks / Taken |

The Nextcloud app id of an entry is the first path segment after `/apps/` of its Nextcloud address; OpenProject
itself is `integration_openproject` (the app that links to it). The base list above is fixed in the plugin; the fleet
apps after it are the person's `offered` list from Nextcloud. `known` is the base ids followed by the offered ids. The maximum of 6 is the same constant on both sides (`AppMenuPins::MAX` = 6,
`LaunchpadMenu::MAX_TABS` = 6).

### 3. The sync (thematiq's side; the plugin only stores)

`AppMenuSharedPins::sync($userId, $changed)` runs on a page load in Nextcloud and right after the person changes their pins.

1. **Available** only when `integration_openproject` is enabled for the user and they connected their account
   (user value `integration_openproject` / `user_name` is not empty). Otherwise nothing happens.
2. **Pause**: when OpenProject did not answer, thematiq stores `retry = now + 900 s` and skips page-load syncs until
   then. A change by the person (`$changed = true`) does not wait.
3. **Read** `GET /api/v3/thematiq_bar`. Any error, a non-array answer, or no `known` array: nothing changes.
4. **Name**: when the answer has a `name` key and the Nextcloud display name (trimmed, first 255 characters) is not
   empty and differs from it, `POST {"name": ...}`. One way only.
5. **Policy**: when the administrator locked the pins (policy of `pinned` is not free), stop here: no pins are shared.
6. **Decide** the wanted pins:
   - First time (no `pins` in the agreed value): the union of the local pins first, then the bar's `apps`, without
     duplicates, cut to 6. Nobody loses an app. An empty union: nothing to do.
   - Local pins differ from the agreed `pins`: the local pins win (also when both sides changed).
   - Else, when `changedAt` equals the agreed `version` or `apps` is `null`: nothing to do.
   - Else the bar from OpenProject, with each local pin OpenProject cannot hold (not in `known`) put back at its old
     place while there is room under 6.
7. **Store** locally when the wanted pins differ.
8. **Send** only a change made in Nextcloud: on the first sync with non-empty local pins, or when the local pins
   differ from the agreed ones, `POST {"apps": <stored pins ∩ known, in order>}`. A bar that came in from
   OpenProject is not echoed back.
9. **Remember** `{pins: <stored>, version: <changedAt of the last answer>}`.

### 4. The OpenProject page itself (plugin-internal, not for Nextcloud)

- `GET /thematiq/tabs` (session, `Cache-Control: no-store`): `{"tabs": [<menu keys>]}`, the bar as it is now. The
  bar script calls it when a page becomes visible again (at most once a second), so a page left open while the bar
  changed in Nextcloud takes the new bar over.
- `POST /thematiq/tabs` (session + `X-CSRF-Token`), body `{"tabs": [<menu keys>]}`: stores the person's bar
  (same cleaning: known keys, unique, at most 6) and answers `{"tabs": [...]}`. `400` when `tabs` is not an array,
  `503` before the migration, `404` without Launchpad as the start page.
- These use menu keys (`projects`, `talk`), not Nextcloud ids. Only `/api/v3/thematiq_bar` speaks Nextcloud ids.

### 5. Name shown in OpenProject

With Launchpad as the start page, the account button in OpenProject's bar shows `display_name` when stored, with
initials of that name on an avatar without a picture; else the OpenProject name. Only that person sees it. Lists,
comments, mails, and the user record in OpenProject keep the OpenProject name.

### 6. Risks to keep in mind

- Clock: `changedAt` is compared by string equality as a version, never ordered, so clock skew between the hosts
  does not matter.
- Both sides changed between syncs: Nextcloud wins. Accepted, documented.
- The token belongs to integration_openproject; if it expires the integration refreshes it, and a failed call
  only pauses the sync for 15 minutes.
- Removing the plugin: the table is the plugin's own (not core's user preferences, which refuse unknown keys), so
  nothing blocks a person's settings page afterwards.
