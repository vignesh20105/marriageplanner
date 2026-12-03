# reports-pdf-export Specification

## Purpose

Keeps the Reports screen focused on summary cards without listing individual expenses or members on screen, while adding offline PDF export of expenses alone.

## Requirements

### Requirement: Reports screen shows summaries and Download PDF action without listing individual records
The system SHALL display high-level summary cards on the Reports screen (`Total Expense Report`, `Category-Wise Expense Report`, and `Invitation Status Report` counts) without listing individual expense entries or individual invitation members on screen, and SHALL provide a `Download PDF` action.

#### Scenario: Viewing Reports screen
- **WHEN** the user opens the Reports screen
- **THEN** only summary totals and the `Download PDF` button are shown; individual expense items and individual invitation members are not listed in the UI

### Requirement: Downloaded PDF report contains expenses alone and excludes invitation members
The system SHALL generate an offline PDF document containing the Wedding Expense Report header, `Total Spent` summary, a `Category-Wise Summary` table (all categories and their amounts), and the itemized list of all `Expense Records` (Date, Name, Category, Amount in INR), and SHALL NOT include any invitation member data or invitation status tables in the PDF.

#### Scenario: Downloading expense PDF successfully
- **WHEN** the user taps `Download PDF` and chooses a save location in the local Android file dialog
- **THEN** the system writes a valid `.pdf` file containing total spent, category-wise summary, and all recorded expenses with amounts (with zero invitation member information) and reports success

#### Scenario: Canceling PDF save dialog
- **WHEN** the user cancels the Android save file dialog
- **THEN** the system aborts cleanly without errors

#### Scenario: Exporting PDF when zero expenses exist
- **WHEN** the user taps `Download PDF` while zero expenses exist
- **THEN** the system generates a valid PDF showing `Total Spent: Rs. 0` (or `INR 0`) and a clean `"No expenses recorded"` note without crashing
