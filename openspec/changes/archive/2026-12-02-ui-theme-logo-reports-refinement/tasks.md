# Tasks

## 1. Dependencies, Logo Asset & Android Launcher Icon
*(No prior dependencies)*

- [x] 1.1 Prepare `assets/images/app_logo.png` from the provided icon artwork (removing black outer corners against `#FFFDF4` cream), register `assets/images/` in `pubspec.yaml`, add `pdf: ^3.13.1` and `flutter_launcher_icons: ^0.14.4`, run `flutter pub get`, and verify asset and package resolution succeed
- [x] 1.2 Generate Android adaptive and legacy launcher icons (`flutter_launcher_icons`) using `assets/images/app_logo.png` and `#FFFDF4` background, and verify generated mipmap resources exist under `android/app/src/main/res/`

## 2. Deep-Navy Theme, Splash Screen & Home Dashboard Refinements
*(Depends on: Section 1)*

- [x] 2.1 Update `AppTheme` (`lib/theme/app_theme.dart`) to the deep-navy (`#0F3460`) and cool-slate/white Material 3 palette with semantic summary tile colors (`Total`, `Given`, `Going To (Not Given)`) and matching dark theme, and verify `flutter analyze` passes
- [x] 2.2 Implement `SplashScreen` (`lib/features/dashboard/presentation/splash_screen.dart`), wire `AppRoutes.splash` as `GoRouter` initial route in `lib/routing/app_router.dart`, and add the logo icon to `HomeScreen` AppBar, verifying splash transition and Home header logo widget tests pass via `flutter test`
- [x] 2.3 Update `HomeScreen` Invitation Summary to display `Total`, `Given`, and `Going To (Not Given)` cards with semantic tints and deep-links to Invitations (`All`, `Given`, `Not Given`), and verify Home dashboard widget tests pass via `flutter test`

## 3. Expenses Category Bar & Wider Modal Dialogs
*(Depends on: Section 2)*

- [x] 3.1 Add `selectedExpenseCategoryIdProvider`, category-filtered stream support in `ExpensesDao` / `ExpenseRepository`, left-aligned horizontal category filter chips (`All` + categories), and dual top summary (`Total Spent` + `<Category> Spent` when filtered) on `ExpensesScreen` while preserving empty blank state and 4 sort modes, and verify unit and widget tests pass via `flutter test`
- [x] 3.2 Update `ExpenseFormDialog`, `CategoryFormDialog`, `MemberFormDialog`, `TaskFormDialog`, and `showConfirmDialog` to use wider horizontal modal sizing (`insetPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 24)` and `maxWidth: 520`), and verify dialog layout tests pass via `flutter test`

## 4. Invitations Left-Aligned Bar & Compact Single-Line Member Rows
*(Depends on: Section 3)*

- [x] 4.1 Update `InvitationsScreen` so the `All` / `Given` / `Not Given` filter bar aligns from the left edge and each member renders in a compact single-line row (`Name` + adjacent `Not Given`/`Given` status button + 3-dot `Edit`/`Delete` menu), and verify search, filter, one-tap status change, edit, and delete widget tests pass via `flutter test`

## 5. Offline Expense-Only PDF Report Export
*(Depends on: Section 2)*

- [x] 5.1 Implement `ExpensePdfService` (`lib/features/reports/data/expense_pdf_service.dart`) generating a valid offline PDF containing only the Wedding Expense Report (`Total Spent` and itemized expenses table without invitation members) and exporting via Android SAF, and verify unit tests (non-empty bytes, zero-expense handling, no invitation data) pass via `flutter test`
- [x] 5.2 Add the `Download PDF` action to `ReportsScreen` while keeping only summary cards on screen (no itemized expense or invitation lists in the UI), and verify `ReportsScreen` widget tests pass via `flutter test`

## 6. End-to-End Verification
*(Depends on: Sections 2, 3, 4, 5)*

- [x] 6.1 Run `flutter analyze`, full `flutter test`, and `flutter build apk --debug` and confirm zero analyzer warnings, 100% passing tests, and clean APK build
