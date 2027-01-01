# Monitoring

## Purpose

An operator and an administrator can ask whether the plugin works and, when it does not, what is wrong: through a health report on the plugin's admin pages and, when the operator turns it on, a metrics endpoint for a Prometheus scraper. Reverse-specced from the shipped code (`OpenProject::Thematiq::Health`, `OpenProject::Thematiq::Metrics`, `Thematiq::MetricsController`, `Thematiq::AdminController#health`) for story #228.

## Requirements

### Requirement: The health report names every problem

`Health.report` MUST answer `status` `ok` when it finds no problem and `degraded` otherwise, and MUST list each problem it found under `problems`: `catalogue_unusable` when the catalogue cannot be read, `catalogue_skipped` when catalogue sets were skipped, `active_rejected` when values of the design system in use were refused, `table_missing:<name>` for each plugin table whose migration has not run, `core_changed` when a core file the shell leans on changed, and `environment_unknown` when `THEMATIQ_DESIGN_SYSTEM` names a design system that does not exist. The report MUST carry the plugin version, the catalogue counts, the design system in use and whether it comes from the environment, the number of custom design systems, the table states and the changed core files, and MUST hold no value an administrator typed other than the id and name of the design system in use.

#### Scenario: A healthy report
- GIVEN a readable catalogue, a design system in use with no refused values, every table migrated and no changed core file
- WHEN the health report is made
- THEN `status` MUST be `ok` AND `problems` MUST be empty

#### Scenario: A degraded report names each problem
- GIVEN a missing `uploads` table, a changed core file and `THEMATIQ_DESIGN_SYSTEM` naming a design system that does not exist
- WHEN the health report is made
- THEN `status` MUST be `degraded` AND `problems` MUST be `table_missing:uploads`, `core_changed` and `environment_unknown`

### Requirement: Administrators read the health report as JSON

`GET /admin/thematiq/health` MUST answer the health report as JSON to an administrator, with status 200 when the report is `ok` and 503 when it is `degraded`, so a probe needs nothing but the status. A person who is not an administrator MUST NOT get the report.

#### Scenario: An administrator asks for the health report
- GIVEN a signed-in administrator
- WHEN they open `/admin/thematiq/health`
- THEN the answer MUST be JSON with a `status` field AND its HTTP status MUST be 200 for `ok` or 503 for `degraded`

### Requirement: The metrics endpoint is off unless the operator turns it on

`GET /thematiq/metrics` MUST answer 404 with an empty body while `THEMATIQ_METRICS_TOKEN` is unset or shorter than 24 characters. With a token of at least 24 characters it MUST answer 401 unless the request sends `Authorization: Bearer <token>`, compared in constant time, and MUST need no session. Every answer MUST carry `Cache-Control: no-store`. When making the answer fails, the endpoint MUST answer 503 with an empty body and log the error.

#### Scenario: No token means no endpoint
- GIVEN `THEMATIQ_METRICS_TOKEN` is unset, or shorter than 24 characters
- WHEN a scraper requests `/thematiq/metrics`
- THEN the answer MUST be 404

#### Scenario: A request without the token is refused
- GIVEN `THEMATIQ_METRICS_TOKEN` is set to a value of at least 24 characters
- WHEN a scraper requests `/thematiq/metrics` without that bearer token
- THEN the answer MUST be 401

### Requirement: The metrics are gauges in Prometheus' text format

With the right bearer token the endpoint MUST answer 200 with `Content-Type: text/plain; version=0.0.4; charset=utf-8` and one gauge per number, each with a `# HELP` and a `# TYPE ... gauge` line and the prefix `thematiq_`: `info` (labels `version`, `active`, `from_environment`), `up` (1 when the health report is `ok`, else 0), `problems`, `catalogue_sets`, `custom_design_systems`, `active_rejected_values`, `scopes`, `changes` and `core_files_changed`. A label value MUST be escaped so that a backslash, a newline or a double quote cannot break the format.

#### Scenario: The text format
- GIVEN a healthy report, 2 scopes and 7 rows in the history
- WHEN the metrics text is made
- THEN it MUST contain `thematiq_up 1` under a `# TYPE thematiq_up gauge` line AND `thematiq_scopes 2` AND `thematiq_changes 7` AND every line MUST be a `# HELP`, a `# TYPE` or a `thematiq_` sample line

#### Scenario: A label cannot break the format
- GIVEN a label value that contains a double quote and a newline
- WHEN it is written into a metric line
- THEN the quote MUST be written as `\"` AND the newline as `\n`, so the line stays one line
