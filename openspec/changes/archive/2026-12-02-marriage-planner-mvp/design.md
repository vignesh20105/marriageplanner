# Design

## Context

The repository is a greenfield Flutter template (`marriageplanner`) targeting Android with Dart `^3.13.0` (verified local environment: `Flutter 3.47.0` stable, `Dart 3.13.0`). Currently `pubspec.yaml` contains only `flutter`, `cupertino_icons`, `flutter_test`, and `flutter_lints`. See `proposal.md` for motivation and capability boundaries, and `specs/` for observable functional requirements.

## Goals / Non-Goals

**Goals:**
- Provide a 100% offline, single-wedding Android architecture using `flutter_riverpod`, `drift`, `go_router`, `intl`, and Material 3.
- Separate concerns cleanly across `core`, `database`, `routing`, `theme`, `dashboard`, `expenses`, `invitations`, `todo`, `settings`, `reports`, and `backup_restore` without overengineering.
- Ensure relational integrity, schema migration safety, reactive UI updates from SQLite streams, and atomic validated local backup/restore.

**Non-Goals:**
- Network clients, cloud sync, authentication, multi-wedding isolation, household/RSVP models, pincode fields or pincode sorting, vendor entities, budget caps, countdowns, partial payments, expense notes, or task priorities/scheduling/reminders.

## Decisions

### 1. Feature-Based Directory & Layer Separation
Each module separates UI (`presentation/`), Riverpod state/logic (`application/`), and repository/data mapping (`data/`), while shared infrastructure lives in `core/`, `database/`, `routing/`, and `theme/`:

```text
lib/
  main.dart
  app.dart
  core/
    constants/          # INR currency config, default categories seed list
    errors/             # Typed database/validation/backup failures & error mapping
    utils/              # CurrencyFormatter (intl), DateFormatter, Validators
    widgets/            # Reusable Material 3 cards, confirm dialogs, modal headers
  database/
    app_database.dart   # Drift @DriftDatabase, tables, MigrationStrategy, foreign_keys pragma
    tables/             # expense_categories, expenses, invitation_members, tasks, app_settings
    daos/               # ExpensesDao, CategoriesDao, InvitationsDao, TasksDao, SettingsDao
  routing/
    app_router.dart     # GoRouter StatefulShellRoute + Settings/Reports/Categories routes
  theme/
    app_theme.dart      # Material 3 light & dark ThemeData
  features/
    dashboard/
      application/      # Dashboard summary providers
      presentation/     # HomeScreen, ExpenseSummaryCard, InvitationSummaryCard
    expenses/
      data/             # ExpenseRepository, CategoryRepository
      application/      # Expenses/Categories Riverpod providers & sort state
      presentation/     # ExpensesScreen, ExpenseFormDialog, CategoriesScreen, CategoryFormDialog
    invitations/
      data/             # InvitationRepository
      application/      # Invitations Riverpod providers, search & status filter state
      presentation/     # InvitationsScreen, MemberFormDialog, MemberListTile
    todo/
      data/             # TodoRepository
      application/      # Todos Riverpod providers
      presentation/     # TodosScreen, TaskFormDialog
    settings/
      data/             # SettingsRepository
      application/      # ThemeMode Riverpod provider
      presentation/     # SettingsScreen, AppearanceScreen
    reports/
      application/      # Reports aggregation providers
      presentation/     # ReportsScreen (Total, Category-wise, Invitation Status)
    backup_restore/
      data/             # JsonBackupService (serialization, validation, atomic restore, SAF I/O)
      application/      # BackupRestoreController provider
      presentation/     # BackupRestoreScreen
```

**Rationale:** Avoids heavy Clean Architecture boilerplate (no redundant 1-line use-case wrappers per CRUD call) while keeping SQLite queries out of widgets and keeping every module independently testable.

