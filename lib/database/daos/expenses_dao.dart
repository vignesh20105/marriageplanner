import 'package:drift/drift.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/tables/expense_categories_table.dart';
import 'package:marriageplanner/database/tables/expenses_table.dart';

part 'expenses_dao.g.dart';

/// Supported sort modes on the Expense page.
enum ExpenseSortOrder {
  newestFirst('Newest First'),
  oldestFirst('Oldest First'),
  highestAmount('Highest Amount'),
  lowestAmount('Lowest Amount');

  const ExpenseSortOrder(this.label);
  final String label;
}

/// Expense row joined with its category name.
class ExpenseWithCategory {
  const ExpenseWithCategory({
    required this.expense,
    required this.categoryName,
  });

  final Expense expense;
  final String categoryName;
}

/// Aggregated INR total for an expense category.
class CategoryExpenseSummary {
  const CategoryExpenseSummary({
    required this.categoryId,
    required this.categoryName,
    required this.totalPaise,
  });

  final int categoryId;
  final String categoryName;
  final int totalPaise;
}

/// Data access object for [Expenses] and expense aggregations.
@DriftAccessor(tables: [Expenses, ExpenseCategories])
class ExpensesDao extends DatabaseAccessor<AppDatabase>
    with _$ExpensesDaoMixin {
  ExpensesDao(super.db);

  /// Streams all expenses joined with category names ordered by [sort],
  /// optionally filtered by [categoryId].
  Stream<List<ExpenseWithCategory>> watchExpensesSorted(
    ExpenseSortOrder sort, {
    int? categoryId,
  }) {
    final query = _buildSortedQuery(sort, categoryId: categoryId);
    return query.watch().map(_mapRows);
  }

  /// Fetches all expenses joined with category names ordered by [sort],
  /// optionally filtered by [categoryId].
  Future<List<ExpenseWithCategory>> getExpensesSorted(
    ExpenseSortOrder sort, {
    int? categoryId,
  }) async {
    final rows = await _buildSortedQuery(sort, categoryId: categoryId).get();
    return _mapRows(rows);
  }

  JoinedSelectStatement<HasResultSet, dynamic> _buildSortedQuery(
    ExpenseSortOrder sort, {
    int? categoryId,
  }) {
    final query = select(expenses).join([
      innerJoin(
        expenseCategories,
        expenseCategories.id.equalsExp(expenses.categoryId),
      ),
    ]);

    if (categoryId != null) {
      query.where(expenses.categoryId.equals(categoryId));
    }

    query.orderBy(switch (sort) {
      ExpenseSortOrder.newestFirst => [
        OrderingTerm.desc(expenses.expenseDate),
        OrderingTerm.desc(expenses.createdAt),
        OrderingTerm.desc(expenses.id),
      ],
      ExpenseSortOrder.oldestFirst => [
        OrderingTerm.asc(expenses.expenseDate),
        OrderingTerm.asc(expenses.createdAt),
        OrderingTerm.asc(expenses.id),
      ],
      ExpenseSortOrder.highestAmount => [
        OrderingTerm.desc(expenses.amountPaise),
        OrderingTerm.desc(expenses.expenseDate),
        OrderingTerm.desc(expenses.id),
      ],
      ExpenseSortOrder.lowestAmount => [
        OrderingTerm.asc(expenses.amountPaise),
        OrderingTerm.desc(expenses.expenseDate),
        OrderingTerm.desc(expenses.id),
      ],
    });

    return query;
  }

  List<ExpenseWithCategory> _mapRows(List<TypedResult> rows) {
    return rows
        .map(
          (row) => ExpenseWithCategory(
            expense: row.readTable(expenses),
            categoryName: row.readTable(expenseCategories).name,
          ),
        )
        .toList(growable: false);
  }

  /// Streams the total spent across all expenses in integer paise.
  Stream<int> watchTotalSpentPaise() {
    final sumExp = expenses.amountPaise.sum();
    final query = selectOnly(expenses)..addColumns([sumExp]);
    return query.watchSingle().map((row) => row.read(sumExp) ?? 0);
  }

  /// Streams every category along with its total spent in integer paise.
  Stream<List<CategoryExpenseSummary>> watchCategorySummaries() {
    return _buildCategorySummaryQuery().watch().map(_mapCategorySummaries);
  }

  /// Fetches every category along with its total spent in integer paise.
  Future<List<CategoryExpenseSummary>> getCategorySummaries() async {
    final rows = await _buildCategorySummaryQuery().get();
    return _mapCategorySummaries(rows);
  }

  JoinedSelectStatement<HasResultSet, dynamic> _buildCategorySummaryQuery() {
    final sumExp = expenses.amountPaise.sum();
    return select(expenseCategories).join([
      leftOuterJoin(
        expenses,
        expenses.categoryId.equalsExp(expenseCategories.id),
      ),
    ])
      ..addColumns([sumExp])
      ..groupBy([expenseCategories.id])
      ..orderBy([
        OrderingTerm(
          expression: CustomExpression<String>(
            'expense_categories.name COLLATE NOCASE',
          ),
        ),
      ]);
  }

  List<CategoryExpenseSummary> _mapCategorySummaries(List<TypedResult> rows) {
    final sumExp = expenses.amountPaise.sum();
    return rows.map((row) {
      final category = row.readTable(expenseCategories);
      return CategoryExpenseSummary(
        categoryId: category.id,
        categoryName: category.name,
        totalPaise: row.read(sumExp) ?? 0,
      );
    }).toList(growable: false);
  }

  /// Fetches all expenses once ordered by id.
  Future<List<Expense>> getAllExpenses() {
    return (select(expenses)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  }

  /// Inserts a new expense record and returns its generated row id.
  Future<int> insertExpense({
    required int categoryId,
    required String title,
    required int amountPaise,
    required String expenseDate,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return into(expenses).insert(
      ExpensesCompanion.insert(
        categoryId: categoryId,
        title: title.trim(),
        amountPaise: amountPaise,
        expenseDate: expenseDate,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  /// Updates an existing expense record by [id].
  Future<bool> updateExpense({
    required int id,
    required int categoryId,
    required String title,
    required int amountPaise,
    required String expenseDate,
  }) async {
    final updated = await (update(expenses)..where((t) => t.id.equals(id)))
        .write(
          ExpensesCompanion(
            categoryId: Value(categoryId),
            title: Value(title.trim()),
            amountPaise: Value(amountPaise),
            expenseDate: Value(expenseDate),
            updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
    return updated > 0;
  }

  /// Deletes an expense record by [id].
  Future<int> deleteExpense(int id) {
    return (delete(expenses)..where((t) => t.id.equals(id))).go();
  }
}
