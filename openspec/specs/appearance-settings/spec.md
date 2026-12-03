# appearance-settings Specification

## Purpose

Provides the Settings entry point and persisted Material 3 appearance preferences (`Light Mode`, `Dark Mode`, `System Default`).

## Requirements

### Requirement: Settings screen exposes three configured sections
The system SHALL present a Settings page accessible from the Home screen containing exactly three primary options: `Appearance`, `Reports`, and `Backup and Restore`.

#### Scenario: Viewing Settings options
- **WHEN** the user navigates to the Settings page
- **THEN** the system displays options for `Appearance`, `Reports`, and `Backup and Restore`

### Requirement: Appearance settings control Material 3 theme mode
The system SHALL allow users to select `Light Mode`, `Dark Mode`, or `System Default`, apply the Material 3 theme immediately, and persist the preference locally across restarts.

#### Scenario: Switching theme mode
- **WHEN** the user selects `Light Mode`, `Dark Mode`, or `System Default` in Appearance settings
- **THEN** the application immediately updates its Material 3 theme brightness accordingly and saves the choice locally

#### Scenario: Persisting theme mode across restarts
- **WHEN** the user closes and relaunches the application
- **THEN** the application restores the previously saved theme mode preference (defaulting to `System Default` on fresh install)
