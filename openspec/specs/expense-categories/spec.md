# expense-categories Specification

## Purpose

Allows users to create, edit, view, and safely delete expense categories used to classify wedding expenses locally.

## Requirements

### Requirement: Users can access and manage expense categories
The system SHALL provide a Category Management view accessible from the Expense page where users can list, create, edit, and delete expense categories, seeded with editable default wedding categories on first installation.

#### Scenario: First launch seeds default categories
- **WHEN** the application initializes its local database for the first time
- **THEN** the system populates 7 editable default expense categories: `Venue`, `Catering`, `Clothing`, `Jewelry`, `Photography`, `Decoration`, and `Miscellaneous`

#### Scenario: Creating a new category
- **WHEN** the user submits a non-empty, unique category name
- **THEN** the system persists the new category locally and makes it immediately selectable when adding or editing expenses

### Requirement: Category names are validated for uniqueness and non-emptiness
The system SHALL reject blank category names and duplicate category names (case-insensitive, trimmed).

#### Scenario: Duplicate category name rejected
- **WHEN** the user tries to create or rename a category to match an existing category name ignoring case and leading/trailing whitespace
- **THEN** the system rejects the save and displays a duplicate-name validation error

#### Scenario: Editing an existing category name
- **WHEN** the user renames an existing category to a valid unique name
- **THEN** the system persists the updated name and reflects it on all linked expenses, Home category breakdown, and Reports

### Requirement: Referenced categories are protected from accidental deletion
The system SHALL prevent deletion of an expense category while one or more expense records reference that category.

#### Scenario: Deleting a category with linked expenses
- **WHEN** the user attempts to delete a category that is assigned to at least one expense record
- **THEN** the system blocks the deletion and informs the user to reassign or delete those expenses first

#### Scenario: Deleting an unused category
- **WHEN** the user confirms deletion of a category that has zero linked expense records
- **THEN** the system deletes the category from local storage
