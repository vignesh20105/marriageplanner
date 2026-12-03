# invitations-compact-layout Specification

## Purpose

Refines the Invitations screen with a left-aligned filter bar and compact single-line member rows featuring a direct status button and a 3-dot Edit/Delete menu.

## Requirements

### Requirement: Invitation filter bar aligns from the left edge
The system SHALL render the `All`, `Given`, and `Not Given` filter chips left-aligned in a horizontally scrollable bar starting from the left edge.

#### Scenario: Viewing invitation filter bar
- **WHEN** the user opens the Invitations screen
- **THEN** the `All`, `Given`, and `Not Given` chips start aligned to the left edge rather than centered

### Requirement: Invitation members render in a compact single-line row
The system SHALL render each invitation member as a compact single-line row containing the member `Name` (truncated cleanly with ellipsis if long), an adjacent status toggle button (defaulting to `Not Given` for new members and toggling to `Given` / `Not Given` when clicked), and a 3-dot overflow menu for `Edit` and `Delete`.

#### Scenario: Tapping the status button on a member row
- **WHEN** a member row displays `Not Given` and the user taps that status button
- **THEN** the member's status immediately changes to `Given`, persists locally, and updates all summary counts

#### Scenario: Opening the 3-dot menu for Edit or Delete
- **WHEN** the user taps the 3-dot menu icon on a member row
- **THEN** the system displays `Edit` and `Delete` options (retaining Name, Address, Mobile Number, District inside Edit)

### Requirement: Tapping a member's name expands their details dropdown
The system SHALL keep each member row collapsed on a single line by default and expand a details dropdown below that row showing `Mobile`, `Taluk`, `District`, and `Address` (or a clean empty-details note) when the user taps the member's name.

#### Scenario: Expanding and collapsing member details
- **WHEN** the user taps a member's name on the Invitations screen
- **THEN** the member's stored details (`Mobile`, `Taluk`, `District`, `Address`) expand directly underneath the row, and tapping the name again collapses them

### Requirement: Invitation members support exact 10-digit optional mobile number and Taluk field with Taluk selection and sorting
The system SHALL restrict optional `Mobile Number` entry to digits only and validate exact 10-digit format when provided, SHALL provide an optional `Taluk` field in the Add/Edit Member modal, SHALL display a left-aligned horizontal Taluk selector bar (`All Taluks` plus each saved Taluk) so users can tap a Taluk to view only the members in that Taluk, and SHALL allow sorting members by `Name (A-Z)` or `Taluk (A-Z)`.

#### Scenario: Rejecting non-10-digit mobile number
- **WHEN** the user enters a non-empty mobile number that is not exactly 10 digits
- **THEN** the system blocks saving and displays a 10-digit mobile validation error

#### Scenario: Selecting a Taluk chip to view members inside it
- **WHEN** members have `Taluk` values saved and the user taps a specific Taluk chip (such as `Melur`) in the Taluk selector bar
- **THEN** the member list immediately displays only the members belonging to that Taluk (combined with active status and search filters)
