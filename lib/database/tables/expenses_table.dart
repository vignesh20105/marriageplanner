import 'package:drift/drift.dart';
import 'package:marriageplanner/database/tables/expense_categories_table.dart';

/// Drift table storing single-amount INR wedding expenses.
@TableIndex(name: 'idx_expenses_category_id', columns: {#categoryId})
@TableIndex(name: 'idx_expenses_date', columns: {#expenseDate})
@TableIndex(name: 'idx_expenses_amount', columns: {#amountPaise})
class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(
    ExpenseCategories,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  // Drift's check() DSL references the column getter inside its builder expression.
  IntColumn get amountPaise => integer().check(
    // ignore: recursive_getters
    amountPaise.isBiggerThanValue(0),
  )();
  TextColumn get expenseDate => text().withLength(min: 10, max: 10)();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
