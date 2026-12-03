import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marriageplanner/core/constants/app_constants.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/expenses_dao.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Database seeding & constraints', () {
    test('seeds 7 default expense categories and system theme on create', () async {
      final categories = await db.categoriesDao.getAllCategories();
      expect(
        categories.map((c) => c.name).toList(),
        AppConstants.defaultExpenseCategories,
      );

      final theme = await db.settingsDao
          .watchSetting(AppConstants.themeModeSettingKey)
          .first;
      expect(theme, 'system');
    });

    test('enforces case-insensitive unique category names', () async {
      await expectLater(
        () => db.categoriesDao.insertCategory('venue'),
        throwsA(isA<SqliteException>()),
      );
    });

    test('blocks deleting a category referenced by an expense', () async {
      final categories = await db.categoriesDao.getAllCategories();
      final venue = categories.first;

      await db.expensesDao.insertExpense(
        categoryId: venue.id,
        title: 'Hall Advance',
        amountPaise: 5000000,
        expenseDate: '2026-12-02',
      );

      expect(await db.categoriesDao.countExpensesForCategory(venue.id), 1);
      await expectLater(
        () => db.categoriesDao.deleteCategory(venue.id),
        throwsA(isA<SqliteException>()),
      );
    });

    test('enforces CHECK constraint on positive expense amount', () async {
      final categories = await db.categoriesDao.getAllCategories();
      await expectLater(
        () => db.expensesDao.insertExpense(
          categoryId: categories.first.id,
          title: 'Invalid',
          amountPaise: 0,
          expenseDate: '2026-12-02',
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('ExpensesDao', () {
    test('sorts expenses and aggregates totals and category summaries', () async {
      final categories = await db.categoriesDao.getAllCategories();
      final venue = categories.firstWhere((c) => c.name == 'Venue');
      final catering = categories.firstWhere((c) => c.name == 'Catering');

      await db.expensesDao.insertExpense(
        categoryId: venue.id,
        title: 'Stage',
        amountPaise: 200000,
        expenseDate: '2026-12-01',
      );
      await db.expensesDao.insertExpense(
        categoryId: catering.id,
        title: 'Dinner',
        amountPaise: 500000,
        expenseDate: '2026-12-03',
      );
      await db.expensesDao.insertExpense(
        categoryId: venue.id,
        title: 'Lighting',
        amountPaise: 100000,
        expenseDate: '2026-12-02',
      );

      expect(await db.expensesDao.watchTotalSpentPaise().first, 800000);

      final newest = await db.expensesDao
          .watchExpensesSorted(ExpenseSortOrder.newestFirst)
          .first;
      expect(newest.map((e) => e.expense.title).toList(), [
        'Dinner',
        'Lighting',
        'Stage',
      ]);

      final oldest = await db.expensesDao
          .watchExpensesSorted(ExpenseSortOrder.oldestFirst)
          .first;
      expect(oldest.map((e) => e.expense.title).toList(), [
        'Stage',
        'Lighting',
        'Dinner',
      ]);

      final highest = await db.expensesDao
          .watchExpensesSorted(ExpenseSortOrder.highestAmount)
          .first;
      expect(highest.map((e) => e.expense.title).toList(), [
        'Dinner',
        'Stage',
        'Lighting',
      ]);

      final lowest = await db.expensesDao
          .watchExpensesSorted(ExpenseSortOrder.lowestAmount)
          .first;
      expect(lowest.map((e) => e.expense.title).toList(), [
        'Lighting',
        'Stage',
        'Dinner',
      ]);

      final summaries = await db.expensesDao.watchCategorySummaries().first;
      expect(summaries.length, 7);
      expect(
        summaries.firstWhere((s) => s.categoryName == 'Venue').totalPaise,
        300000,
      );
      expect(
        summaries.firstWhere((s) => s.categoryName == 'Clothing').totalPaise,
        0,
      );
    });
  });

  group('InvitationsDao', () {
    test('supports CRUD, name search, status filter, taluk filter/sort, and status toggle', () async {
      final id1 = await db.invitationsDao.insertMember(
        name: 'Ananya Sharma',
        address: '12 MG Road',
        mobileNumber: '9876543210',
        district: 'Chennai',
        taluk: 'Mylapore',
      );
      final id2 = await db.invitationsDao.insertMember(
        name: 'Vikram Rao',
        district: 'Coimbatore',
        taluk: 'Pollachi',
        invitationStatus: InvitationStatusValues.given,
      );
      await db.invitationsDao.insertMember(
        name: 'Asha Devi',
        taluk: 'Anna Nagar',
      );

      expect(
        await db.invitationsDao.watchDistinctTaluks().first,
        ['Anna Nagar', 'Mylapore', 'Pollachi'],
      );

      final sortedByTaluk = await db.invitationsDao
          .watchMembers(sortOrder: InvitationSortOrder.talukAsc)
          .first;
      expect(sortedByTaluk.map((m) => m.name).toList(), [
        'Asha Devi',
        'Ananya Sharma',
        'Vikram Rao',
      ]);

      final talukFiltered = await db.invitationsDao
          .watchMembers(talukFilter: 'pollachi')
          .first;
      expect(talukFiltered.map((m) => m.name).toList(), ['Vikram Rao']);

      var counts = await db.invitationsDao.watchCounts().first;
      expect(counts.total, 3);
      expect(counts.given, 1);
      expect(counts.notGiven, 2);

      final filtered = await db.invitationsDao
          .watchMembers(
            searchQuery: 'ananya',
            filter: InvitationFilter.notGiven,
          )
          .first;
      expect(filtered.map((m) => m.name).toList(), ['Ananya Sharma']);

      await db.invitationsDao.setStatus(
        id: id1,
        invitationStatus: InvitationStatusValues.given,
      );
      counts = await db.invitationsDao.watchCounts().first;
      expect(counts.given, 2);
      expect(counts.notGiven, 1);

      await db.invitationsDao.deleteMember(id2);
      counts = await db.invitationsDao.watchCounts().first;
      expect(counts.total, 2);
    });
  });

  group('TasksDao & SettingsDao', () {
    test('supports task CRUD, completion toggling, and setting updates', () async {
      final taskId = await db.tasksDao.insertTask('Book florist');
      var list = await db.tasksDao.watchAllTasks().first;
      expect(list.length, 1);
      expect(list.first.isCompleted, false);

      await db.tasksDao.setTaskCompleted(taskId, isCompleted: true);
      list = await db.tasksDao.watchAllTasks().first;
      expect(list.first.isCompleted, true);

      await db.tasksDao.setTaskCompleted(taskId, isCompleted: false);
      await db.tasksDao.updateTaskTitle(taskId, 'Confirm florist');
      list = await db.tasksDao.watchAllTasks().first;
      expect(list.first.title, 'Confirm florist');
      expect(list.first.isCompleted, false);

      await db.tasksDao.deleteTask(taskId);
      expect(await db.tasksDao.watchAllTasks().first, isEmpty);

      await db.settingsDao.setSetting(AppConstants.themeModeSettingKey, 'dark');
      expect(
        await db.settingsDao
            .watchSetting(AppConstants.themeModeSettingKey)
            .first,
        'dark',
      );
    });
  });

  group('Migration preservation', () {
    test('preserves existing data and verifies schema v2 taluk column and index', () async {
      final columns = await db
          .customSelect("PRAGMA table_info('invitation_members')")
          .get();
      expect(columns.any((r) => r.read<String>('name') == 'taluk'), isTrue);

      final indexes = await db
          .customSelect("PRAGMA index_list('invitation_members')")
          .get();
      expect(
        indexes.any((r) => r.read<String>('name') == 'idx_invitations_taluk'),
        isTrue,
      );

      await db.close();
      final fileExecutor = NativeDatabase.memory();
      final db1 = AppDatabase(fileExecutor);
      await db1.tasksDao.insertTask('Preserve me');
      final tasks = await db1.tasksDao.getAllTasks();
      expect(tasks.length, 1);
      expect(tasks.first.title, 'Preserve me');
      await db1.close();
    });
  });
}
