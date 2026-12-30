## ADDED Requirements

### Requirement: Home shows what is due, the person's projects and their time

Home MUST show, after the person's grid, the blocks Due this week (open work packages assigned to the person due by Sunday, overdue first, without log types), My projects and teams (kind, the person's role, where each stands and a progress bar) and My time this week (hours against hours per week, a bar per day, the last entries, Log time). The person MUST be able to remove a block and add it back.

#### Scenario: Due this week
- GIVEN Olivia has #455 due Tuesday, #231 due Wednesday and the risk #12 due Thursday
- WHEN she opens Home on Monday
- THEN Due this week MUST list #455 and #231 and not the risk

#### Scenario: A team in My projects and teams
- GIVEN Olivia is product owner of "Team Lyon", in sprint 21 on day 1 of 10
- WHEN Home renders
- THEN its row MUST say "Scrum team · you are product owner" and "Sprint 21, day 1 of 10"

#### Scenario: Remove and add back
- GIVEN Home shows My time this week
- WHEN Olivia removes it and later picks it under Add a block
- THEN it MUST be gone after a reload and back after she adds it

### Requirement: Simplified mode shows only work, hours and projects

A switch Simplified mode next to the title of Home MUST reduce Home to My work, My hours and My projects and reduce the apps menu to Home, Projects, Hours and Notifications; Show everything MUST bring the full Home back. Ticking a work package in My work MUST close it with a closed status the person's workflow allows; without one there MUST be no checkbox. Log hours MUST create a time entry through core. An administrator MUST be able to start new people in Simplified mode.

#### Scenario: Switch on
- GIVEN Timo Wulf opens Home
- WHEN he switches Simplified mode on
- THEN Home MUST show only My work, My hours and My projects, and the apps menu only Home, Projects, Hours and Notifications

#### Scenario: Tick done
- GIVEN My work lists #301 and Timo's workflow allows Closed from In progress
- WHEN he ticks #301
- THEN #301 MUST be Closed and leave My work

#### Scenario: Log hours
- GIVEN My hours with #301, Today and 2
- WHEN Timo presses Log hours
- THEN a time entry of 2 h on #301 for today MUST exist

#### Scenario: New people start simple
- GIVEN an administrator ticked "Start new people in Simplified mode"
- WHEN a new user signs in for the first time
- THEN Home MUST open in Simplified mode

### Requirement: Quick tasks are the person's Nextcloud tasks

When OpenProject is linked to a Nextcloud through a file storage, Home MUST offer Quick tasks: the open tasks of the person's chosen Nextcloud task list, adding a task with Enter, ticking it done and moving it into a project as a work package, which completes the task with a link. It MUST use the person's own Nextcloud connection and store no token or password of its own. Without a connection it MUST offer to connect; when Nextcloud does not answer within 5 seconds it MUST say so and keep the last list.

#### Scenario: Add a task
- GIVEN Olivia connected her Nextcloud account and picked the list "Personal"
- WHEN she types "Write the agenda" and presses Enter
- THEN the task MUST be in her Nextcloud list "Personal" and on Home

#### Scenario: Move into a project
- GIVEN the quick task "Order lunch for 24 people" due 22 November
- WHEN Olivia moves it to "Northwind rollout Lyon"
- THEN a work package with that subject and due date MUST exist there and the Nextcloud task MUST be completed with its link

#### Scenario: Not connected
- GIVEN Olivia has no Nextcloud token in OpenProject
- WHEN Home renders
- THEN Quick tasks MUST say "Connect your Nextcloud account to see your tasks." with the link to connect

#### Scenario: Nextcloud down
- GIVEN Nextcloud does not answer
- WHEN Home renders
- THEN Quick tasks MUST say that Nextcloud did not answer, within 5 seconds

### Requirement: New people get a welcome, a checklist and a tour

For 14 days after their account is made, and until they hide it, Home MUST start with a welcome card with a checklist (open a project, log your first hours, add a picture, join a meeting) that ticks itself from core data, and "Show me around", a tour of tips over Home, Projects, a project and Account settings with Back, Next, Skip and Escape, keyboard focus moving into each tip.

#### Scenario: Ticks itself
- GIVEN a new user logged their first hours
- WHEN they open Home
- THEN "Log your first hours" MUST be ticked

#### Scenario: Skip the tour
- GIVEN the tour is on step 2 of 6
- WHEN the user presses Skip
- THEN the tour MUST end, focus MUST return to "Show me around", and it MUST not start again by itself

#### Scenario: Not for others
- GIVEN a user whose account is a year old
- WHEN they open Home
- THEN no welcome card MUST show
