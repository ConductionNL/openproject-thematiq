# Read endpoints

Other apps on the same OpenProject, and other products, can read the plugin's design systems. Only the bar of a person, at the end, can be written.

## For anyone signed in

No administrator rights are needed. A request without a session gets 401 for JSON, or the sign-in page.

| Endpoint | Answer |
|---|---|
| `GET /thematiq/api/v1/sets` | Every design system, custom ones first: `id`, `name`, `custom`, `active`, `primary`, `dark` |
| `GET /thematiq/api/v1/sets/<id>` | One design system in the set shape, as an export holds it ([catalogue.md](catalogue.md)) |
| `GET /thematiq/api/v1/sets/<id>/stylesheet.css` | The plugin's whole style sheet for that design system: the variable layer, the static layers and its fonts |
| `GET /thematiq/api/v1/sets/<id>/manifest` | The style sheets a page needs to wear that design system, in cascade order, and which of the plugin's style tags each replaces |
| `GET /thematiq/api/v1/icons` | The icon library: each set with its `licence`, `source`, `count` and `names`, and the `url_template` of an icon: `/thematiq/icons/{set}/{name}.svg`. The icons themselves are static files anyone may load |
| `GET /thematiq/api/v1/own-tokens` | The organisation's own tokens: `name`, `css_name` (`--thematiq-org-<name>`), `kind`, `value`, `dark` |
| `GET /thematiq/api/v1/deprecations` | Every deprecated token: `severity`, `replacement`, `removal`, `due`, and the CSS names |
| `GET /thematiq/api/v1/contrast?foreground=<colour>&background=<colour>` | The contrast of two colours as the plugin measures it: `ratio`, and a `verdict` of `pass` (4.5 to 1), `large_text_only` (3 to 1), `fail` or `unknown` |

An unknown id answers 404.

## Without a session: thematiq's shell-tokens

`GET /thematiq/api/shell-tokens` answers the design system in use in the shape thematiq answers at `/apps/thematiq/api/shell-tokens`: `version` 1, `id`, `name`, `revision`, the eighteen roles in `tokens` and the logo as absolute `url` and `inverse_url`, or `null`. A product that reads one reads the other. It needs no session, like thematiq's: the values are what every visitor of the sign-in page already gets as CSS. It is cached for a minute. A trial or a project's own design system is never answered.

## With a share key: the setup for one other instance

`GET /thematiq/api/v1/setup` answers the configuration file, the same file **Download the setup** gives, to another instance that pulls it (**Share the setup**, gov-federated-share). It is off until an administrator turns on **Serve this setup**, and it only reads. The caller sends the share key in the `X-Thematiq-Share-Key` header; it needs no session.

| Answer | When |
|---|---|
| 404 | Serving is off. The address answers as if it did not exist. |
| 403 | Serving is on, and the key is missing or wrong. |
| 200 | The key is right: the file as JSON, with `Cache-Control: no-store`. |

The share key and the pull settings are never part of the file. **Make a new key** stops the old one at once.

## The bar of a person, shared with Nextcloud

With Launchpad as the start page, `/api/v3/thematiq_bar` in OpenProject's own API holds the apps in the bar of the person who asks. Thematiq for Nextcloud uses it, with the token the person gave the OpenProject integration, to keep its pins and this bar the same. The plugin itself opens no connection.

| Request | Answer |
|---|---|
| `GET` | `apps`: the apps in order, or `null` when the person never changed the bar. `known`: the apps this bar can hold. `changedAt`: when the bar last changed. `name`: the name this person has in Nextcloud, or `null` |
| `POST` with `{"apps": [...]}` | The same, after replacing the apps. A name that is not in `known` is dropped, and at most six stay |
| `POST` with `{"name": "Anna"}` | The same, after storing the name this person has in Nextcloud. Their own bar shows it, with its initials. An empty name removes it. Nobody else sees it, and the user in OpenProject keeps their name |

Apps have the names of Nextcloud: `files`, `spreed`, and `integration_openproject` for OpenProject itself. Without a sign-in the answer is 401 or 403, and without Launchpad as the start page 404.
