# home-dashboard-summary Specification

## Purpose

Updates the Home Invitation Summary card to display equal-sized Total, Given, and Not Given counts with semantic tinting and direct filtered navigation into Invitations.

## Requirements

### Requirement: Home Invitation Summary displays equal-height Total, Given, and Not Given cards
The system SHALL display three equal-height summary tiles inside the Home Invitation Summary card: `Total` (all members), `Given`, and `Not Given`, styled with distinct light-slate, soft-green, and soft-amber tints respectively in Light Mode.

#### Scenario: Viewing invitation counts on Home
- **WHEN** the user views the Home screen with invitation members in local storage
- **THEN** the Invitation Summary displays accurate `Total`, `Given`, and `Not Given` counts side-by-side in equal-height tiles

### Requirement: Tapping any Home Invitation Summary tile opens Invitations with that filter active
The system SHALL navigate to the Invitations tab and automatically select `All`, `Given`, or `Not Given` when the user taps `Total`, `Given`, or `Not Given` respectively.

#### Scenario: Tapping Total tile
- **WHEN** the user taps the `Total` tile on the Home screen
- **THEN** the system switches to the Invitations tab with the `All` filter active

#### Scenario: Tapping Given or Not Given tile
- **WHEN** the user taps `Given` or `Not Given` on the Home screen
- **THEN** the system switches to the Invitations tab with `Given` or `Not Given` active respectively
