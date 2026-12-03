import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:marriageplanner/core/constants/app_constants.dart';
import 'package:marriageplanner/database/daos/categories_dao.dart';
import 'package:marriageplanner/database/daos/expenses_dao.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';
import 'package:marriageplanner/database/daos/settings_dao.dart';
import 'package:marriageplanner/database/daos/tasks_dao.dart';
import 'package:marriageplanner/database/tables/app_settings_table.dart';
import 'package:marriageplanner/database/tables/expense_categories_table.dart';
import 'package:marriageplanner/database/tables/expenses_table.dart';
import 'package:marriageplanner/database/tables/invitation_members_table.dart';
import 'package:marriageplanner/database/tables/tasks_table.dart';

part 'app_database.g.dart';

/// Main offline SQLite database for Marriage Planner managed by Drift.
@DriftDatabase(
  tables: [
    ExpenseCategories,
    Expenses,
    InvitationMembers,
    Tasks,
    AppSettings,
  ],
  daos: [
    CategoriesDao,
    ExpensesDao,
    InvitationsDao,
    TasksDao,
    SettingsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _seedDefaults();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(invitationMembers, invitationMembers.taluk);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_invitations_taluk '
          'ON invitation_members (taluk COLLATE NOCASE)',
        );
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

  Future<void> _seedDefaults() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await batch((b) {
      b.insertAll(
        expenseCategories,
        [
          for (final categoryName in AppConstants.defaultExpenseCategories)
            ExpenseCategoriesCompanion.insert(
              name: categoryName,
              createdAt: now,
            ),
        ],
      );
      b.insert(
        appSettings,
        AppSettingsCompanion.insert(
          key: AppConstants.themeModeSettingKey,
          value: 'system',
        ),
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'marriage_planner');
  }
}
