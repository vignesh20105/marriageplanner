import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/widgets/confirm_dialog.dart';
import 'package:marriageplanner/core/widgets/feedback_helpers.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/features/expenses/application/expenses_providers.dart';
import 'package:marriageplanner/features/expenses/presentation/category_form_dialog.dart';

/// Screen for listing, creating, renaming, and safely deleting expense categories.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    ExpenseCategory category,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete Category',
      message: 'Delete "${category.name}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(categoryRepositoryProvider).deleteCategory(category.id);
      if (context.mounted) {
        showSuccessSnackBar(context, 'Category deleted.');
      }
    } on AppFailure catch (failure) {
      if (context.mounted) {
        showErrorSnackBar(context, failure.message);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Expense Categories')),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (categories) {
          if (categories.isEmpty) {
            return const Center(child: Text('No expense categories yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final category = categories[index];
              return Card(
                child: ListTile(
                  title: Text(category.name),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit category',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () =>
                            showCategoryFormDialog(context, existing: category),
                      ),
                      IconButton(
                        tooltip: 'Delete category',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            _deleteCategory(context, ref, category),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Category',
        onPressed: () => showCategoryFormDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
