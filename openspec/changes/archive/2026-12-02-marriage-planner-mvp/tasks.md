# Tasks

## 1. Project Dependencies & Feature Structure
*(No prior dependencies)*

- [x] 1.1 Update `pubspec.yaml` with `flutter_riverpod`, `drift`, `drift_flutter`, `go_router`, `intl`, `file_picker`, `path_provider`, `drift_dev`, and `build_runner`, run `flutter pub get`, and verify dependency resolution succeeds without conflicts
- [x] 1.2 Scaffold feature-based directory structure under `lib/` (`core`, `database`, `routing`, `theme`, `features/dashboard`, `features/expenses`, `features/invitations`, `features/todo`, `features/settings`, `features/reports`, `features/backup_restore`) and verify `flutter analyze` passes

## 2. Core Utilities, Material 3 Theme & Drift Database
*(Depends on: Section 1)*

- [x] 2.1 Implement `core/` INR currency formatter (`intl`), local date formatter, form validators, `AppFailure` error types, and reusable Material 3 shared widgets/dialogs, and verify unit tests pass via `flutter test`
- [x] 2.2 Implement Drift tables (`expense_categories`, `expenses`, `invitation_members`, `tasks`, `app_settings`), indexes, `CHECK` constraints, `PRAGMA foreign_keys = ON`, `onCreate` default category/setting seeding, and `onUpgrade` migration scaffold, then run `dart run build_runner build --delete-conflicting-outputs` and verify code generation succeeds
- [x] 2.3 Implement Drift DAOs (`CategoriesDao`, `ExpensesDao`, `InvitationsDao`, `TasksDao`, `SettingsDao`) with reactive `watch*` streams and verify DAO CRUD, FK delete restriction, seeding, and migration data-preservation tests pass against an in-memory SQLite database via `flutter test`
- [x] 2.4 Implement Material 3 `AppTheme` (light/dark) and `GoRouter` (`StatefulShellRoute.indexedStack` for Home, Expenses, Invitations, To-Do plus secondary routes for Categories, Settings, Appearance, Reports, Backup & Restore) wired with Riverpod `ProviderScope`, and verify navigation/shell widget tests pass via `flutter test`

## 3. Expense Categories & Expense Management
*(Depends on: Section 2)*

- [x] 3.1 Implement `CategoryRepository`, Riverpod providers, `CategoriesScreen`, and `CategoryFormDialog` (create, edit, case-insensitive uniqueness validation, delete blocked when referenced by expenses, user-friendly DB error handling), and verify repository and widget tests pass via `flutter test`
- [x] 3.2 Implement `ExpenseRepository`, Riverpod providers (total spent, sort options: `Newest First`, `Oldest First`, `Highest Amount`, `Lowest Amount`), `ExpensesScreen` (Total Spent header, completely blank main area with no empty-state text or sort bar when empty, sort control + sortable list when populated, category management button, FAB), and `ExpenseFormDialog` (`Expense Name`, `Category`, `Amount`, `Date` defaulting to today, no notes, edit/delete support), and verify unit and widget tests pass via `flutter test`

## 4. Invitation Management
*(Depends on: Section 2)*

- [x] 4.1 Implement `InvitationRepository` and Riverpod providers (member CRUD, search by name, status filter `All` / `Given` / `Not Given`, live counts, one-tap status toggle, no pincode/household/RSVP fields), and verify repository and state unit tests pass via `flutter test`
- [x] 4.2 Implement `InvitationsScreen` (top search bar, `All` / `Given` / `Not Given` summary/filter controls, member list with direct `Given`/`Not Given` toggle, bottom-right Add Member FAB) and `MemberFormDialog` (`Name` required; `Address`, `Mobile Number`, `District` optional; edit/delete), and verify widget tests pass via `flutter test`

## 5. Home Dashboard
*(Depends on: Sections 2, 3, 4)*

- [x] 5.1 Implement Dashboard providers and `HomeScreen` featuring Expense Summary (`Total Spent` with default-collapsed expandable category-wise INR breakdown), Invitation Summary (`Total Given` and `Going To (Not Given)` tapping directly into filtered Invitations), and top-right Settings icon, and verify widget tests (expand/collapse + filter deep-link navigation + omitted countdown/budget check) pass via `flutter test`

## 6. To-Do Management
*(Depends on: Section 2)*

- [x] 6.1 Implement `TodoRepository`, Riverpod providers, `TodosScreen`, and `TaskFormDialog` (add/edit/delete, separated `Pending` and `Completed` sections, bidirectional checkbox completion toggle, no priorities/reminders/scheduling), and verify unit and widget tests pass via `flutter test`

## 7. Settings, Appearance, Reports & Local Backup/Restore
*(Depends on: Sections 2, 3, 4, 6)*

- [x] 7.1 Implement `SettingsRepository`, `SettingsScreen` (three options: `Appearance`, `Reports`, `Backup and Restore`), and `AppearanceScreen` (`Light Mode`, `Dark Mode`, `System Default` persisted in `app_settings` and reflected immediately in `MaterialApp.router`), and verify persistence and theme-switching tests pass via `flutter test`
- [x] 7.2 Implement `ReportsScreen` and aggregation providers displaying `Total Expense`, `Category-Wise Expense` breakdown in INR, and `Invitation Status` counts (total, `Given`, `Not Given`, zero-safe), and verify provider and widget tests pass via `flutter test`
- [x] 7.3 Implement `JsonBackupService` (schema-versioned JSON export of all 5 tables, strict pre-restore validation of structure/types/enums/category FKs, atomic transactional restore) and `BackupRestoreScreen` (Android SAF file save/pick + overwrite confirmation dialog + error feedback), and verify backup serialization, validation rejection, and atomic restore rollback tests pass via `flutter test`

## 8. End-to-End Verification
*(Depends on: Sections 3, 4, 5, 6, 7)*

- [x] 8.1 Run `flutter analyze` and the full `flutter test` suite across all modules and confirm zero analyzer warnings and 100% passing tests
- [x] 8.2 Verify `flutter build apk --debug` succeeds offline and inspect `android/` configuration for zero unnecessary network/storage permissions
