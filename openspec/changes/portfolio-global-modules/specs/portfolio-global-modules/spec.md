## ADDED Requirements

### Requirement: Work packages of all projects grouped by project

The setup MUST create a public global view "By project" that lists open work packages grouped by project with the columns #id, subject, type, status, assignee, priority and due date, children under their parent.

#### Scenario: The view
- GIVEN the setup has run
- WHEN a user opens Work packages from the global menu and picks the pill "By project"
- THEN the list MUST be grouped by project with those columns

### Requirement: Boards across projects

A global page Boards MUST have the tabs All projects, My work and All boards. All projects MUST show the person's open work packages in status columns with swimlanes by project, by assignee or none, lane headers with counts per status that fold. My work MUST show only the person's cards and mark a column over the personal limit. All boards MUST list every core board of the person's projects. Moving a card to another column, by pointer or keyboard, MUST change its status through core, and a move core refuses MUST put the card back with core's message.

#### Scenario: Lanes by project
- GIVEN Olivia is a member of "Team Lyon" and "Northwind rollout Lyon"
- WHEN she opens Boards
- THEN each project MUST be a lane with its count per status

#### Scenario: Move a card
- GIVEN the card #455 is In progress and the workflow allows Closed
- WHEN Olivia drags it to Closed
- THEN #455 MUST be Closed in core

#### Scenario: A refused move
- GIVEN the workflow does not allow New from Closed
- WHEN Olivia moves a closed card to New
- THEN the card MUST go back and show core's message

#### Scenario: Personal limit
- GIVEN Olivia has 7 cards in progress and the limit is 5
- WHEN she opens My work
- THEN the In progress column MUST show red with "7 of 5"

### Requirement: Meetings across projects have a calendar and minutes

Core's global meetings page MUST gain a Calendar tab with a month of meetings coloured by project, and Past meetings MUST say whether minutes exist.

#### Scenario: A month
- GIVEN meetings in three projects in October
- WHEN a user opens Meetings, Calendar
- THEN every meeting MUST show on its day in its project's colour with a legend

### Requirement: Wiki across projects

A global page Wiki MUST have the tabs Projects (a card per project wiki with page count, last edit and main pages), Recently edited and Watching, leaving out Ways of working and the object guide.

#### Scenario: Watching
- GIVEN Olivia watches the page "Rollout plan" and it changed since her last visit
- WHEN she opens Wiki, Watching
- THEN "Rollout plan" MUST be marked changed

### Requirement: News across projects can be filtered

Core's global news page MUST gain filters on project, level and a search, kept in the URL.

#### Scenario: Teams only
- GIVEN news in projects and in teams
- WHEN a user filters on the level Team
- THEN only news of teams MUST show

### Requirement: People shows everyone in your projects

A global page People MUST list everyone who is a member of the viewer's projects with home team and roles per project, filters on project, role and home team, and a panel with their projects, open work and, with the right, their hours. A cost rate MUST show only to viewers with "View cost rates" in a shared project and MUST NOT show otherwise.

#### Scenario: Roles per project
- GIVEN Jonas is Scrum master in "Team Lyon" and member in "Workplace ART"
- WHEN Olivia opens People
- THEN Jonas MUST show both roles with their projects

#### Scenario: No cost rate without the right
- GIVEN Olivia lacks "View cost rates"
- WHEN she opens Jonas's panel
- THEN no cost rate MUST show

### Requirement: Reports from core data

A global page Reports MUST show the tabs Agile (velocity per team and the active sprint's burndown), Classic (milestone trend from the journals) and Work packages (open by status and type per project), for the person's projects.

#### Scenario: A slipped milestone
- GIVEN the milestone "Go-live Lyon" moved from 26 October to 2 November three weeks ago
- WHEN a user opens Reports, Classic
- THEN its line MUST show the move to 2 November
