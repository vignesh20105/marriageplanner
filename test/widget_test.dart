import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marriageplanner/app.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';
import 'package:marriageplanner/database/database_provider.dart';
import 'package:marriageplanner/features/dashboard/presentation/splash_screen.dart';
import 'package:marriageplanner/routing/app_router.dart';
import 'package:marriageplanner/theme/app_theme.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp({String initialLocation = AppRoutes.home}) {
    final router = createAppRouter(initialLocation: initialLocation);
    addTearDown(router.dispose);
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appRouterProvider.overrideWithValue(router),
        splashDurationProvider.overrideWithValue(Duration.zero),
      ],
      child: const MarriagePlannerApp(),
    );
  }

  testWidgets('Splash screen displays logo and transitions to Home with navy theme', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(initialLocation: AppRoutes.splash));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Marriage Planner'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    final theme = Theme.of(tester.element(find.text('Marriage Planner')));
    expect(theme.colorScheme.primary, AppTheme.navyPrimary);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('Shell navigation switches tabs and Home omits excluded widgets', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Expense Summary'), findsOneWidget);
    expect(find.text('Invitation Summary'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Given'), findsOneWidget);
    expect(find.text('Not Given'), findsOneWidget);

    expect(find.textContaining('Countdown'), findsNothing);
    expect(find.textContaining('Budget'), findsNothing);

    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();
    expect(find.text('Total Spent'), findsOneWidget);

    await tester.tap(find.text('Invitations'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.text('To-Do'));
    await tester.pumpAndSettle();
    expect(find.text('No tasks added yet.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('Home expands categories and deep-links Total/Given/Not Given filters', (
    tester,
  ) async {
    final categories = await db.categoriesDao.getAllCategories();
    final venue = categories.firstWhere((c) => c.name == 'Venue');
    await db.expensesDao.insertExpense(
      categoryId: venue.id,
      title: 'Hall',
      amountPaise: 1500000,
      expenseDate: '2026-12-02',
    );
    await db.invitationsDao.insertMember(
      name: 'Kiran',
      invitationStatus: InvitationStatusValues.given,
    );
    await db.invitationsDao.insertMember(
      name: 'Meera',
      invitationStatus: InvitationStatusValues.notGiven,
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Collapsed by default.
    expect(find.text('Venue'), findsNothing);
    expect(find.text('₹15,000'), findsOneWidget);

    // Expand category breakdown.
    await tester.tap(find.text('Category Breakdown'));
    await tester.pumpAndSettle();
    expect(find.text('Venue'), findsOneWidget);
    expect(find.text('Catering'), findsOneWidget);

    // Tap Total -> navigates to Invitations with All filter active.
    await tester.scrollUntilVisible(
      find.text('Total'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Total'));
    await tester.pumpAndSettle();
    expect(find.text('Kiran'), findsOneWidget);
    expect(find.text('Meera'), findsOneWidget);

    // Back to Home and tap Given -> navigates to Invitations with Given filter active.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Given'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Given'));
    await tester.pumpAndSettle();
    expect(find.text('Kiran'), findsOneWidget);
    expect(find.text('Meera'), findsNothing);

    // Back to Home and tap Not Given.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Not Given'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not Given'));
    await tester.pumpAndSettle();
    expect(find.text('Meera'), findsOneWidget);
    expect(find.text('Kiran'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('Settings navigates to Appearance and Reports with Download PDF without listing items', (
    tester,
  ) async {
    final categories = await db.categoriesDao.getAllCategories();
    await db.expensesDao.insertExpense(
      categoryId: categories.first.id,
      title: 'Unique Stage Item',
      amountPaise: 250000,
      expenseDate: '2026-12-02',
    );
    await db.invitationsDao.insertMember(
      name: 'Unique Member Arjun',
      invitationStatus: InvitationStatusValues.given,
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Backup and Restore'), findsOneWidget);

    // Appearance: switch to Dark Mode and verify persistence in SQLite.
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();
    final savedSettings = await db.settingsDao.getAllSettings();
    expect(
      savedSettings.firstWhere((s) => s.key == 'theme_mode').value,
      'dark',
    );
    expect(
      Theme.of(tester.element(find.text('Dark Mode'))).brightness,
      Brightness.dark,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Reports: summary cards + Download PDF present; individual records NOT listed.
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Total Expense Report'), findsOneWidget);
    expect(find.text('Category-Wise Expense Report'), findsOneWidget);
    expect(find.text('Download PDF'), findsOneWidget);
    expect(find.text('₹2,500'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Invitation Status Report'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Invitation Status Report'), findsOneWidget);
    expect(find.text('Unique Stage Item'), findsNothing);
    expect(find.text('Unique Member Arjun'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
