## ADDED Requirements

### Requirement: Hours is the person's working week

The project menu MUST have Hours when time tracking is on. My time MUST show the week Monday to Friday with the person's entries in this project per day (type, #id, subject, hours), Log time per day opening core's time entry dialog with that day and project, day totals and the week total against the person's hours per week, and previous, next and Today. Weekend days MUST show only when they hold entries. Core's cost reports MUST stay reachable from the page.

#### Scenario: Two entries on Monday
- GIVEN Olivia logged 1.5 h on #412 and 1 h on #455 on Monday 12 October in "Northwind rollout Lyon" and her hours per week are 36
- WHEN she opens Hours in that project on that week
- THEN Monday MUST hold both entries, its total MUST be 2.5 h and the week total MUST read "2.5 h of 36 h"

#### Scenario: Log time on a day
- GIVEN My time shows the week of 12 October
- WHEN Olivia presses Log time under Wednesday and saves 2 h on #412
- THEN the entry MUST appear under Wednesday without a full page reload

#### Scenario: Weekend entry
- GIVEN Olivia logged 1 h on Saturday
- WHEN the week renders
- THEN a Saturday column MUST show with that entry

### Requirement: The team's hours per day

The Team tab MUST show, for users who may view time entries, each member's hours per day of the week, the total and their hours per week, marking a member below 80 % or above 100 % on the last working day. Only entries the viewer may see MUST count.

#### Scenario: Over the week
- GIVEN Jonas logged 42 h of his 40 in the week
- WHEN the project lead opens Team on Friday
- THEN Jonas's row MUST be marked over

### Requirement: A person submits their week and an approver decides

A person MUST be able to submit their own week in a project when it holds entries. Members with "Approve timesheets" MUST see submitted weeks under Approvals and Approve them or Return them with a note; nobody MUST approve their own week. The person MUST see the outcome on their week and get a mail when mail is on for them. Approvers MUST get a mail on submission.

#### Scenario: Submit
- GIVEN Olivia's week holds 36 h and Anke Petersen may approve timesheets
- WHEN Olivia presses Submit week
- THEN her week MUST say "Submitted" and wait for Anke Petersen, and Anke MUST get a mail

#### Scenario: Approve
- GIVEN Olivia's week is submitted
- WHEN Anke opens Approvals and presses Approve
- THEN Olivia's week MUST say "Approved by Anke Petersen" with the date

#### Scenario: Return needs a note
- GIVEN Olivia's week is submitted
- WHEN Anke presses Return without a note
- THEN the page MUST ask for a note and keep the week submitted

#### Scenario: Not one's own
- GIVEN Anke submitted her own week
- WHEN she opens Approvals
- THEN her own week MUST show without Approve and Return

#### Scenario: No entries
- GIVEN a week without entries
- WHEN the person opens it
- THEN Submit week MUST NOT be offered

### Requirement: A change after approval is flagged, not blocked

When an entry of an approved week is created, changed or deleted through core, the week MUST become "Changed after approval" and MAY be submitted again. The plugin MUST NOT block core's edit.

#### Scenario: Edit after approval
- GIVEN Olivia's week of 12 October is approved
- WHEN she changes Monday's 1.5 h to 2 h in core's time entry dialog
- THEN the edit MUST save and her week MUST say "Changed after approval"
