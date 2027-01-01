# Switching design systems

## Purpose

An administrator changes the design system in use without surprises: the apply dialog shows every value that changes and lets them keep any they want, a trial shows a design system to the administrator alone first, and a switch can be planned for a date and time. Reverse-specced from the shipped code (`OpenProject::Thematiq::Diff`, `OpenProject::Thematiq::Trial`, `Store#active_id`, `#active_token_set`, `#activate`, `#planned_switches`, `#plan_switch`, `#cancel_switch`, `#apply_due_switch`) for story #228.

## Requirements

### Requirement: The apply dialog shows what changes and lets the administrator keep values

When one design system replaces another, the changes MUST be every value that differs, light first and then dark, each with the value now and the value chosen, where none means the design system leaves the key to OpenProject; two equal design systems MUST give no changes. A row the administrator leaves unticked MUST keep the current value, light and dark, but only where the current design system has one: OpenProject's own cannot be kept. An id from outside that names no row MUST only ever untick, never add a value.

#### Scenario: Only the values that differ, light and dark
- GIVEN a design system with the primary `#111111`, a dark primary and an error colour, and a chosen one with the primary `#333333`, the same error colour and a success colour
- WHEN the changes are listed
- THEN they MUST be the primary, the success colour and the dark primary, in that order, with the success colour's current value empty

#### Scenario: Kept values are the unticked rows that can be kept
- GIVEN the changes of the primary and the link colour, light and dark, and a success colour the current design system does not have
- WHEN everything is ticked, nothing is ticked, only the primary is ticked, and ids such as `<script>` are sent
- THEN nothing MUST be kept, then every current value, then the link colour only AND the success colour MUST NOT be keepable AND unknown ids MUST keep every current value

### Requirement: A trial is for one administrator, in their own session, for a day

An administrator MUST be able to try a design system on every page in their own session before anyone else sees it. The trial MUST end after a day, when it is stopped, or when the person is no longer an administrator, and a design system that does not exist MUST give no trial. Another session MUST have no trial, and a broken session value MUST count as none.

#### Scenario: A trial is for an administrator in their own session
- GIVEN a trial of `zuiddrecht` started in one session
- WHEN it is asked in that session a second later, a day later, in another session, after it is stopped, and for a person who is not an administrator
- THEN only the first MUST give `zuiddrecht` AND a trial of `nothing-like-this` MUST give nothing

### Requirement: A planned switch is made by the first page after its time

An administrator MUST be able to plan a switch to an existing design system at a time in the future; an unknown design system MUST be refused with `unknown_set` and a time that is past or cannot be read with `time`. There MUST be no background job: the first read of the design system in use after the time MUST make the switch, take it off the list and tell the history. When two switches are due, the later one MUST be made. A planned switch MUST be cancellable, and a switch whose design system is gone MUST be left out of the list. A configuration file MUST carry planned switches and refuse one naming an unknown design system.

#### Scenario: A planned switch is made by the first read after its time
- GIVEN `cunningham` in use and a switch to `zuiddrecht` planned an hour ahead
- WHEN the design system is read a minute later and again after the hour
- THEN it MUST stay `cunningham` the first time AND become `zuiddrecht` the second time, with the list empty and the history told once

#### Scenario: The rules of a switch
- GIVEN the design system `nope`, a time a minute ago, the time `tomorrow`, and two switches due at once
- WHEN each is planned and the due switches are made
- THEN they MUST be refused with `unknown_set`, `time` and `time` AND the later of the two MUST be made AND a cancelled switch MUST leave the list
