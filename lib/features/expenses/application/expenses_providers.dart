import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/expenses_dao.dart';
import 'package:marriageplanner/database/database_provider.dart';
import 'package:marriageplanner/features/expenses/data/category_repository.dart';
import 'package:marriageplanner/features/expenses/data/expense_repository.dart';

/// Provides [CategoryRepository].
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(appDatabaseProvider).categoriesDao);
});

/// Provides [ExpenseRepository].
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository(ref.watch(appDatabaseProvider).expensesDao);
});

/// Streams all expense categories ordered alphabetically.
final categoriesStreamProvider = StreamProvider<List<ExpenseCategory>>((ref) {
  return ref.watch(categoryRepositoryProvider).watchCategories();
});

/// Holds the active sort order on the Expense page.
class ExpenseSortOrderNotifier extends Notifier<ExpenseSortOrder> {
  @override
  ExpenseSortOrder build() => ExpenseSortOrder.newestFirst;

  void setSortOrder(ExpenseSortOrder sort) {
    state = sort;
  }
}

final expenseSortOrderProvider =
    NotifierProvider<ExpenseSortOrderNotifier, ExpenseSortOrder>(
      ExpenseSortOrderNotifier.new,
    );

/// Holds the selected category filter on the Expense page (`null` = All).
class SelectedExpenseCategoryIdNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void setCategoryId(int? categoryId) {
    state = categoryId;
  }
}

final selectedExpenseCategoryIdProvider =
    NotifierProvider<SelectedExpenseCategoryIdNotifier, int?>(
      SelectedExpenseCategoryIdNotifier.new,
    );

/// Streams expense records sorted according to [expenseSortOrderProvider]
/// and optionally filtered by [selectedExpenseCategoryIdProvider].
final expensesSortedStreamProvider =
    StreamProvider<List<ExpenseWithCategory>>((ref) {
      final sort = ref.watch(expenseSortOrderProvider);
      final categoryId = ref.watch(selectedExpenseCategoryIdProvider);
      return ref
          .watch(expenseRepositoryProvider)
          .watchExpensesSorted(sort, categoryId: categoryId);
    });

/// Streams total spent in integer paise across all expenses.
final totalSpentPaiseStreamProvider = StreamProvider<int>((ref) {
  return ref.watch(expenseRepositoryProvider).watchTotalSpentPaise();
});

/// Streams per-category spent totals for Home and Reports.
final categoryExpenseSummariesStreamProvider =
    StreamProvider<List<CategoryExpenseSummary>>((ref) {
      return ref.watch(expenseRepositoryProvider).watchCategorySummaries();
    });
