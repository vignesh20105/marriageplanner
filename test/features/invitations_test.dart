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

  testWidgets('InvitationsScreen validates 10-digit mobile, saves Taluk, expands details, and filters/sorts by Taluk', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.invitations);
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

    // Filter bar starts near the left edge (padding 16px).
    final allChipLeft =
        tester.getTopLeft(find.widgetWithText(ChoiceChip, 'All (0)')).dx;
    expect(allChipLeft, lessThan(24));

    // Add a member via bottom-right FAB; verify <10 digit mobile is rejected.
    await tester.tap(find.byTooltip('Add Member'));
    await tester.pumpAndSettle();
    expect(find.text('Pincode'), findsNothing);
    expect(find.text('RSVP'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name *'),
      'Ramesh Kumar',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mobile Number'),
      '12345',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid 10-digit mobile number.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mobile Number'),
      '9876543210',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'District'),
      'Madurai',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Taluk'),
      'Melur',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    // Add second member in an earlier taluk alphabetically.
    await db.invitationsDao.insertMember(
      name: 'Zara Begum',
      taluk: 'Alanganallur',
    );
    await tester.pumpAndSettle();

    expect(find.text('All (2)'), findsOneWidget);
    expect(find.text('Not Given (2)'), findsOneWidget);

    // Tapping Ramesh Kumar expands dropdown showing Mobile, Taluk, District.
    expect(find.text('Taluk: '), findsNothing);
    await tester.tap(find.text('Ramesh Kumar'));
    await tester.pumpAndSettle();
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('Taluk: '), findsOneWidget);
    expect(find.text('Madurai'), findsOneWidget);

    // Sort by Taluk (A-Z) via AppBar sort menu -> Zara Begum (Alanganallur) appears before Ramesh Kumar (Melur).
    await tester.tap(find.byTooltip('Sort members'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Taluk (A-Z)').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Zara Begum')).dy,
      lessThan(tester.getTopLeft(find.text('Ramesh Kumar')).dy),
    );

    // Select Taluk chip "Melur" -> shows only Ramesh Kumar.
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Melur'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Melur'));
    await tester.pumpAndSettle();
    expect(find.text('Ramesh Kumar'), findsOneWidget);
    expect(find.text('Zara Begum'), findsNothing);

    // Reset taluk filter to All Taluks, then toggle Ramesh Kumar to Given.
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'All Taluks'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'All Taluks'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Not Given').first);
    await tester.pumpAndSettle();
    expect(find.text('Given (1)'), findsOneWidget);
    expect(find.text('Not Given (1)'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
