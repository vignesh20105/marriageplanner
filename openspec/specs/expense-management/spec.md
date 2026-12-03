# expense-management Specification

## Purpose

Enables single-wedding offline expense recording, INR total calculation, sorting, editing, and deletion while keeping the Expense page minimal when empty and strictly free of category breakdowns, partial payments, vendor fields, or notes.

## Requirements

### Requirement: Expense page displays Total Spent and conditionally renders records
The system SHALL display `Total Spent` and its total amount in INR (`₹`) at the top of the Expense page, SHALL NOT display category breakdowns on this page, and SHALL leave the main content area completely blank when no expense records exist.

#### Scenario: No expense records exist
- **WHEN** the user opens the Expense page and zero expense records exist
- **THEN** the system displays `Total Spent` as zero in INR at the top and leaves the main content area completely blank without any empty-state message, placeholder text, or record list

#### Scenario: Expense records exist
- **WHEN** one or more expense records exist
- **THEN** the system displays `Total Spent` as the sum of all recorded expenses in INR at the top, provides the sorting control, and displays the sorted expense records below it without any category-wise breakdown section

### Requirement: Expense page provides accessible Add Expense trigger
The system SHALL provide an accessible Add Expense action on the Expense page (such as a floating action button) that opens the Add Expense modal popup.

#### Scenario: Opening Add Expense popup
- **WHEN** the user taps the Add Expense button on the Expense page
- **THEN** the system opens the Add Expense modal containing `Expense Name`, `Category`, `Amount`, and `Date` fields, with `Date` defaulted to the current local date and no `Notes`, `Vendor`, or partial-payment fields

### Requirement: Expense creation validates required fields and persists locally
The system SHALL validate `Expense Name`, `Category`, `Amount`, and `Date` before saving a new expense locally in INR.

#### Scenario: Valid expense submission
- **WHEN** the user enters a non-empty `Expense Name`, selects an existing `Category`, enters a positive numeric `Amount`, keeps or changes the `Date`, and submits
- **THEN** the system persists the expense locally, closes the popup, updates `Total Spent`, and shows the new record in the sorted list

#### Scenario: Invalid or missing expense fields
- **WHEN** the user attempts to submit with an empty `Expense Name`, no `Category`, a non-positive or non-numeric `Amount` (e.g., `0`, negative, or blank), or an invalid `Date`
- **THEN** the system blocks saving and displays clear inline validation errors without closing the popup

#### Scenario: No categories exist when adding an expense
- **WHEN** the user attempts to add an expense while zero categories exist
- **THEN** the system prompts the user to create a category first or provides direct navigation to Category Management

### Requirement: Expense records support sorting
The system SHALL provide sorting on the Expense page supporting `Newest First`, `Oldest First`, `Highest Amount`, and `Lowest Amount`, with `Newest First` as the default sort order.

#### Scenario: Sorting by date
- **WHEN** the user selects `Newest First` or `Oldest First`
- **THEN** the system orders expense records by expense date descending (`Newest First`) or ascending (`Oldest First`), breaking ties deterministically by creation timestamp

#### Scenario: Sorting by amount
- **WHEN** the user selects `Highest Amount` or `Lowest Amount`
- **THEN** the system orders expense records by `Amount` descending (`Highest Amount`) or ascending (`Lowest Amount`)

### Requirement: Expense records support editing and deletion
The system SHALL allow users to edit or delete existing expense records and persist changes locally across application restarts.

#### Scenario: Editing an existing expense
- **WHEN** the user edits an expense's name, category, amount, or date and saves valid values
- **THEN** the system updates the persisted record and recalculates `Total Spent` and Home/Report summaries immediately

#### Scenario: Deleting an expense
- **WHEN** the user deletes an expense and confirms deletion
- **THEN** the system removes the record from local storage, updates `Total Spent`, and leaves the main area blank if no expenses remain
