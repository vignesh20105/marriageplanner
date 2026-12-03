# app-branding-theme Specification

## Purpose

Applies the deep-navy and slate Material 3 visual theme matching the reference UI, integrates the custom Marriage Planner logo as the Android launcher icon and Home header icon, and presents a branded splash screen on startup.

## Requirements

### Requirement: Deep-navy and slate Material 3 theme palette
The system SHALL use a deep-navy (`#0F3460`) primary color with cool off-white/slate surfaces, clean bordered cards, and a cohesive dark-mode counterpart, while respecting the persisted `Light Mode`, `Dark Mode`, and `System Default` preference.

#### Scenario: Viewing the app in Light Mode
- **WHEN** the application renders in Light Mode
- **THEN** primary actions, headings, and active navigation indicators use deep navy (`#0F3460`) over a cool light-slate background with bordered white cards

### Requirement: Bundled logo used for launcher icon, splash screen, and Home header
The system SHALL bundle the provided Marriage Planner logo image, configure it as the Android launcher icon, display it on a dedicated startup splash screen before transitioning to Home, and display it beside the `Marriage Planner` title in the Home AppBar.

#### Scenario: Application launches with splash screen
- **WHEN** the user launches the application
- **THEN** the system displays the Splash screen featuring the Marriage Planner logo and automatically transitions to the Home screen

#### Scenario: Home AppBar displays app logo
- **WHEN** the user views the Home screen
- **THEN** the Marriage Planner logo appears to the left of the `Marriage Planner` title in the top AppBar
