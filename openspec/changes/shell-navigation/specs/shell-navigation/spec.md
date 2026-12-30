## ADDED Requirements

### Requirement: Creating a work package lives in the quick add button only

The project menu and Home MUST NOT show a "Create work package" action. The quick add button (+) in the top bar MUST keep offering every work package type the user may create, on every page. The menu group formerly titled "Work together" MUST be titled "Collaborate" (nl: "Samenwerken").

#### Scenario: No create action in the project menu
- GIVEN a user who may add work packages in project "Northwind rollout Lyon"
- WHEN they open any page of that project
- THEN the project menu MUST NOT contain a "Create work package" row
- AND the quick add button in the top bar MUST list every work package type they may create

#### Scenario: No create action on Home
- GIVEN a signed-in user who may create work packages in at least one project
- WHEN they open Home
- THEN the page MUST show the greeting and MUST NOT show a "Create work package" button

#### Scenario: The group is called Collaborate
- GIVEN the project menu shows its group titles
- WHEN the user reads the title of the group with Activity, Meetings, Wiki and Documents
- THEN it MUST read "Collaborate" in English and "Samenwerken" in Dutch

### Requirement: The main menu is fixed and one level

While the project menu overrides are active, the main menu MUST be one level and show the same rows on every page of a project, in both of core's states. It MUST NOT drill down into a module's submenu, show a back arrow, or show expand arrows on rows. When a guarded core file changed, core's own menu MUST be back unchanged.

#### Scenario: Opening a module keeps the menu
- GIVEN a user on the Overview of a project
- WHEN they click "Work items" in the menu
- THEN the menu MUST still show every row it showed on the Overview, with "Work items" marked current
- AND no submenu, back arrow or row arrow MUST be visible in the menu

#### Scenario: A changed core file brings core's menu back
- GIVEN a core file guarded for the menu has a checksum other than the recorded one
- WHEN any project page renders
- THEN the menu MUST NOT carry the class `thematiq-nav-fixed`
- AND core's own submenu behaviour MUST apply

### Requirement: The views of a module are pills on its page

On the page of a module with a submenu, the links core puts in that submenu MUST be shown as a row of pills under the page title, in core's order with core's names, counters and selection. The row MUST be a navigation landmark named "Views" (nl: "Weergaven"); the selected pill MUST carry `aria-current="page"`. Groups of the submenu MUST be visually separated, each with its group title as accessible name. With more than 10 entries, the first 10, the current one and every saved work package view MUST show, followed by "Show all N" (nl: "Alle N tonen") which reveals the rest and moves focus to the first revealed pill. A submenu that is not a list of links (filters, a page tree) MUST open in a panel under a "Filters" or "Pages" (nl: "Filters", "Pagina's") pill. A single work package page MUST show no pills.

#### Scenario: Work package views as pills
- GIVEN project "Northwind rollout Lyon" with default views and a saved view "Mine"
- WHEN the user opens Work items
- THEN pills such as "All open", "Mine", "Due this week" and "Closed" MUST show under the title "Work items"
- AND the pill of the current view MUST have `aria-current="page"`

#### Scenario: A newly saved view appears as a pill
- GIVEN the user is on a work package view
- WHEN they save the current filter as "Blocked" through core's "Save as"
- THEN a pill "Blocked" MUST appear without a page reload

#### Scenario: Long lists fold
- GIVEN a module whose submenu holds 14 links and the current one is the 13th
- WHEN its page renders
- THEN the first 10 pills and the 13th MUST show, and a pill "Show all 14"
- WHEN the user activates "Show all 14"
- THEN all 14 pills MUST show and focus MUST move to the 11th

#### Scenario: Filters in a panel
- GIVEN the Activity page, whose submenu is a filter form
- WHEN it renders
- THEN a pill "Filters" MUST show, and activating it MUST open a panel holding core's filter form

#### Scenario: Home and Notifications keep the global menu
- GIVEN a signed-in user
- WHEN they open Home
- THEN the global menu MUST show beside the page with Home marked current
- WHEN they open Notifications
- THEN the global menu MUST show, and core's notification filters MUST show as pills

### Requirement: Save as pill saves the current view through core

Where core offers "Save as" for the current list (the Projects page, work package views), the pill row MUST end with a "Save as pill" button (nl: "Opslaan als pil"). Activating it MUST open core's own "Save as" (the name field on Projects, the dialog on work package views); naming, rights and storage MUST stay core's. When core's action sits in a menu that renders late, the button MUST still open it within 2 seconds. Where core has no "Save as", the button MUST NOT show.

#### Scenario: Save as pill on work package views
- GIVEN a user on a work package view who may save queries
- WHEN they activate "Save as pill"
- THEN core's "Save as" dialog MUST open

#### Scenario: Slow menu
- GIVEN core's "More" menu takes one second to render its entries
- WHEN the user activates "Save as pill"
- THEN core's "Save as" dialog MUST still open

#### Scenario: No Save as where core has none
- GIVEN the Meetings page, where core has no saved views
- WHEN it renders
- THEN no "Save as pill" button MUST show

### Requirement: No breadcrumbs

Breadcrumbs above the page title, and the back link they become on a narrow screen, MUST be hidden on every page while the shell is active. A path that is part of a list's content MUST stay.

#### Scenario: Work package view without breadcrumbs
- GIVEN a user on Work items of a project
- WHEN the page renders at 1440 and at 375 px wide
- THEN no breadcrumb trail and no breadcrumb back link MUST be visible

### Requirement: The menu collapses to a rail of icons

From 1012 px wide, core's collapse button MUST collapse the menu to a 68 px rail showing each row's icon and the project switcher's icon, and expand it again. The state and its memory per browser MUST be core's. Row names MUST stay available to assistive technology and show as tooltips. Below 1012 px core's overlay behaviour MUST stay. Only one collapse button MUST be visible from 1012 px.

#### Scenario: Collapse and expand
- GIVEN a user on Work items at 1440 px
- WHEN they activate "Collapse the project menu"
- THEN the menu MUST be 68 px wide showing icons only, and the page content MUST use the freed width
- AND each icon link MUST keep its name as accessible name and tooltip
- WHEN they reload the page
- THEN the menu MUST still be collapsed
- WHEN they activate the button again
- THEN the full menu MUST be back
