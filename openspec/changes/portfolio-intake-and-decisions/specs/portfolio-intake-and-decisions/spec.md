## ADDED Requirements

### Requirement: Requests move through intake and are scored with WSJF

A portfolio MUST have a Requests board with the columns New, Scoring, Ready for decision, Approved and Rejected, each card showing #id, kind, name, portfolio and WSJF or "not scored". A selected card MUST show its brief, its four scores, the WSJF sum and the next step. WSJF MUST be (business value + time criticality + risk reduction) / job size with one decimal, worked out by the plugin, and "not scored" until all four exist. Moving a card MUST change its status through core.

#### Scenario: Scored
- GIVEN request #8 "Malmo Energi pilot" has business value 8, time criticality 5, risk reduction 4 and job size 5
- WHEN its card is selected
- THEN the panel MUST show "(8 + 5 + 4) / 5" and WSJF 3.4

#### Scenario: Not scored
- GIVEN request #11 has no job size
- WHEN the board renders
- THEN its card MUST say "not scored"

#### Scenario: Move to Ready for decision
- GIVEN #10 is in Scoring
- WHEN the portfolio manager drags it to Ready for decision
- THEN its status MUST be Ready for decision and it MUST wait in Decisions for its first approver

### Requirement: Decisions is one inbox for everything that waits

A global page Decisions MUST show Waiting for you, Waiting for others and Decision log, each row with #id, kind, title, project, who decides, decide by and state, with filters. A selected decision MUST show its summary, facts, documents, recommendation and chain of approvers. Approve, Ask for changes (with a note) and Reject (with a note) MUST write the outcome as a comment, move the chain on and, at the end, set the status.

#### Scenario: Approve the last step
- GIVEN Anke Petersen is the last approver of request #8
- WHEN she presses Approve
- THEN #8 MUST be Approved, carry the comment "Approved by Anke Petersen." and move to the Decision log

#### Scenario: Ask for changes
- GIVEN Anke is the current approver of #8
- WHEN she presses Ask for changes with "The brief has no business case yet."
- THEN #8 MUST go back to Scoring and its author MUST be told

#### Scenario: Waiting for others
- GIVEN Olivia wrote request #9 whose approver is Jens
- WHEN Olivia opens Decisions
- THEN #9 MUST be under Waiting for others with Jens as who decides

### Requirement: The portfolio kanban limits work in progress

Portfolio steering MUST have a Portfolio kanban tab with the portfolio's epics and project requests in Funnel, Reviewing, Analyzing, Portfolio backlog, Implementing and Done, a swimlane per portfolio item, and a WIP limit per column shown amber at the limit and red over it.

#### Scenario: Over the limit
- GIVEN Implementing has a limit of 4 and holds 5 epics
- WHEN the tab renders
- THEN Implementing MUST show red with "5 of 4"

### Requirement: An approved request becomes a project or an epic

An approved request of kind Project MUST offer to open the New project dialog prefilled with its name, portfolio and owner; one of kind Epic MUST offer to create an epic in the portfolio. The request MUST link to what was made.

#### Scenario: An epic
- GIVEN the approved request #9 "Book appointments online" of kind Epic
- WHEN the portfolio manager presses Create the epic
- THEN an epic "Book appointments online" MUST exist in the portfolio, related to #9