### 2. Compatible Dependencies (Flutter 3.47.0 / Dart 3.13.0)
- `flutter_riverpod: ^3.5.0` — reactive state management & DI (`Provider`, `StreamProvider`, `Notifier`/`AsyncNotifier`).
- `drift: ^2.35.4` & `drift_flutter: ^0.3.1` (dev: `drift_dev: ^2.35.3`, `build_runner: ^2.17.1`) — type-safe reactive SQLite persistence on Android.
- `go_router: ^18.1.5` — declarative nested navigation with `StatefulShellRoute.indexedStack`.
- `intl: ^0.20.3` — fixed INR currency (`NumberFormat.currency(locale: 'en_IN', symbol: '₹')`) and date formatting.
- `file_picker: ^13.4.1` & `path_provider: ^2.1.6` — offline Android SAF file save/open for local backup/restore without legacy external storage permissions.
- `flutter_test` (SDK) — widget tests and in-memory Drift DAO/repository tests.

### 3. SQLite / Drift Schema, Constraints, and Indexing
Enable `PRAGMA foreign_keys = ON;` in `MigrationStrategy.beforeOpen`.

- **`expense_categories`**
  - `id`: `INTEGER PRIMARY KEY AUTOINCREMENT`
  - `name`: `TEXT NOT NULL UNIQUE COLLATE NOCASE` (validated trimmed, non-empty, length 1–60)
  - `created_at`: `INTEGER NOT NULL` (UTC epoch ms)
  - *Seeded defaults on `onCreate`*: `Venue`, `Catering`, `Clothing`, `Jewelry`, `Photography`, `Decoration`, `Miscellaneous`.
- **`expenses`**
  - `id`: `INTEGER PRIMARY KEY AUTOINCREMENT`
  - `category_id`: `INTEGER NOT NULL REFERENCES expense_categories(id) ON DELETE RESTRICT`
  - `title`: `TEXT NOT NULL` (expense name, trimmed, non-empty)
  - `amount_paise`: `INTEGER NOT NULL CHECK (amount_paise > 0)` (integer minor units to prevent floating-point rounding errors)
  - `expense_date`: `TEXT NOT NULL` (`YYYY-MM-DD` local calendar date string to avoid timezone day-shift)
  - `created_at`: `INTEGER NOT NULL`
  - `updated_at`: `INTEGER NOT NULL`
  - *Indexes*: `idx_expenses_category_id(category_id)`, `idx_expenses_date(expense_date)`, `idx_expenses_amount(amount_paise)`.
- **`invitation_members`**
  - `id`: `INTEGER PRIMARY KEY AUTOINCREMENT`
  - `name`: `TEXT NOT NULL` (trimmed, non-empty)
  - `address`: `TEXT` (nullable)
  - `mobile_number`: `TEXT` (nullable)
  - `district`: `TEXT` (nullable)
  - `invitation_status`: `TEXT NOT NULL DEFAULT 'not_given' CHECK (invitation_status IN ('given', 'not_given'))`
  - `created_at`: `INTEGER NOT NULL`
  - `updated_at`: `INTEGER NOT NULL`
  - *Indexes*: `idx_invitations_status(invitation_status)`, `idx_invitations_name(name COLLATE NOCASE)`.
- **`tasks`**
  - `id`: `INTEGER PRIMARY KEY AUTOINCREMENT`
  - `title`: `TEXT NOT NULL` (trimmed, non-empty)
  - `is_completed`: `INTEGER NOT NULL DEFAULT 0` (boolean)
  - `created_at`: `INTEGER NOT NULL`
  - `updated_at`: `INTEGER NOT NULL`
  - *Indexes*: `idx_tasks_completed(is_completed, created_at)`.
- **`app_settings`**
  - `key`: `TEXT PRIMARY KEY` (e.g., `'theme_mode'`)
  - `value`: `TEXT NOT NULL` (`'system' | 'light' | 'dark'`)

**Alternative considered:** Storing `app_settings` in `SharedPreferences`. Storing it in SQLite ensures every backup/restore is a single self-contained data snapshot with zero drift between preferences and database state.

