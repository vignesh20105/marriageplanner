import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/date_formatter.dart';
import 'package:marriageplanner/core/utils/validators.dart';
import 'package:marriageplanner/database/daos/expenses_dao.dart';

/// Repository managing single-amount INR wedding expenses.
class ExpenseRepository {
  const ExpenseRepository(this._dao);

  final ExpensesDao _dao;

  Stream<List<ExpenseWithCategory>> watchExpensesSorted(
    ExpenseSortOrder sort, {
    int? categoryId,
  }) {
    return _dao.watchExpensesSorted(sort, categoryId: categoryId);
  }

  Stream<int> watchTotalSpentPaise() => _dao.watchTotalSpentPaise();

  Stream<List<CategoryExpenseSummary>> watchCategorySummaries() {
    return _dao.watchCategorySummaries();
  }

  Future<int> addExpense({
    required int categoryId,
    required String title,
    required int amountPaise,
    required String expenseDate,
  }) async {
    _validateExpenseInput(
      title: title,
      amountPaise: amountPaise,
      expenseDate: expenseDate,
    );
    try {
      return await _dao.insertExpense(
        categoryId: categoryId,
        title: title.trim(),
        amountPaise: amountPaise,
        expenseDate: expenseDate,
      );
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not save expense.',
      );
    }
  }

  Future<void> updateExpense({
    required int id,
    required int categoryId,
    required String title,
    required int amountPaise,
    required String expenseDate,
  }) async {
    _validateExpenseInput(
      title: title,
      amountPaise: amountPaise,
      expenseDate: expenseDate,
    );
    try {
      final updated = await _dao.updateExpense(
        id: id,
        categoryId: categoryId,
        title: title.trim(),
        amountPaise: amountPaise,
        expenseDate: expenseDate,
      );
      if (!updated) {
        throw const DatabaseFailure('Expense record was not found.');
      }
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not update expense.',
      );
    }
  }

  Future<void> deleteExpense(int id) async {
    try {
      await _dao.deleteExpense(id);
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not delete expense.',
      );
    }
  }

  void _validateExpenseInput({
    required String title,
    required int amountPaise,
    required String expenseDate,
  }) {
    final titleError = Validators.requiredText(
      title,
      'Expense name',
      maxLength: 120,
    );
    if (titleError != null) {
      throw ValidationFailure(titleError);
    }
    if (amountPaise <= 0) {
      throw const ValidationFailure('Amount must be greater than 0.');
    }
    if (DateFormatter.tryParseStorageDate(expenseDate) == null) {
      throw const ValidationFailure('Enter a valid expense date.');
    }
  }
}
