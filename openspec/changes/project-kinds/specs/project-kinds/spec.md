## ADDED Requirements

### Requirement: Every project shows its kind

Every project MUST show a kind as an icon tile and a label, resolved from core's workspace type and the value of a list project attribute named "Way of working" when it exists and the user may see it, by the mapping in design.md. The plugin MUST NOT create or change that attribute and MUST NOT infer a kind from modules or names. Without the attribute, without a value, or without the right to see it, core's kind (portfolio, program or project) MUST show. A portfolio MUST stay a portfolio.

#### Scenario: A scrum team
- GIVEN an administrator made the list attribute "Way of working" and project "Team Lyon" has the value "Scrum"
- WHEN a member opens the project switcher
- THEN the row of "Team Lyon" MUST show the scrum icon and the label "Scrum team"

#### Scenario: A project with a method
- GIVEN project "Records archive migration" has "Way of working" "PM²"
- WHEN a member opens the switcher
- THEN its label MUST read "Project · PM²" with the compass icon

#### Scenario: An unknown value
- GIVEN project "Pilot" has "Way of working" "Spotify model"
- WHEN a member opens the switcher
- THEN its label MUST read "Project · Spotify model" with the project icon

#### Scenario: No attribute
- GIVEN no attribute named "Way of working" exists
- WHEN a member opens the switcher
- THEN each project MUST show core's kind: "Portfolio", "Program" or "Project"

#### Scenario: No right to see the attribute
- GIVEN project "Team Lyon" has "Scrum" and a user lacks "View project attributes" there
- WHEN that user opens the switcher
- THEN "Team Lyon" MUST show as "Project"

### Requirement: The kind on the switcher button and in the projects table

The button of the project switcher MUST show the current project's kind icon and label. In the projects table the kind icon MUST show before the project name. A column "Kind" (nl: "Soort") MUST be available in core's column registry for project lists and exports, holding the kind name; it MUST NOT be on by default.

#### Scenario: Switcher button
- GIVEN a user inside project "Workplace ART" with "Way of working" "SAFe"
- WHEN any page of that project renders
- THEN the switcher button MUST show the train icon and "Release train"

#### Scenario: Kind column
- GIVEN an administrator adds the column "Kind" to a project list
- WHEN the list renders and when it is exported to CSV
- THEN the column MUST hold "Scrum team" for "Team Lyon" in both

### Requirement: All projects in the project switcher

The list of the project switcher MUST start with a row "All projects" (nl: "Alle projecten"). It MUST lead to the same module for all projects, or to Home when the current module has no page for all projects. It MUST be hidden while the user types a search in the switcher.

#### Scenario: From a project's work items to all work items
- GIVEN a user on Work items of project "Northwind rollout Lyon"
- WHEN they open the switcher and choose "All projects"
- THEN they MUST land on Work items for all projects, with the global menu

#### Scenario: A module without a global page
- GIVEN a user on Project settings of a project
- WHEN they choose "All projects"
- THEN they MUST land on Home

#### Scenario: Hidden during search
- GIVEN the switcher is open
- WHEN the user types "Lyon"
- THEN the row "All projects" MUST NOT show
