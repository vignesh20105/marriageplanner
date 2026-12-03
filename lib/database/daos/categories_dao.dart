import 'package:drift/drift.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/tables/expense_categories_table.dart';
import 'package:marriageplanner/database/tables/expenses_table.dart';

part 'categories_dao.g.dart';

/// Data access object for [ExpenseCategories].
@DriftAccessor(tables: [ExpenseCategories, Expenses])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.db);

  /// Streams all categories sorted case-insensitively by name.
  Stream<List<ExpenseCategory>> watchAllCategories() {
    return (select(expenseCategories)..orderBy([
          (t) => OrderingTerm(
            expression: CustomExpression<String>('name COLLATE NOCASE'),
          ),
        ]))
        .watch();
  }

  /// Fetches all categories once, ordered by id.
  Future<List<ExpenseCategory>> getAllCategories() {
    return (select(expenseCategories)..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  /// Checks whether another category already exists with [name] (case-insensitive).
  Future<bool> existsByName(String name, {int? excludeId}) async {
    final normalized = name.trim().toLowerCase();
    final all = await select(expenseCategories).get();
    return all.any(
      (c) => c.id != excludeId && c.name.trim().toLowerCase() == normalized,
    );
  }

  /// Inserts a new expense category and returns its generated row id.
  Future<int> insertCategory(String name) {
    return into(expenseCategories).insert(
      ExpenseCategoriesCompanion.insert(
        name: name.trim(),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  /// Renames an existing category by [id].
  Future<bool> updateCategory(int id, String name) async {
    final updated = await (update(expenseCategories)
          ..where((t) => t.id.equals(id)))
        .write(ExpenseCategoriesCompanion(name: Value(name.trim())));
    return updated > 0;
  }

  /// Counts expenses currently referencing [categoryId].
  Future<int> countExpensesForCategory(int categoryId) async {
    final countExp = expenses.id.count();
    final query = selectOnly(expenses)
      ..addColumns([countExp])
      ..where(expenses.categoryId.equals(categoryId));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  /// Deletes category [id] (enforced by foreign-key restrict if referenced).
  Future<int> deleteCategory(int id) {
    return (delete(expenseCategories)..where((t) => t.id.equals(id))).go();
  }
}
