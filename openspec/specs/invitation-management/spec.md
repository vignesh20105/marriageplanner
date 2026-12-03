# invitation-management Specification

## Purpose

Manages individual wedding invitation members with name search, live status counts and filtering (`All`, `Given`, `Not Given`), one-tap invitation status toggling, and local CRUD without household or RSVP complexity.

## Requirements

### Requirement: Invitation page displays search, status counts, filters, member list, and Add button
The system SHALL display on the Invitation page: a top search bar, interactive status summary/filters for `All` (total number of people), `Given` (invitation given), and `Not Given` (invitation not given), the list of individual invitation members, and a floating Add Member button in the bottom-right corner.

#### Scenario: Viewing invitation counts and filters
- **WHEN** the user opens the Invitation page
- **THEN** the system displays the total count of members (`All`), the count of `Given` members, and the count of `Not Given` members alongside the corresponding selectable filter controls

#### Scenario: Deep-linked filter from Home screen
- **WHEN** the user navigates to the Invitation page by tapping `Total Given` or `Going To (Not Given)` on the Home screen
- **THEN** the corresponding `Given` or `Not Given` filter is automatically selected and applied to the list

### Requirement: Individual member creation, editing, and deletion
The system SHALL support adding, editing, and deleting individual invitation members via modal popups with `Name` (required) and optional `Address`, `Mobile Number`, and `District`, without household counts or RSVP fields.

#### Scenario: Adding a valid member
- **WHEN** the user taps the bottom-right Add Member button, enters a non-empty `Name` and any optional fields (`Address`, `Mobile Number`, `District`), and saves
- **THEN** the system persists the member locally (defaulting status to `Not Given` unless changed), updates the `All` and status counts, and displays the member in the list

#### Scenario: Submitting without a Name
- **WHEN** the user attempts to save a member with an empty or whitespace-only `Name`
- **THEN** the system blocks saving and shows a required-field validation error on `Name`

#### Scenario: Editing or deleting a member
- **WHEN** the user edits a member's details or confirms deleting a member
- **THEN** the system updates or removes the record locally and immediately recalculates summary counts

### Requirement: Real-time search and status filtering
The system SHALL filter the displayed member list by `Name` (case-insensitive substring match) combined with the active status filter (`All`, `Given`, or `Not Given`).

#### Scenario: Searching by name within a status filter
- **WHEN** the user enters text in the search bar while `Given` (or `Not Given` or `All`) is selected
- **THEN** the system displays only members whose `Name` contains the query and whose status matches the active filter

### Requirement: One-tap invitation status toggling
The system SHALL provide a direct interactive control on each member entry (and inside edit) to toggle invitation status between `Given` and `Not Given`.

#### Scenario: Tapping the status control on a member item
- **WHEN** the user taps the `Given` / `Not Given` option on a member record
- **THEN** the system immediately toggles and persists the status (`Not Given` <-> `Given`), updates the `Given` and `Not Given` counts, and updates list visibility if a status filter is active
