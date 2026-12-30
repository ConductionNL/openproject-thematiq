## ADDED Requirements

### Requirement: Example sets load through core's services

An administrator MUST be able to load an example set (region, ministry or commission) into an instance where the setup has run, through core's services, with dates relative to the day of loading, example users only, and a record of what it made. Loading a set twice MUST be refused. An instance with more than 20 other projects MUST be refused without force. The admin page button MUST show only when the operator turned examples on.

#### Scenario: Load the region set
- GIVEN an empty instance with the setup done
- WHEN an administrator runs the task with region
- THEN Portfolio steering MUST show the portfolio "Digital region" with its solution train, release trains and teams, and Team Lyon's sprint MUST run today

#### Scenario: Twice
- GIVEN the region set is loaded
- WHEN the task runs again with region
- THEN it MUST say the set is already loaded and change nothing

#### Scenario: A real instance
- GIVEN an instance with 120 projects of its own
- WHEN the task runs without force
- THEN it MUST refuse

### Requirement: An example set can be removed

The remove task MUST archive the projects and lock the users a set made, and nothing else.

#### Scenario: Remove
- GIVEN the ministry set is loaded next to a real project "Intranet"
- WHEN the administrator removes the ministry set
- THEN its projects MUST be archived and "Intranet" MUST be untouched

### Requirement: One look for every set

Every page MUST look the same whichever set is loaded: the font, ground and sizes come from the token set; the organisation's name in the top bar comes from the token set and the instance title, never from the data set.

#### Scenario: Ministry data
- GIVEN the ministry set is loaded under the token set conduction-new
- WHEN a user opens Portfolio steering
- THEN the page MUST use the token set's font and ground, not a system font or a white page
