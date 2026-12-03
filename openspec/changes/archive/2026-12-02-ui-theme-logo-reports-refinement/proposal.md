# Proposal

## Why

The initial Marriage Planner MVP works end-to-end, and user visual review surfaced targeted UI, branding, filtering, and reporting refinements: matching the deep-navy Material 3 palette from the reference design, integrating the custom wedding logo and splash screen, surfacing total/given/not-given invitation counts on Home, adding a left-aligned category filter bar on Expenses, making Invitation rows compact single-line entries, widening modal dialogs, and adding offline Expense-only PDF export from Reports.

## What Changes

- Apply a **Deep Navy (`#0F3460`) and cool slate/white Material 3 color theme** matching the reference theme screenshot, with semantic tinted summary surfaces (slate-blue `Total`, soft green `Given`, soft amber `Going To (Not Given)`), while preserving the existing 4 bottom tabs (`Home`, `Expenses`, `Invitations`, `To-Do`) and top-right Settings icon.
- Integrate the provided **Marriage Planner logo asset** across the Android launcher icon, a dedicated **Splash Screen** shown on launch, and the **Home AppBar** next to the `Marriage Planner` title.
- Update the **Home Invitation Summary** to display three interactive tiles: `Total` (total members), `Given`, and `Going To (Not Given)`, navigating directly to Invitations with `All`, `Given`, or `Not Given` preselected.
- Add a **left-aligned horizontal category filter bar** (`All` + categories) to the **Expenses** tab; when a specific category is selected, display both overall `Total Spent` and the selected category's spent total at the top while keeping the existing sort selector (`Newest First`, `Oldest First`, `Highest Amount`, `Lowest Amount`).
- Refine the **Invitations** tab so the filter bar aligns from the left edge and each member renders on a **single compact line** (`Name` + direct `Not Given`/`Given` status button defaulting to `Not Given` and toggling to `Given` on click + 3-dot `Edit`/`Delete` menu).
- Make **all form and confirmation modal dialogs wider** on mobile viewports instead of narrow centered boxes.
- Add an offline **Download PDF** option on the **Reports** page while keeping only high-level summary cards on screen (no individual expense or member lists in the Reports UI); the exported PDF lists **expenses alone** (itemized expenses and total spent) and excludes invitation members.

## Capabilities

### New Capabilities

- `app-branding-theme`: Deep-navy/slate Material 3 theme, bundled wedding logo asset, Android launcher icon, launch splash screen, and Home header logo.
- `home-dashboard-summary`: Three-card Invitation Summary (`Total`, `Given`, `Going To (Not Given)`) on Home with semantic tinting and direct filter navigation.
- `expenses-category-filter`: Left-aligned horizontal category filter bar on Expenses showing both overall `Total Spent` and category-wise spent when filtered while keeping existing sorting.
- `invitations-compact-layout`: Left-aligned status filter bar and compact single-line member row with direct `Not Given`/`Given` button and 3-dot Edit/Delete menu.
- `modal-dialog-sizing`: Wider responsive modal dialog layout across all add/edit/confirm popups.
- `reports-pdf-export`: Offline PDF expense report generation and local SAF export from the Reports page containing itemized expenses and total spent without invitation members.

### Modified Capabilities

<!-- None: marriage-planner-mvp has not yet been archived into openspec/specs/. -->

## Impact

- **Assets & Android**: Adds bundled logo image under `assets/images/`, updates `android/app/src/main/res/` launcher icons (via `flutter_launcher_icons`), and registers the asset in `pubspec.yaml`.
- **Dependencies**: Adds `pdf: ^3.13.1` (runtime) for offline PDF creation and `flutter_launcher_icons: ^0.14.4` (dev) for Android icon generation.
- **UI & Routing**: Updates `AppTheme`, `app_router.dart` (splash route `/splash` -> `/home`), `HomeScreen`, `ExpensesScreen`, `InvitationsScreen`, `ReportsScreen`, and modal dialog widgets, plus matching unit and widget tests.
