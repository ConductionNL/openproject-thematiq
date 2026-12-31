## 1. Guarded pages
- [ ] 1.1 `Shell::CoreGuard` part `pages` with the five core controllers and views; `install!` per page as a prepend, with the fallback to `super` (guard, switch, `classic=1`, non-HTML); a test that a changed checksum installs nothing
- [ ] 1.2 Store settings `page_takeovers` (one switch per page) and `profile_attributes` (mapped user attributes) on the plugin's settings page

## 2. Account and Activity
- [ ] 2.1 Account settings page saving through core's form; mapped attributes; cards linking core's pages; read-only e-mail for identity provider users
- [ ] 2.2 Activity page on core's fetcher: pills, day cards, changes as sentences, #id and subject

## 3. Members
- [ ] 3.1 Members page with organisation pills (mapped attribute), search, roles, state, member since; `Pages::Members.register_role_help`
- [ ] 3.2 Resend: route, `authorize` with `manage_members`, member of the project, open invitation, throttle; request test for 403

## 4. Notifications and Administration
- [ ] 4.1 Notifications list by day, project or reason on core's filter parameters; read through core's API; no Nextcloud groups
- [ ] 4.2 Administration overview cards and lines per permission, Plugins from core's registry, recent changes; `Pages::AdminOverview.register_card`

## 5. Create dialog
- [x] 5.1 Parent candidates from the project and its ancestors; `Shell::CreateDialogFields.register_parent_filter`; the person preselected as assignee

## 6. Done
- [ ] 6.1 en and nl locale keys under `thematiq.pages.`; e2e per page with a check specific to it; docs/shell-structure.md "Pages drawn by Thematiq" and the two extension points; CHANGELOG
