import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/validators.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/categories_dao.dart';

/// Repository managing expense categories and deletion integrity.
class CategoryRepository {
  const CategoryRepository(this._dao);

  final CategoriesDao _dao;

  Stream<List<ExpenseCategory>> watchCategories() => _dao.watchAllCategories();

  Future<List<ExpenseCategory>> getCategories() => _dao.getAllCategories();

  Future<int> createCategory(String rawName) async {
    final trimmed = rawName.trim();
    final validation = Validators.requiredText(
      trimmed,
      'Category name',
      maxLength: 60,
    );
    if (validation != null) {
      throw ValidationFailure(validation);
    }

    try {
      if (await _dao.existsByName(trimmed)) {
        throw const ValidationFailure('A category with this name already exists.');
      }
      return await _dao.insertCategory(trimmed);
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not create category.',
      );
    }
  }

  Future<void> renameCategory(int id, String rawName) async {
    final trimmed = rawName.trim();
    final validation = Validators.requiredText(
      trimmed,
      'Category name',
      maxLength: 60,
    );
    if (validation != null) {
      throw ValidationFailure(validation);
    }

    try {
      if (await _dao.existsByName(trimmed, excludeId: id)) {
        throw const ValidationFailure('A category with this name already exists.');
      }
      final updated = await _dao.updateCategory(id, trimmed);
      if (!updated) {
        throw const DatabaseFailure('Category was not found.');
      }
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not update category.',
      );
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      final count = await _dao.countExpensesForCategory(id);
      if (count > 0) {
        throw ValidationFailure(
          'Cannot delete category: $count expense(s) are assigned to it. '
          'Reassign or delete those expenses first.',
        );
      }
      await _dao.deleteCategory(id);
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not delete category.',
      );
    }
  }
}
