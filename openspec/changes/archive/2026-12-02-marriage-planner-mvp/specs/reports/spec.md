# Spec Delta

## Purpose

Provides a dedicated offline Reports page accessible from Settings displaying total expenses, category-wise expense totals, and invitation status summaries.

## ADDED Requirements

### Requirement: Reports page displays total and category-wise expense reports
The system SHALL provide a separate Reports page accessible from Settings that displays the `Total Expense` amount in INR (`₹`) and a `Category-Wise Expense` breakdown across all expense categories.

#### Scenario: Viewing expense reports with recorded expenses
- **WHEN** the user opens the Reports page while expenses exist across multiple categories
- **THEN** the system displays the overall total spent in INR and each category's total spent amount accurately matching local data

#### Scenario: Viewing expense reports with no expenses
- **WHEN** the user opens the Reports page with zero recorded expenses
- **THEN** the system displays `₹0` (or `₹0.00`) for total expenses and zero-safe amounts for categories without division-by-zero errors

### Requirement: Reports page displays invitation status report
The system SHALL display an `Invitation Status` report on the Reports page summarizing total invitation members, `Given` count, and `Not Given` count.

#### Scenario: Viewing invitation status report
- **WHEN** the user opens the Reports page
- **THEN** the system displays accurate counts for total invitation members, `Given`, and `Not Given` derived from local storage without network calls
