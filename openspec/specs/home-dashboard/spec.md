# home-dashboard Specification

## Purpose

Provides the primary Home overview summarizing total wedding expenses with an expandable category breakdown, invitation status counts with direct filtered navigation, and quick access to application settings.

## Requirements

### Requirement: Home screen displays expense summary with expandable category breakdown
The system SHALL display a Total Spent expense summary formatted in INR (`₹`) on the Home screen, accompanied by an expandable category-wise summary section that is collapsed by default.

#### Scenario: Category summary is collapsed
- **WHEN** the user views the Home screen while the category summary is collapsed
- **THEN** the system displays only the Total Spent summary without listing individual category amounts

#### Scenario: Category summary is expanded with recorded expenses
- **WHEN** the user expands the category summary on the Home screen
- **THEN** the system displays every defined expense category along with the total INR amount spent in each category (showing `₹0` or `₹0.00` for categories with no expenses)

#### Scenario: No expenses have been recorded
- **WHEN** the user views the Home screen and zero expenses exist
- **THEN** the system displays Total Spent as zero in INR and expanding the category summary shows all defined categories with zero spent

### Requirement: Home screen displays invitation summary with direct filtered navigation
The system SHALL display an Invitation Summary card on the Home screen showing only `Total Given` and `Going To (Not Given)` member counts, and tapping either metric SHALL navigate directly to the Invitation page with the corresponding status filter preselected.

#### Scenario: Tapping Total Given summary
- **WHEN** the user taps the `Total Given` summary on the Home screen
- **THEN** the system navigates to the Invitation page and automatically activates the `Given` filter

#### Scenario: Tapping Going To (Not Given) summary
- **WHEN** the user taps the `Going To (Not Given)` summary on the Home screen
- **THEN** the system navigates to the Invitation page and automatically activates the `Not Given` filter

#### Scenario: Reactive updates after member changes
- **WHEN** an invitation member's status is changed or a member is added or deleted
- **THEN** the `Total Given` and `Going To (Not Given)` counts on the Home screen update immediately without restarting the application

### Requirement: Home screen provides Settings access
The system SHALL display a Settings icon in the top-right corner of the Home screen that navigates to the Settings page.

#### Scenario: Opening Settings from Home
- **WHEN** the user taps the top-right Settings icon on the Home screen
- **THEN** the system navigates to the Settings page

### Requirement: Single-wedding scope without countdown or budget tracking
The Home screen SHALL manage a single wedding per installation and SHALL NOT display a wedding countdown, wedding profile switcher, or budget limit indicators.

#### Scenario: Home screen omits excluded widgets
- **WHEN** the user views the Home screen
- **THEN** no wedding switcher, countdown timer, budget cap, or progress-against-budget indicator is displayed
