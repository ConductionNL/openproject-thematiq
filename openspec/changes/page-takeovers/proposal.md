## Why

Gina drew five of OpenProject's own pages again for the twin: account settings (OpAccount), a project's activity (OpProjectActivity), a project's members (OpMembers), notifications (OpNotifications) and the administration overview (OpAdmin). She built them in her planniq plugin, now ConductionNL/openproject-portfoliq, and S6 specified them there as `portfolio-page-takeovers` (openproject-portfoliq#56).

Ruben decided on 31 Dec 2026 that these pages belong here: they are twin pages of core, not portfolio features, they need no Enterprise token, and openproject-thematiq already owns the shell around them (top bar, account menu, project menu, the menu on Notifications, the create dialog). This change moves that specification here. openproject-portfoliq removes its copy of the code once these stories are built, and registers what only it knows through the extension points below.

## What Changes

- **Account settings** (`/my/account`): one page with Profile (first name, last name, e-mail, and the user attributes an administrator mapped for Job title, Location, Working time and Skills), and cards for Notifications, Appearance and accessibility, Security, and Language and time that summarise core's settings and link to core's pages for them. The profile saves through core's own form action.
- **A project's Activity**: pills that choose what shows (Work packages, Wiki, Spent time, News, Meetings, Project details, Documents) and per day a card with a row per event and up to three of its changes as sentences. The events are core's, from core's activity fetcher.
- **A project's Members**: pills per organisation (a mapped user attribute) and Invited, a search on name and organisation, a table with name, organisation, roles, state (active or invited) and member since, "What a role allows", and for whoever may manage members: Edit roles (core's page), Invite a member, Add a group (core's dialogs), and Resend for an open invitation.
- **Notifications**: core's list drawn as OpNotifications draws it: one list by day (or by project, or by reason), each row with who did what, the text, the work package by #id and subject, and an action (Reply for a mention, Open otherwise). The menu and the filter pills stay as `shell-navigation` draws them. Marking read uses core's API.
- **Administration overview** (`/admin`): a card per area with what is set up there, each line a link to its page: Users and permissions, Work packages, Authentication, File storages, Design, Plugins, and the cards other plugins register. Someone with only some global administration rights sees only the cards and lines of those.
- **Two extension points** for other plugins, in the style of the Home block registry (#217): `Pages::AdminOverview.register_card` (openproject-portfoliq adds Code for `portfolio-delivery`) and `Pages::Members.register_role_help` (openproject-portfoliq adds the texts of its standard roles). openproject-thematiq reads no data of other plugins.
- **The create dialog** (`Shell::CreateDialogFields`) learns what Gina's second dialog did: parent candidates from the project and its ancestors, the person preselected as assignee when they may be assigned, and a filter hook through which another plugin leaves types out of the parent candidates (openproject-portfoliq leaves out its register types).
- Every page is a guarded `Module#prepend` on one core controller action, its files in `Shell::CoreGuard`. With a guard tripped, with the page switched off, or with `?classic=1`, core's page renders. An administrator switches each page off on the plugin's settings page.

## Enterprise features needed

None. Every page works on Community. Core's own Enterprise features on these pages (for example group sharing) stay as core draws them.

## Impact

- Code: `OpenProject::Thematiq::Pages::AccountPage`, `ActivityPage`, `MembersPage`, `NotificationsPage`, `AdminOverview`, each with an `install!` behind `Shell::CoreGuard`; `Thematiq::MemberInvitesController`; views under `app/views/thematiq/pages/`; additions to `Shell::CreateDialogFields`.
- Plugin settings through `OpenProject::Thematiq::Store`: `page_takeovers` (one switch per page) and `profile_attributes` (which user attribute is Organisation, Job title, Location, Working time, Skills).
- Guard entries for the five core controllers and views.
- No tables, no migration.
- openproject-portfoliq: `portfolio-page-takeovers` is withdrawn there; its Gina code (`account_page.rb`, `activity_page.rb`, `members_page.rb`, `notifications_page.rb`, `admin_overview.rb`, `new_work_item_hooks.rb`, the controllers, views and routes listed in design.md) is the starting point here and is removed from portfoliq by openproject-portfoliq#89.
