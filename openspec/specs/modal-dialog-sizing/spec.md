# modal-dialog-sizing Specification

## Purpose

Ensures all form and confirmation modal popups stretch comfortably across mobile screen widths with modest horizontal margins.

## Requirements

### Requirement: Modal dialogs use wider responsive horizontal sizing
The system SHALL render form and confirmation modal dialogs (`ExpenseFormDialog`, `CategoryFormDialog`, `MemberFormDialog`, `TaskFormDialog`, and confirmation dialogs) with modest horizontal inset padding (`16px` per side) and stretched content width (capped reasonably for tablets) so inputs are easy to read and edit.

#### Scenario: Opening any add or edit modal popup
- **WHEN** the user opens the Add/Edit Expense, Category, Member, or Task dialog on a phone viewport
- **THEN** the dialog stretches near full screen width with clean horizontal margins rather than appearing narrowly centered
