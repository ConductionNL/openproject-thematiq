## Context

These five pages are core pages drawn again in the twin's look. They read core data and write nothing of their own. They were specified in openproject-portfoliq as `portfolio-page-takeovers` (#56) and moved here on 31 Dec 2026 (Ruben): they are twin pages, need no Enterprise token, and sit inside the shell this plugin already draws.

## Which code owns which part

| Part | Owner | Why |
|---|---|---|
| Top bar, account menu, quick add (+), create dialog, Home, project menu, menu and filter pills on Notifications | openproject-thematiq (`shell-navigation`, `Shell::*`) | already built here |
| Account settings, project Activity, project Members, the Notifications list, Administration overview | openproject-thematiq (this change, `Pages::*`) | twin pages of core |
| What a role of the portfolio area allows, the Code card, register types left out of parents | openproject-portfoliq, through the extension points below | only portfoliq knows its roles, its Forgejo link and its types |

No core action is prepended by both plugins. On Notifications `shell-navigation` keeps drawing the global menu and core's filters as pills; this change replaces only the list in the page body.

## Overrides (ADR-146 Decision 9)

Each page is a module prepended to one core controller, installed from `config.to_prepare` through `install!`, which first checks `Shell::CoreGuard` (SHA-256 of the core controller and the core view it replaces; a new guard part `pages` so a tripped page leaves the rest of the shell on). The prepended action renders the plugin's view and returns; it calls `super` when the page is switched off, its guard tripped, `params[:classic]` is present, or the request is not HTML.

| Page | Core action | Guarded core files |
|---|---|---|
| Account settings | `MyController#account` | `app/controllers/my_controller.rb`, `app/views/my/account.html.erb` |
| Activity | `ActivitiesController#index` (with a project, not Atom) | `app/controllers/activities_controller.rb`, `app/views/activities/index.html.erb` |
| Members | `MembersController#index` | `app/controllers/members_controller.rb` |
| Notifications | `NotificationsController#index` (HTML, not a Turbo frame) | `app/controllers/notifications_controller.rb` |
| Administration overview | `AdminController#index` | `app/controllers/admin_controller.rb`, `app/views/admin/index.html.erb` |

Gina's code adds `before_action` callbacks through `include` on the core controllers and prepends `Notifications::Menu`; both go. The menu stays as `shell-navigation` draws it.

Setting `page_takeovers` in `OpenProject::Thematiq::Store`, on the plugin's settings page under "Pages drawn by Thematiq" (nl: "Pagina's van Thematiq"): one switch per page, all on by default.

## Profile attributes

This plugin never creates or changes custom fields (the same rule as the Way of working attribute in `project-kinds`). An administrator maps existing user attributes on the settings page: Organisation (list or text), Job title, Location, Working time, Skills (text). The mapping is stored as custom field ids in `profile_attributes`; a field is always found by its stored id, never by name. An unmapped attribute, or one the viewer may not see, is left out of every page without a gap.

## Account settings

