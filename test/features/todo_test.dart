import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marriageplanner/app.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/database_provider.dart';
import 'package:marriageplanner/routing/app_router.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('TodosScreen adds tasks, separates Pending/Completed, and toggles back', (
    tester,
  ) async {
    final router = createAppRouter(initialLocation: AppRoutes.todos);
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

    await tester.tap(find.byTooltip('Add Task'));
    await tester.pumpAndSettle();
    expect(find.text('Priority'), findsNothing);
    expect(find.text('Reminder'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Task Title'),
      'Collect marriage certificate',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    expect(find.text('Pending (1)'), findsOneWidget);
    expect(find.text('Completed (0)'), findsOneWidget);

    // Complete task.
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('Pending (0)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);

    // Move back to pending.
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('Pending (1)'), findsOneWidget);
    expect(find.text('Completed (0)'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
