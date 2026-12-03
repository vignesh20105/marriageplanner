# expenses-category-filter Specification

## Purpose

Adds a left-aligned horizontal category filter bar and labeled Edit Category action on the Expenses page, showing Total Spent, category-wise spent when filtered, and "No records found" when empty while retaining existing expense sorting.

## Requirements

### Requirement: Expenses page displays Edit Category action and left-aligned category filter bar
The system SHALL display an `Edit Category` button in the Expenses page top bar and a left-aligned horizontal scrollable category filter bar (`All` plus each defined category) by default even when no expense records exist.

#### Scenario: Zero expenses exist in database
- **WHEN** zero expense records exist
- **THEN** the Expenses page displays `Total Spent` as `₹0`, the `Edit Category` action in the top bar, the category filter bar, and `No records found` below it

#### Scenario: Filtering expenses by a specific category
- **WHEN** expenses exist and the user selects a specific category chip (such as `Venue`)
- **THEN** the expense list displays only expenses belonging to that category, ordered by the active sort mode (`Newest First`, `Oldest First`, `Highest Amount`, or `Lowest Amount`), or `No records found` if that category has no expenses

### Requirement: Top summary displays both Total Spent and category-wise spent when filtered
The system SHALL always display overall `Total Spent` at the top of the Expenses page, and SHALL additionally display the selected category's spent amount alongside it whenever a specific category other than `All` is selected.

#### Scenario: All categories selected
- **WHEN** `All` is selected in the category filter bar
- **THEN** the top summary shows only overall `Total Spent`

#### Scenario: Specific category selected
- **WHEN** a specific category (such as `Venue`) is selected
- **THEN** the top summary shows both overall `Total Spent` and `<Category> Spent` (e.g., `Venue Spent`) in INR

### Requirement: Existing sort options remain preserved
The system SHALL keep `Newest First`, `Oldest First`, `Highest Amount`, and `Lowest Amount` sorting functional across filtered expenses when records exist.

#### Scenario: Sorting filtered expenses
- **WHEN** filtered expense records are displayed and the user changes the sort mode
- **THEN** the displayed records reorder immediately according to the selected sort option
