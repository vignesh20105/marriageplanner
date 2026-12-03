# Design

## Context

This change refines the completed `marriage-planner-mvp` Flutter application (Flutter `3.47.0`, Dart `3.13.0`, Riverpod, Drift SQLite, GoRouter, Material 3) based on visual reference feedback without changing the core single-wedding, offline-only domain scope or adding unrequested features. See `proposal.md` and `specs/` for requirements.

## Goals / Non-Goals

**Goals:**
- Match the deep-navy (`#0F3460`) and cool slate/white visual aesthetic from the reference theme screenshot while preserving Light/Dark/System theme switching.
- Bundle the provided wedding logo for Android launcher icons, a startup splash screen, and the Home header.
- Improve usability of Home Invitation Summary (`Total`, `Given`, `Going To (Not Given)`), Expenses category filtering, compact single-line Invitation rows, wider modal popups, and offline Expense-only PDF export.

**Non-Goals:**
- Replacing the `To-Do` bottom navigation tab or adding `Add Expense` / `Add Member` top buttons to Home.
- Listing individual expense rows or invitation member rows inside the Reports UI.
- Including invitation members or invitation tables inside the exported PDF.

## Decisions

### 1. Deep-Navy & Slate Material 3 Theme (`AppTheme`)
- **Palette**:
  - Primary seed / primary color: Deep Navy `#0F3460`
  - Light scaffold background: `#F8FAFC`; card surface: `#FFFFFF` with `1px` `#E2E8F0` border; soft slate summary surface: `#EBF1F6`.
  - NavigationBar indicator tint: `#DCE6F2` with `#0F3460` active icon/label.
  - Dark mode: `ColorScheme.fromSeed(seedColor: Color(0xFF0F3460), brightness: Brightness.dark)` with consistent bordered cards.
- **Semantic Invitation Summary Tile Tokens** (stored as a small `ThemeExtension` or helper palette):
  - `Total`: slate-blue tint `#EBF1F6` / `#0F3460`
  - `Given`: soft green tint `#E8F8EE` / `#15803D`
  - `Going To (Not Given)`: soft amber tint `#FFF3E0` / `#D97706`

### 2. Logo Asset, Launcher Icon & Splash Screen
- Store the bundled logo at `assets/images/app_logo.png` (cropped cleanly from the provided icon image without black outer corners) and declare `assets/images/` in `pubspec.yaml`.
- Use `flutter_launcher_icons: ^0.14.4` (dev dependency) configured with `adaptive_icon_background: "#FFFDF4"` and `adaptive_icon_foreground` so Android home-screen icons render cleanly across circular/squircle OEM masks.
- Add `SplashScreen` at `AppRoutes.splash` (`/splash`) set as `GoRouter.initialLocation`, displaying the centered logo and navigating via `context.go(AppRoutes.home)` after `splashDurationProvider` (default `1200ms`, overrideable to `Duration.zero` in widget tests).
- Add the `28x28` rounded logo beside `Marriage Planner` in `HomeScreen`'s `AppBar`.

### 3. Home Dashboard Invitation Summary (3 Tiles)
- Replace the 2-tile row with a 3-tile row (`Total`, `Given`, `Going To (Not Given)`).
- Tapping `Total` sets `invitationFilterProvider` to `InvitationFilter.all`, tapping `Given` sets `InvitationFilter.given`, and tapping `Going To (Not Given)` sets `InvitationFilter.notGiven`, then navigates to `/invitations`.

### 4. Expenses Category Filter Bar & Dual Top Summary
- Add `selectedExpenseCategoryIdProvider` (`int?`, `null` = `All`) in `features/expenses/application/expenses_providers.dart`.
- Update `ExpensesDao.watchExpensesSorted(ExpenseSortOrder sort, {int? categoryId})` to support optional `where(expenses.categoryId.equals(categoryId))` filtering.
- Render a left-aligned horizontal `SingleChildScrollView(scrollDirection: Axis.horizontal)` strip of `ChoiceChip`s (`All`, followed by all defined categories) whenever `allExpensesCount > 0`.
- Keep the existing `Total Spent` overall figure always visible in the top card; when `selectedCategoryId != null`, display `<CategoryName> Spent` beside/below `Total Spent` in the same top card.
- Preserve completely blank content area below the header when zero expenses exist in the database.

### 5. Invitations Left-Aligned Bar & Compact Single-Line Member Row
- Replace centered `Wrap` on `InvitationsScreen` with `Align(alignment: Alignment.centerLeft, child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(...)))`.
- Replace multi-line member cards with a single-line `Card` row (`Padding` + `Row`):
  - `Expanded(child: Text(member.name, maxLines: 1, overflow: TextOverflow.ellipsis))`
  - Compact status toggle button (`FilledButton.tonal` when `given`, `OutlinedButton` when `not_given`) displaying `'Given'` or `'Not Given'`; tapping immediately calls `setStatus` (`not_given` <-> `given`).
  - `PopupMenuButton<String>` (`Icons.more_vert`) offering `Edit` (opening `MemberFormDialog` with `Name`, `Address`, `Mobile Number`, `District`) and `Delete`.

### 6. Wider Modal Dialogs
- Configure `AppDialog` / dialog wrappers in `ExpenseFormDialog`, `CategoryFormDialog`, `MemberFormDialog`, `TaskFormDialog`, and `showConfirmDialog` with `insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24)` and `ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: SizedBox(width: double.maxFinite, child: ...))`.

### 7. Offline Expense-Only PDF Export (`ReportsScreen`)
- Add `pdf: ^3.13.1` to `pubspec.yaml`.
- Create `ExpensePdfService` under `lib/features/reports/data/expense_pdf_service.dart` with an injectable `PdfExportGateway` (defaulting to `FilePicker.saveFile(..., mimeType: 'application/pdf')`).
- **Font/Currency note**: Built-in PDF Helvetica lacks the `₹` (`U+20B9`) glyph, so the PDF formats INR amounts using `Rs. ` with `en_IN` Indian digit grouping (`Rs. 1,25,000`) to guarantee crisp rendering in all offline Android PDF viewers without bundling large custom font assets.
- The PDF contains **only** the Wedding Expense Report header, generated date, `Total Spent`, and a table of itemized expenses (`Date`, `Expense Name`, `Category`, `Amount`) ordered newest-first—and **excludes** all invitation member records and invitation status counts.
- `ReportsScreen` keeps its existing summary cards (`Total Expense Report`, `Category-Wise Expense Report`, `Invitation Status Report`) without listing individual expense or member rows, and adds a prominent `Download PDF` button.

## Risks / Trade-offs

- **[Risk] Provided `.jpg` icon has black outer corners around a rounded square** → Mitigation: Strip/crop outer black padding or pad onto `#FFFDF4` cream background when saving `assets/images/app_logo.png` so splash screen, AppBar, and Android adaptive icons have zero dark corner artifacts.
- **[Risk] Splash screen timer creates pending `FakeAsync` timer in widget tests** → Mitigation: Expose `splashDurationProvider` defaulting to `const Duration(milliseconds: 1200)` and override it in widget tests (or verify both splash visibility and transition cleanly).
