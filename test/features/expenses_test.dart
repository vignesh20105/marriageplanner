import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marriageplanner/app.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/database_provider.dart';
import 'package:marriageplanner/features/expenses/data/category_repository.dart';
import 'package:marriageplanner/routing/app_router.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('CategoryRepository enforces uniqueness and protects referenced categories', () async {
    final repo = CategoryRepository(db.categoriesDao);
    final customId = await repo.createCategory('Music');

    await expectLater(
      () => repo.createCategory('  music  '),
      throwsA(isA<ValidationFailure>()),
    );

    await db.expensesDao.insertExpense(
      categoryId: customId,
      title: 'DJ',
      amountPaise: 100000,
      expenseDate: '2026-12-02',
    );

    await expectLater(
      () => repo.deleteCategory(customId),
      throwsA(isA<ValidationFailure>()),
    );
  });

  testWidgets('ExpensesScreen shows blank when empty, wide dialog, category filter bar, dual summary, and sort', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.expenses);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appRouterProvider.overrideWithValue(router),
        ],
        child: const MarriagePlannerApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Empty state shows Total Spent, Edit Category button, category filter bar, and "No records found".
    expect(find.text('Total Spent'), findsOneWidget);
    expect(find.text('₹0'), findsOneWidget);
    expect(find.text('Edit Category'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'All'), findsOneWidget);
    expect(find.text('No records found'), findsOneWidget);

    // Add an expense via wider modal popup (no Notes field).
    await tester.tap(find.byTooltip('Add Expense'));
    await tester.pumpAndSettle();
    expect(find.text('Notes'), findsNothing);

    final dialogSize = tester.getSize(find.byType(AlertDialog));
    expect(dialogSize.width, greaterThan(340));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Expense Name'),
      'Sangeet Hall',
    );
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Venue').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '2000',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    // Add second expense in Catering.
    final categories = await db.categoriesDao.getAllCategories();
    final catering = categories.firstWhere((c) => c.name == 'Catering');
    await db.expensesDao.insertExpense(
      categoryId: catering.id,
      title: 'Catering Advance',
      amountPaise: 500000,
      expenseDate: '2026-12-01',
    );
    await tester.pumpAndSettle();

    // Total Spent is ₹7,000 and sorting works under All.
    expect(find.text('₹7,000'), findsOneWidget);
    await tester.tap(find.text('Newest First'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Highest Amount').last);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Catering Advance')).dy,
      lessThan(tester.getTopLeft(find.text('Sangeet Hall')).dy),
    );

    // Filter by Venue -> displays both Total Spent (₹7,000) and Venue Spent (₹2,000).
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Venue'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Venue'));
    await tester.pumpAndSettle();
    expect(find.text('Total Spent'), findsOneWidget);
    expect(find.text('Venue Spent'), findsOneWidget);
    expect(find.text('₹7,000'), findsOneWidget);
    expect(find.text('Sangeet Hall'), findsOneWidget);
    expect(find.text('Catering Advance'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
