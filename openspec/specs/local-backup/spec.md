# local-backup Specification

## Purpose

Enables completely offline local backup creation and validated, confirmation-guarded restoration of all wedding data and application settings.

## Requirements

### Requirement: Offline backup export includes all entities and settings
The system SHALL export a local, versioned backup file containing all `expense_categories`, `expenses`, `invitation_members`, `tasks`, and `app_settings` using Android's local file save dialog without network access.

#### Scenario: Creating a local backup
- **WHEN** the user initiates "Create Backup" and selects a destination via the Android file dialog
- **THEN** the system writes a complete, schema-versioned JSON backup file containing all categories, expenses, invitation members, tasks, and appearance settings and reports success

#### Scenario: Canceling backup destination picker
- **WHEN** the user cancels the Android save file dialog
- **THEN** the system aborts the export cleanly with no data modified and no error crash

### Requirement: Backup file validation before restore
The system SHALL validate any selected backup file before modifying local data, verifying valid JSON format, expected application identifier, supported backup schema version, required collection keys, field types, and relational integrity (every expense references a valid category in the backup).

#### Scenario: Invalid or corrupted backup file selected
- **WHEN** the user selects a non-JSON file, corrupted file, unsupported future backup version, or file with missing/invalid records or broken category references
- **THEN** the system rejects the file with a clear validation error message and leaves all existing local data completely untouched

### Requirement: Confirmation-guarded atomic restore prevents accidental data loss
The system SHALL require explicit user confirmation warning that current data will be replaced before executing a restore, and SHALL apply the restore inside a single atomic database transaction so partial restores cannot occur.

#### Scenario: User cancels restore confirmation
- **WHEN** a valid backup file is validated and the user declines the overwrite confirmation dialog
- **THEN** the system cancels the restore and preserves all existing local data

#### Scenario: Successful atomic restore
- **WHEN** the user confirms restoring a validated backup file
- **THEN** the system replaces all categories, expenses, invitation members, tasks, and settings in a single database transaction, refreshes reactive UI state (including appearance theme), and rolls back cleanly if any database write fails
