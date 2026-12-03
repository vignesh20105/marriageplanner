import 'package:drift/drift.dart';

/// Drift table storing wedding expense categories.
@TableIndex.sql(
  'CREATE UNIQUE INDEX idx_categories_name_nocase '
  'ON expense_categories (name COLLATE NOCASE)',
)
class ExpenseCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  IntColumn get createdAt => integer()();
}
