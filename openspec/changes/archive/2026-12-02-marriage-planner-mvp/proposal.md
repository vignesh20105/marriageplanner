# Proposal

## Why

Planning a personal wedding involves tracking expenses, managing an individual invitation list, coordinating tasks, and reviewing summaries without relying on internet connectivity, cloud accounts, or bloated event-planning tools. Marriage Planner provides a focused, single-user, offline-first Android application built around one wedding per installation with full local persistence and offline backup/restore.

## What Changes

- Introduce the greenfield **Marriage Planner** offline Android Flutter application managing a single wedding per installation.
- Add **Expense Management** and **Expense Categories** using fixed INR (`₹`) currency formatting, supporting category creation/editing, modal expense entry (`Expense Name`, `Category`, `Amount`, `Date` defaulting to today, no notes), sorting (`Newest First`, `Oldest First`, `Highest Amount`, `Lowest Amount`), Total Spent header, and a completely blank main area when no expenses exist.
- Add **Invitation Management** for individual members (`Name` required, optional `Address`, `Mobile Number`, `District`, and `Given` / `Not Given` status), featuring search by name, live counts and filters (`All`, `Given`, `Not Given`), and one-tap status toggling between `Given` and `Not Given`.
- Add a **Home Dashboard** showing Total Spent with an expandable category-wise breakdown, Invitation Summary (`Total Given` and `Going To (Not Given)`) with direct filter-preselected navigation to Invitations, and a top-right Settings icon.
- Add a minimal **To-Do Management** module with add, edit, delete, separate `Pending` and `Completed` sections, and checkbox toggling in both directions.
- Add **Settings** with **Appearance** (`Light Mode`, `Dark Mode`, `System Default`), a separate **Reports** screen (total expense, category-wise expense, and invitation status reports), and **Local Backup and Restore** covering all data and settings offline.
- Explicitly exclude unrequested scope: no multiple wedding profiles, household invitations, RSVP tracking, vendor management, wedding countdown, budget caps, partial/installment payments, expense notes, task priorities/reminders/scheduling, or cloud/network features.

## Capabilities

### New Capabilities

- `home-dashboard`: Home overview displaying Total Spent with an expandable category breakdown, Invitation Summary (`Total Given`, `Going To (Not Given)`) that navigates directly to filtered invitations, and Settings navigation.
- `expense-management`: Expense page showing Total Spent, a blank main area when empty, sortable expense records when populated, and an Add/Edit/Delete modal with INR formatting and no notes.
- `expense-categories`: Expense category creation, editing, pre-seeded defaults, and deletion protection when referenced by existing expenses.
- `invitation-management`: Individual invitation member list with name search, status counts and filters (`All`, `Given`, `Not Given`), one-tap status toggle, and Add/Edit/Delete member modals.
- `todo-management`: Simple local task management with separate Pending and Completed lists and bidirectional checkbox completion toggling.
- `appearance-settings`: Settings hub and persisted Material 3 theme mode selection (`Light Mode`, `Dark Mode`, `System Default`).
- `reports`: Offline reports screen inside Settings presenting total expenses, category-wise expenses, and invitation status breakdowns.
- `local-backup`: Offline JSON backup export and validated, confirmation-guarded transactional restore covering expenses, categories, invitation members, tasks, and appearance settings.

### Modified Capabilities

<!-- None: greenfield project with no existing capabilities in openspec/specs/. -->

## Impact

- **Dependencies**: Adds `flutter_riverpod`, `drift`, `drift_flutter`, `go_router`, `intl`, `file_picker`, `path_provider` (runtime) and `drift_dev`, `build_runner` (dev) to `pubspec.yaml`.
- **Application Structure**: Introduces a feature-based Flutter architecture under `lib/` separating `core`, `database`, `routing`, `theme`, `dashboard`, `expenses`, `invitations`, `todo`, `settings`, `reports`, and `backup_restore`.
- **Local Persistence**: Establishes an offline SQLite database via Drift with schema migrations, foreign-key integrity, indexes, and unit/widget test coverage via `flutter_test`.
