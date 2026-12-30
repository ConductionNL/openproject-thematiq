## ADDED Requirements

### Requirement: Goals take their progress from their key results

A goal MUST be a work package of type Goal with key results as children of type Key result carrying start, target and current values. A key result's progress MUST be its distance from start to target, capped to 0 and 100 %; a goal's progress MUST be the average of its key results and MUST NOT be entered.

#### Scenario: Two key results
- GIVEN goal "Digital sovereignty" has a key result at 1,240 of 2,000 from 0 and a met key result
- WHEN its progress is shown
- THEN it MUST read 81 %

#### Scenario: No key results
- GIVEN a goal without key results
- WHEN its card renders
- THEN it MUST say "No key results yet"

### Requirement: Goals shows every goal as a card

A global page Goals MUST show a card per goal of the person's portfolios with progress ring, status from the latest check-in, horizon, owner, key results with bars, the projects that move it and the latest check-in, with a filter on portfolio and status.

#### Scenario: Moved by
- GIVEN the epic #19 in "Workplace solution train" is a child of a key result of "Digital sovereignty"
- WHEN Goals renders
- THEN its card MUST list "Workplace solution train" under Moved by

### Requirement: Owners check in

The owner of a goal or whoever may edit it MUST be able to add a dated check-in with a status and a note; the latest MUST show on the card and set its status, and the check-in MUST appear in the goal's activity.

#### Scenario: At risk
- GIVEN Jens owns "Citizens online first"
- WHEN he checks in "at risk" with a note
- THEN the card MUST show At risk with his note and date, and the goal's activity MUST hold it

#### Scenario: Not allowed
- GIVEN a user who may not edit the goal
- WHEN they open Check in
- THEN that goal MUST NOT be offered

### Requirement: A goal opens with its key results and the work under them

Opening a goal MUST show, above core's tabs, its key results as cards and the tree of the work under them, folding per level, with the dependencies of that work. Portfolio steering MUST have a Strategic goals tab and the portfolio overview a goals tile.

#### Scenario: The tree
- GIVEN a key result with two epics, one with three features
- WHEN the goal opens in full view
- THEN the tree MUST show the key result, its two epics one step in and the features under the first, folding