- Profile: first name, last name, e-mail, then the mapped Job title, Location, Working time and Skills. Saved through core's `my/account` update action, so core's validation and permissions hold.
- E-mail is read only with the note "Managed by your sign-in provider" (nl: "Beheerd door je inlogdienst") when the user signs in through an identity provider (core's `identity_url` set); otherwise core's field.
- Cards with a summary and a Change link to core's page: Notifications (on or off for Mentions, Work packages assigned to me, Date alerts, News of my projects and teams, Every change in my projects, from the user's global `NotificationSetting`), Appearance and accessibility (`/my/interface`), Security (`/my/password`, `/my/access_tokens`, sessions), Language and time (`/my/locale` or core's settings page).
- Gina's copy "Comes from Keycloak" and "work items" are replaced as above.

## Activity

- Pills: Work packages, Wiki, Spent time, News, Meetings, Project details, Documents, each only when the module is on; they set core's own `event_types` parameters, so core's fetcher and permissions decide.
- Per day a card titled with the day ("Today" for today), a row per event: the kind, the title (a work package as "#123 subject"), "By <name> at <time>", and up to three changes from the journal as plain sentences (core's `render_detail(html: false)`).
- The period is core's (`from`, `to`); Previous and Next move it as core's page does. At most 60 events per page.

## Members

- Rows: the project's direct user members (`Member.where(project:, entity_id: nil)`), sorted by name, with the mapped Organisation.
- Pills: All, one per organisation with its count, Invited. Search matches every word in name and organisation. Filter and search are in the URL. Without a mapped Organisation there are no organisation pills and no organisation column.
- "What a role allows": for each role shown, the text another plugin registered for it with `Pages::Members.register_role_help(key) { |role| text_or_nil }`, else nothing; for administrators a link to core's Roles page. A block that raises is skipped and logged once.
- Edit roles, Invite a member and Add a group open core's own pages and dialogs. Shown only with `manage_members` in the project.
- Resend: POST `/projects/:project_id/members/:user_id/resend` (`Thematiq::MemberInvitesController#resend`), `before_action :find_project` and `authorize` with `manage_members`; the member must belong to that project and be invited; core's `UserInvitation.reinvite_user` sends it. Flash "A new invitation went to <name>." or "No invitation could go to <name>." Throttled per user with the plugin's `Rack::Attack` rule (ADR-146 Decision 7).

## Notifications

- The list: the person's notifications that core shows in the centre (`read_ian` not null), newest first, at most 200, honouring core's filter parameters (`filter=reason` with core's reason names, `filter=project`), plus `group_by` = day (default), project or reason.
- A row: unread marker, the actor's avatar or initials, a title from the reason ("Anke mentioned you", "Anke assigned you", "Due today", "Anke set it to in progress", "Anke commented", "Anke updated it"), the text (the comment, up to 200 characters, or the subject; for a date alert "<subject> is due on <day>"), "#<id> <subject>", the project and what it was (date alert, status, comment), and the action Reply (mention) or Open.
- Mark as read and Mark all as read call core's API (`POST /api/v3/notifications/:id/read_ian`, `POST /api/v3/notifications/read_ian`), so no controller of the plugin's own.
- Gina's empty "From Nextcloud" groups (files, calendar, talk) are not drawn: nothing fills them.

## Administration overview

- Cards, each only with its lines that exist on this instance: Users and permissions (active users and open invitations, groups, roles), Work packages (types, statuses, workflows), Authentication (sign-in providers by name or "Passwords", session limit), File storages (the first Nextcloud host or "Not connected", project folders), Design (the active design system, for administrators and holders of `manage_design`), Plugins (every installed plugin from core's plugin registry with its version).
- Cards of other plugins: `Pages::AdminOverview.register_card(key, permission:, position:) { |user| card_or_nil }`. The card shows only to administrators and holders of the given global permission; a block that returns nil adds nothing, one that raises is skipped and logged once. openproject-portfoliq registers Code (Forgejo host and repositories, when `portfolio-delivery` is configured) and its own global permission lines.
- Under the cards: the five latest changes administrators and people with global roles made to projects ("<who> changed <project> at <time>").
- An administrator sees every card. Someone else who reaches `admin#index` sees only the lines their global permissions cover (`manage_user`, `create_user` for users; `manage_placeholder_user` for placeholders; `manage_design` for Design; the permissions registered cards name); with none, core's page renders.

## Create dialog

Gina's second dialog (`NewWorkItemsController`) did three things `Shell::CreateDialogFields` does not yet do; they are added there, and openproject-portfoliq removes her dialog (openproject-portfoliq#89):

- Parent candidates: the work packages of the project and its ancestors the person may see, newest first, searchable by #id and subject.
- `Shell::CreateDialogFields.register_parent_filter(key) { |types| types_to_leave_out }`: another plugin leaves types out of the parent candidates. openproject-portfoliq leaves out its register types (Risk, Issue, Decision, Change request, Impediment, Retrospective action, Service request), found by its own setup keys, never by name.
- Assignee preselected as the person when they may be assigned in the project; otherwise empty.

## Gina's code

In ConductionNL/openproject-portfoliq (planniq names until its #54): `lib/open_project/planniq/account_page.rb`, `activity_page.rb`, `members_page.rb`, `notifications_page.rb`, `admin_overview.rb`, `new_work_item_hooks.rb`; `app/controllers/planniq/member_invites_controller.rb`, `notifications_controller.rb`, `new_work_items_controller.rb`; views `app/views/planniq/account/`, `activity/`, `members/`, `notifications/`, `admin/overview.html.erb`, `new_work_items/`; routes `members/:user_id/resend`, `notifications/:id/read`, `new_work_item`, `new_work_item/options`; locale keys `planniq.account`, `planniq.activity`, `planniq.members`, `planniq.notifications`, `planniq.admin.overview`, `planniq.new_work_item`.

Start from her code, under this plugin's names (`OpenProject::Thematiq::Pages`, `thematiq.pages.*` locale keys). To change against it: guarded prepends instead of `include`d callbacks; no `Notifications::Menu` prepend and no notifications controller of its own; user attributes by mapped id instead of created by name; the Code card and the role texts through the extension points instead of reading portfoliq; the Plugins card from core's registry instead of a fixed list.

`new_work_item_hooks.rb` also renders three partials that are not in this change and stay in openproject-portfoliq: `new_projects/global` (the New project dialog), `work_item_pane/pane` and `project_icons/icons`.

## Storage

No tables. Two plugin settings in the Store: `page_takeovers` and `profile_attributes`.
