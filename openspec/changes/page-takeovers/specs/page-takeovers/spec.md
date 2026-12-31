## ADDED Requirements

### Requirement: Every taken over page falls back to core's

Each page this change draws (account settings, a project's Activity, a project's Members, Notifications, the Administration overview) MUST be installed as a prepend of one core controller action behind the plugin's checksum guard. Core's own page MUST render when the guard of that page tripped, when an administrator switched the page off, when the request carries `classic=1`, or when the request is not for HTML. No core action MUST be prepended by both this plugin and another plugin of the fleet.

#### Scenario: A changed core file
- GIVEN OpenProject was updated and the SHA-256 of `app/controllers/members_controller.rb` no longer matches the guard
- WHEN the plugin starts and a project manager opens Members of "Server migration Kiel"
- THEN core's own members page MUST render AND the log MUST name the changed file

#### Scenario: Switched off
- GIVEN an administrator switched off "Notifications" under Pages drawn by Thematiq
- WHEN a user opens Notifications
- THEN core's notification centre MUST render

### Requirement: Account settings show the profile and summarise core's settings

The account settings page MUST show the profile with first name, last name, e-mail and the user attributes an administrator mapped for Job title, Location, Working time and Skills, leaving out an unmapped one, and MUST save it through core's own account form. It MUST show cards for Notifications, Appearance and accessibility, Security, and Language and time with a summary and a link to core's page for each. E-mail MUST be read only with the note "Managed by your sign-in provider" when the user signs in through an identity provider.

#### Scenario: Saving the job title
- GIVEN Anke Petersen opens Account settings
- WHEN she sets Job title to "Release train engineer" and saves
- THEN the value MUST be stored in the user attribute mapped as Job title through core's form AND the page MUST show it

#### Scenario: Notifications summary
- GIVEN Anke has mentions on and date alerts off in core's notification settings
- WHEN she opens Account settings
- THEN the Notifications card MUST read Mentions on and Date alerts off AND Change MUST open core's notification settings

### Requirement: A project's Activity shows core's events by day

A project's Activity MUST show core's events, from core's activity fetcher and permissions, as one card per day with a row per event, the actor and time, a work package as its numeric #id and subject, and up to three of the event's changes as plain sentences. Pills MUST choose the event types among the modules that are on.

#### Scenario: Only work packages
- GIVEN "Team Lyon" had wiki edits and work package changes today
- WHEN a member presses the pill Work packages
- THEN only work package events MUST show AND a change to #521 MUST read "#521" with its subject

### Requirement: A project's Members show organisations, roles and invitations

A project's Members MUST list its direct user members with organisation (the mapped user attribute), roles, state and member since, with pills per organisation and for Invited and a search on name and organisation kept in the URL. "What a role allows" MUST show the text another plugin registered for a role, and nothing when none did. Edit roles, Invite a member, Add a group and Resend MUST show only to users with "Manage members" in the project. Resend MUST be a POST that checks "Manage members" in that project before it acts and only resends an open invitation of a member of that project.

#### Scenario: Filter by organisation
- GIVEN members of "Server migration Kiel" from Stadt Kiel and Conduction
- WHEN a member presses the pill Stadt Kiel
- THEN only the members whose Organisation is Stadt Kiel MUST show

#### Scenario: Resend an invitation
- GIVEN Jan was invited to "Server migration Kiel" and has not accepted
- WHEN the project manager presses Resend on Jan's row
- THEN core MUST send Jan a new invitation AND the page MUST say "A new invitation went to Jan."

#### Scenario: Resend without the right
- GIVEN a member without "Manage members"
- WHEN they post to the resend address of Jan in that project
- THEN the answer MUST be 403 and no invitation MUST be sent

### Requirement: Notifications show core's list by day

The notification centre MUST show the person's notifications as one list grouped by day, or by project or reason when chosen, honouring core's filter parameters. Each row MUST show who did what, the text, the work package as its numeric #id and subject, and the action Reply for a mention or Open otherwise. Marking read MUST use core's API. Core's menu and filters MUST stay as core and openproject-thematiq draw them, and no empty group for a source that has no notifications MUST be drawn.

#### Scenario: A mention today
- GIVEN Anke mentioned Ruben in a comment on #521 today
- WHEN Ruben opens Notifications
- THEN under "Today" a row MUST read "Anke mentioned you" with the comment, "#521" and its subject, and the action Reply

#### Scenario: Core's filter
- GIVEN Ruben chose Assigned in core's menu
- WHEN the list renders
- THEN only notifications with reason assigned or responsible MUST show

### Requirement: The Administration overview shows only what the viewer may administer

The Administration overview MUST show a card per area with what is set up there, each line a link to its page, and only the areas this instance has. Other plugins MUST be able to add a card through a registry, shown only to administrators and holders of the permission the card names. An administrator MUST see every card. Someone else who may open the overview MUST see only the lines their global permissions cover, and core's page when none.

#### Scenario: A user manager
- GIVEN Kees has the global permission "Manage users" and is not an administrator
- WHEN he opens Administration
- THEN only the card Users and permissions MUST show, with the line Users

#### Scenario: A card of another plugin
- GIVEN openproject-portfoliq registered the card Code and Forgejo is not configured
- WHEN an administrator opens Administration
- THEN no Code card MUST show AND the Plugins card MUST list openproject-portfoliq with its version

### Requirement: The create dialog offers parents from the project and its ancestors

The create dialog MUST offer as parent the work packages of the project and its ancestors that the person may see, MUST leave out the types another plugin filtered out through the parent filter registry, and MUST preselect the person as assignee when they may be assigned in the project. There MUST be one create dialog only: the quick add button MUST open core's create dialog as this plugin extends it.

#### Scenario: Register types are not parents
- GIVEN openproject-portfoliq filters out its register types AND "Team Lyon" has the risk #530 and the epic #521
- WHEN a member chooses Task under the quick add button in "Team Lyon" and opens Parent
- THEN #521 MUST be offered AND #530 MUST NOT

#### Scenario: Assigned to me
- GIVEN Anke may be assigned in "Team Lyon"
- WHEN she opens the create dialog there
- THEN Assignee MUST show Anke AND one dialog only MUST be open

### Requirement: Profile attributes are mapped, never created

The plugin MUST NOT create or change user attributes. Organisation, Job title, Location, Working time and Skills MUST be the user attributes an administrator mapped on the plugin's settings page, found by stored id, and an unmapped attribute MUST be left out of every page without an error.

#### Scenario: No Organisation mapped
- GIVEN no user attribute is mapped as Organisation
- WHEN a project manager opens Members of "Server migration Kiel"
- THEN no organisation pills and no organisation column MUST show AND the members MUST be listed
