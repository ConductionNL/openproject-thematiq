# Design systems per project, module and group

## Purpose

An organisation can give a project, a module, or a group of people its own design system, next to the instance's. The rules decide which choice wins on a page, and a module's choice reaches only the content area, because a module is a view inside a place, not a place. Reverse-specced from the shipped code (`OpenProject::Thematiq::Scopes`, `OpenProject::Thematiq::PageScope`, `Thematiq::Scope`, `Thematiq::ProjectDesignController`, `Store#projects_may_choose?`, `#project_choices`, `#sets_for_projects`, `#save_project_rules`, `#find_set`, `#group_choices`, `#save_group_choices`, `#lock_project`, the content variant of `Variables::Generator`, docs/design/scopes.md) for story #228.

## Requirements

### Requirement: The most specific choice wins, and a module's choice reaches the content only

A page MUST have two answers: the design system of the whole page (top bar, logo, menu) and the one of its content. For the content, the first of these MUST win: this module in this project, this project, this module instance-wide, the nearest parent project and then further up, the instance. For the whole page only the project, its parents and the instance MUST count, never a module. Outside a project only a module choice and the instance MUST count. A subproject MUST inherit from its parents from the start. A choice naming a design system that no longer exists MUST be passed over as if it were not there. Each answer MUST say where it came from (module in project, project, module, parent with the project, or instance). The module of a page MUST come from its current menu item, a wiki item counting as the wiki.

#### Scenario: The order of winning for the content
- GIVEN choices for the meetings module in the project, the project, the meetings module instance-wide, the parent and the grandparent
- WHEN the content of a meetings page in the project is resolved, removing the most specific choice each time
- THEN they MUST win in that order AND with none left the instance's MUST win

#### Scenario: A module choice splits the page from its content
- GIVEN an instance-wide choice for meetings and a parent project's choice
- WHEN a meetings page in the project is resolved
- THEN the whole page MUST follow the parent AND the content the meetings choice AND the answer MUST be split AND a work packages page with every choice MUST NOT be split

#### Scenario: A choice that is gone is passed over
- GIVEN the project's choice names a deleted design system and its parent's an existing one
- WHEN the page is resolved
- THEN the parent's MUST win

#### Scenario: The module comes from the menu item
- GIVEN the menu items `work_packages_query_select`, `wiki-project-documentation`, `team_planner_view` and `members`
- WHEN the module is asked
- THEN they MUST be `work_packages`, `wiki`, `team_planners` and none

### Requirement: A module's design system is written on the content element only

The content variant of a design system MUST put every block of its variables on OpenProject's content element, with `:root` becoming that element, and MUST carry no menu block. The whole-page variant MUST NOT name the content element.

#### Scenario: The content variant sits on the content element
- GIVEN the design system `zuiddrecht`, and one with a menu colour
- WHEN the content and the page variants are written
- THEN every selector of the content variant MUST end on the content element AND it MUST hold no `#main-menu` block AND the page variant MUST NOT name the content element

### Requirement: Projects choose only when allowed, from the allowed list

Projects MUST NOT choose until an instance administrator lets them. An empty list MUST allow every design system; otherwise only the listed ones, each once, in order. A list naming a design system that does not exist MUST be refused and MUST change nothing. A project administrator MUST need the permission to choose a design system, MUST pick from the allowed list and MUST NOT author one; a value the instance administrator set MAY stay when it is not on the list. An instance administrator MAY lock a project, after which only an instance administrator changes it; a project identifier that is not one MUST be refused.

#### Scenario: The rules are stored and the list limits the choice
- GIVEN a store with no rules
- WHEN projects are allowed with `zuiddrecht`, an empty entry, `cunningham` and `zuiddrecht` again, and then with `made-up` or `<script>`
- THEN projects MUST NOT choose at first with every set allowed AND then choose from `zuiddrecht` and `cunningham` AND the last two lists MUST be refused

#### Scenario: A project is locked and unlocked
- GIVEN the project `demo-project`
- WHEN it is locked, `../evil` is locked, and `demo-project` is unlocked
- THEN it MUST read as locked AND `../evil` MUST be refused AND it MUST read as unlocked afterwards

### Requirement: A group's design system takes the instance's place for its members

An administrator MAY give groups of people a design system, in an order; the first group of a person in that order MUST decide, and a group MUST be listed once. Projects and modules MUST still win over a group's choice, and the sign-in page, which has no person, MUST keep the instance's. An unknown design system or a group id that is not a number MUST be refused.

#### Scenario: The first group of a person decides
- GIVEN group 7 with `zuiddrecht` and group 9 with `amsterdam`, in that order
- WHEN a person in groups 9 and 7, one in group 9, one in group 3 and a signed-out visitor in group 7 ask
- THEN they MUST get `zuiddrecht`, `amsterdam`, nothing and nothing
