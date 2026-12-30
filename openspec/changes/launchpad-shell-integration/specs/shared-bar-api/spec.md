## ADDED Requirements

### Requirement: The person's bar is available in OpenProject's API v3

OpenProject MUST serve `GET` and `POST /api/v3/thematiq_bar` inside its API v3, acting only on the authenticated user, with any authentication API v3 accepts (Thematiq for Nextcloud uses the person's integration_openproject OAuth token). It MUST answer 401 or 403 without a signed-in user and 404 unless Launchpad is the start page and the table `thematiq_personal_tabs` is migrated. The answer MUST be `{"_type": "ThematiqBar", "apps": string[]|null, "known": string[], "offered": object[]|null, "name": string|null, "changedAt": string|null}` as defined in design.md, with apps named by their Nextcloud app ids (`integration_openproject` for OpenProject). The plugin MUST NOT open any connection to Nextcloud.

#### Scenario: A person who never changed the bar
- GIVEN Launchpad is the start page and person "anna" never changed her bar
- WHEN Nextcloud calls `GET /api/v3/thematiq_bar` with Anna's token
- THEN the answer MUST be 200 with `apps` null, `changedAt` null, `name` null, `offered` null and `known` holding the 12 base ids of design.md in menu order

#### Scenario: Replace the apps
- GIVEN Launchpad is the start page
- WHEN Nextcloud posts `{"apps": ["files", "spreed", "files", "deck", "integration_openproject", "mail", "calendar", "tasks", "contacts"]}` for Anna
- THEN the answer MUST be 200 with `apps` `["files", "spreed", "integration_openproject", "mail", "calendar", "tasks"]`
- AND `changedAt` MUST be an ISO 8601 UTC time with microseconds
- AND Anna's bar in OpenProject MUST show Files, Talk, Projects, Mail, Calendar, Tasks

#### Scenario: Nextcloud offers the fleet apps
- GIVEN Launchpad is the start page
- WHEN Nextcloud posts `{"offered": [{"app": "pipelinq", "name": "Pipelinq", "path": "/apps/pipelinq/"}, {"app": "files", "name": "Files", "path": "/apps/files/"}, {"app": "evil", "name": "X", "path": "https://evil.example/"}]}` for Anna
- THEN `offered` MUST hold only the Pipelinq entry, `known` MUST end with `pipelinq`, and `changedAt` MUST be unchanged
- AND Anna MUST be able to pin `pipelinq` with a following `{"apps": ["pipelinq"]}`

#### Scenario: An empty bar is a choice
- WHEN Nextcloud posts `{"apps": []}` for Anna
- THEN `apps` MUST be `[]` and her bar MUST show no tabs

#### Scenario: Store the name
- WHEN Nextcloud posts `{"name": "  Anna\nde   Vries "}` for Anna
- THEN `name` MUST be "Anna de Vries" and `changedAt` MUST be unchanged
- WHEN Nextcloud posts `{"name": ""}`
- THEN `name` MUST be null

#### Scenario: Bad requests
- WHEN Nextcloud posts `{"apps": "files"}`, `{"name": 5}` or `{}`
- THEN the answer MUST be 400 in API v3's error format and nothing MUST change

#### Scenario: Not available
- GIVEN Launchpad is not the start page
- WHEN Nextcloud calls `GET /api/v3/thematiq_bar` with a valid token
- THEN the answer MUST be 404

#### Scenario: Only one's own bar
- GIVEN Anna's token
- WHEN Nextcloud posts apps
- THEN only Anna's row MUST change; no request field MUST select another user

### Requirement: The page's own bar endpoint

`GET /thematiq/tabs` MUST answer the signed-in person's current tabs as menu keys with `Cache-Control: no-store`. `POST /thematiq/tabs` with a CSRF token and `{"tabs": [...]}` MUST store the cleaned list (known keys, each once, at most 6) and answer it; it MUST answer 400 when `tabs` is not a list, 503 before the migration and 404 without Launchpad as the start page. Both MUST require a signed-in user.

#### Scenario: Save from the page
- GIVEN Anna is signed in and Launchpad is the start page
- WHEN the page posts `{"tabs": ["files", "talk", "unknown", "projects"]}`
- THEN the answer MUST be `{"tabs": ["files", "talk", "projects"]}`
- AND `GET /api/v3/thematiq_bar` for Anna MUST then give `apps` `["files", "spreed", "integration_openproject"]`

### Requirement: Rows follow the user

Each person MUST have at most one row in `thematiq_personal_tabs`. Deleting the user MUST delete the row. Removing the plugin MUST NOT leave keys in core's user preferences.

#### Scenario: User deleted
- GIVEN Anna has a row
- WHEN an administrator deletes Anna
- THEN her row MUST be gone
