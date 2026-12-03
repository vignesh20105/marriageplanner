import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marriageplanner/app.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';
import 'package:marriageplanner/database/database_provider.dart';
import 'package:marriageplanner/features/backup_restore/application/backup_restore_provider.dart';
import 'package:marriageplanner/features/backup_restore/data/json_backup_service.dart';
import 'package:marriageplanner/routing/app_router.dart';

class _FakeBackupGateway implements BackupFileGateway {
  Uint8List? savedBytes;
  Uint8List? bytesToPick;
  bool cancelSave = false;

  @override
  Future<Uint8List?> pickBackupBytes() async => bytesToPick;

  @override
  Future<Uri?> saveBackupBytes({
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (cancelSave) return null;
    savedBytes = bytes;
    return Uri.file('/tmp/$fileName');
  }
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('JsonBackupService exports all 5 tables, validates strictly, and restores atomically', () async {
    final categories = await db.categoriesDao.getAllCategories();
    await db.expensesDao.insertExpense(
      categoryId: categories.first.id,
      title: 'Flower Garland',
      amountPaise: 30000,
      expenseDate: '2026-12-02',
    );
    await db.invitationsDao.insertMember(
      name: 'Divya',
      district: 'Salem',
      taluk: 'Omalur',
      invitationStatus: InvitationStatusValues.given,
    );
    await db.tasksDao.insertTask('Call caterer');
    await db.settingsDao.setSetting('theme_mode', 'dark');

    final service = JsonBackupService(db);
    final exportedJson = await service.exportToJsonString();

    // Reject corrupted or invalid backups without touching live data.
    expect(
      () => service.parseAndValidateJson('not-json'),
      throwsA(isA<BackupFailure>()),
    );
    expect(
      () => service.parseAndValidateJson(
        jsonEncode({'app': 'other_app', 'schema_version': 1, 'data': {}}),
      ),
      throwsA(isA<BackupFailure>()),
    );

    final brokenFkMap = jsonDecode(exportedJson) as Map<String, dynamic>;
    ((brokenFkMap['data'] as Map<String, dynamic>)['expenses'] as List).first['category_id'] = 99999;
    expect(
      () => service.parseAndValidateJson(jsonEncode(brokenFkMap)),
      throwsA(isA<BackupFailure>()),
    );

    // Mutate DB and restore from validated backup.
    await db.tasksDao.insertTask('Unsaved task after backup');
    final validated = service.parseAndValidateJson(exportedJson);
    await service.restoreValidatedBackup(validated);

    final restoredTasks = await db.tasksDao.getAllTasks();
    expect(restoredTasks.map((t) => t.title).toList(), ['Call caterer']);
    final restoredMembers = await db.invitationsDao.getAllMembers();
    expect(restoredMembers.first.taluk, 'Omalur');
    expect(
      await db.settingsDao.watchSetting('theme_mode').first,
      'dark',
    );
  });

  testWidgets('BackupRestoreScreen requires confirmation before overwriting data', (
    tester,
  ) async {
    final gateway = _FakeBackupGateway();
    final service = JsonBackupService(db, gateway: gateway);
    await db.tasksDao.insertTask('Original Task');
    final backupText = await service.exportToJsonString();

    await db.tasksDao.insertTask('Newer Task');
    gateway.bytesToPick = Uint8List.fromList(utf8.encode(backupText));

    final router = createAppRouter(initialLocation: AppRoutes.backupRestore);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          jsonBackupServiceProvider.overrideWithValue(service),
          appRouterProvider.overrideWithValue(router),
        ],
        child: const MarriagePlannerApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Restore Backup -> decline confirmation -> existing data untouched.
    await tester.tap(find.text('Restore Backup').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('replace all current'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect((await db.tasksDao.getAllTasks()).length, 2);

    // Tap Restore Backup -> confirm -> restored to 1 task.
    await tester.tap(find.text('Restore Backup').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();
    expect((await db.tasksDao.getAllTasks()).length, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