### 4. Routing & Home-to-Invitations Filter Handoff
- `StatefulShellRoute.indexedStack` hosts 4 bottom `NavigationBar` tabs:
  1. `/home` (`HomeScreen`)
  2. `/expenses` (`ExpensesScreen`)
  3. `/invitations` (`InvitationsScreen`)
  4. `/todos` (`TodosScreen`)
- Secondary pushed routes outside the shell:
  - `/expenses/categories` (`CategoriesScreen`)
  - `/settings` (`SettingsScreen`)
  - `/settings/appearance` (`AppearanceScreen`)
  - `/settings/reports` (`ReportsScreen`)
  - `/settings/backup` (`BackupRestoreScreen`)
- A Riverpod `invitationFilterProvider` (`All | Given | Not Given`) is shared between `HomeScreen` and `InvitationsScreen`. Tapping `Total Given` or `Going To (Not Given)` on Home updates `invitationFilterProvider` to `Given` or `Not Given` and switches the shell branch to `/invitations`, ensuring the selected filter is active immediately even if the Invitations tab was already mounted.

### 5. Expense Page & INR Formatting Rules
- `amount_paise` stores `round(inputRupees * 100)` as `int`; `CurrencyFormatter.formatInr(int paise)` uses `intl` `NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: ...)` (hiding `.00` when exact rupees or displaying 2 decimals when fractional paise exist).
- `ExpensesScreen` renders `Total Spent` at the top. When the expense list stream is empty, no sort selector or empty-state message/illustration is rendered in the main content area (`SizedBox.shrink()`). When one or more expenses exist, the sort selector (`Newest First`, `Oldest First`, `Highest Amount`, `Lowest Amount`) and the sorted expense list are displayed.
- Database write, constraint, and I/O errors are caught in repositories/controllers, mapped to user-safe `AppFailure` messages in `core/errors/`, and surfaced via Material 3 snackbars or inline form errors without crashing.

### 6. Offline JSON Backup & Atomic Restore
- **Format**: Schema-versioned JSON (`{ "app": "marriage_planner", "schema_version": 1, "exported_at": "<ISO-8601>", "data": { "expense_categories": [...], "expenses": [...], "invitation_members": [...], "tasks": [...], "app_settings": [...] } }`).
- **Why JSON over raw `.sqlite` file copy**: Avoids WAL `-wal`/`-shm` partial-copy pitfalls, allows strict field-by-field and foreign-key validation *before* touching the live database, and remains resilient across future Drift schema upgrades.
- **Restore flow**:
  1. Pick `.json` via `file_picker`.
  2. Parse & validate schema identifier, supported `schema_version`, types, non-empty required strings, positive expense amounts, valid status/theme enums, and referential integrity (`expense.category_id` exists in `expense_categories`).
  3. Show confirmation dialog warning that all existing local data will be replaced.
  4. Execute `db.transaction(() async { ... })`: delete existing rows in FK-safe order (`expenses` -> `expense_categories`, `invitation_members`, `tasks`, `app_settings`) and insert validated backup rows preserving IDs.
  5. Drift streams automatically emit the restored dataset across all screens, including `theme_mode`.

## Risks / Trade-offs

- **[Risk] Category deletion blocked while expenses reference it** → Mitigation: Clear snackbar/dialog message explaining how many expenses use the category so the user can edit/reassign them first.
- **[Risk] Large backup files on older Android devices** → Mitigation: Personal single-wedding datasets are small (hundreds to a few thousand rows); perform JSON encoding/decoding off the UI frame where needed (`compute`/async) and wrap restore in one SQLite transaction.
- **[Risk] Future Drift schema changes breaking older backups** → Mitigation: Versioned `backup_version` field in JSON with explicit forward/backward migration adapters in `JsonBackupService` and preserved `MigrationStrategy.onUpgrade` steps in `AppDatabase`.

## Migration Plan

1. Initialize `schemaVersion => 1` with `onCreate` creating all 5 tables, indexes, and default categories + `'theme_mode' = 'system'`.
2. Future schema updates increment `schemaVersion` and provide `MigrationStrategy.onUpgrade` using Drift's `Migrator` inside a transaction so existing local records are never dropped or overwritten.
