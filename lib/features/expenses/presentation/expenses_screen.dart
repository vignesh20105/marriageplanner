import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/currency_formatter.dart';
import 'package:marriageplanner/core/utils/date_formatter.dart';
import 'package:marriageplanner/core/widgets/confirm_dialog.dart';
import 'package:marriageplanner/core/widgets/feedback_helpers.dart';
import 'package:marriageplanner/database/daos/expenses_dao.dart';
import 'package:marriageplanner/features/expenses/application/expenses_providers.dart';
import 'package:marriageplanner/features/expenses/presentation/expense_form_dialog.dart';
import 'package:marriageplanner/routing/app_router.dart';
import 'package:marriageplanner/theme/app_theme.dart';

/// Expense management page showing Total Spent (and category-wise spent when
/// filtered), blank area when empty, left-aligned category chips, and sorting.
class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  Future<void> _deleteExpense(
    BuildContext context,
    WidgetRef ref,
    ExpenseWithCategory item,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete Expense',
      message: 'Delete "${item.expense.title}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(expenseRepositoryProvider).deleteExpense(item.expense.id);
      if (context.mounted) {
        showSuccessSnackBar(context, 'Expense deleted.');
      }
    } on AppFailure catch (failure) {
      if (context.mounted) {
        showErrorSnackBar(context, failure.message);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalPaise = ref.watch(totalSpentPaiseStreamProvider).value ?? 0;
    final categories = ref.watch(categoriesStreamProvider).value ?? const [];
    final categorySummaries =
        ref.watch(categoryExpenseSummariesStreamProvider).value ?? const [];
    final selectedCategoryId = ref.watch(selectedExpenseCategoryIdProvider);
    final expensesAsync = ref.watch(expensesSortedStreamProvider);
    final sortOrder = ref.watch(expenseSortOrderProvider);
    final theme = Theme.of(context);
    final summaryColors =
        theme.extension<AppSummaryColors>() ?? AppSummaryColors.light;

    final selectedCategorySummary = selectedCategoryId == null
        ? null
        : categorySummaries
            .where((s) => s.categoryId == selectedCategoryId)
            .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => context.push(AppRoutes.categories),
              icon: const Icon(Icons.category_outlined, size: 18),
              label: const Text('Edit Category'),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Spent',
                            style: theme.textTheme.labelLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.formatInr(totalPaise),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: summaryColors.totalAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selectedCategorySummary != null) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: summaryColors.totalContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${selectedCategorySummary.categoryName} Spent',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: summaryColors.totalAccent,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                CurrencyFormatter.formatInr(
                                  selectedCategorySummary.totalPaise,
                                ),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: summaryColors.totalAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (categories.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: selectedCategoryId == null,
                            onSelected: (_) => ref
                                .read(
                                  selectedExpenseCategoryIdProvider.notifier,
                                )
                                .setCategoryId(null),
                          ),
                          for (final category in categories) ...[
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: Text(category.name),
                              selected: selectedCategoryId == category.id,
                              onSelected: (_) => ref
                                  .read(
                                    selectedExpenseCategoryIdProvider.notifier,
                                  )
                                  .setCategoryId(category.id),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: expensesAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (error, _) => Center(child: Text(error.toString())),
                    data: (items) {
                      if (items.isEmpty) {
                        return const Center(child: Text('No records found'));
                      }
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Records (${items.length})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                DropdownButton<ExpenseSortOrder>(
                                  value: sortOrder,
                                  underline: const SizedBox.shrink(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      ref
                                          .read(
                                            expenseSortOrderProvider.notifier,
                                          )
                                          .setSortOrder(value);
                                    }
                                  },
                                  items: [
                                    for (final option
                                        in ExpenseSortOrder.values)
                                      DropdownMenuItem(
                                        value: option,
                                        child: Text(option.label),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                4,
                                16,
                                88,
                              ),
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 6),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                return Card(
                                  child: ListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.only(
                                      left: 14,
                                      right: 4,
                                      top: 2,
                                      bottom: 2,
                                    ),
                                    title: Text(item.expense.title),
                                    subtitle: Text(
                                      '${item.categoryName} · '
                                      '${DateFormatter.formatDisplayDate(item.expense.expenseDate)}',
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          CurrencyFormatter.formatInr(
                                            item.expense.amountPaise,
                                          ),
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (action) {
                                            if (action == 'edit') {
                                              showExpenseFormDialog(
                                                context,
                                                existing: item.expense,
                                                onManageCategories: () =>
                                                    context.push(
                                                      AppRoutes.categories,
                                                    ),
                                              );
                                            } else if (action == 'delete') {
                                              _deleteExpense(
                                                context,
                                                ref,
                                                item,
                                              );
                                            }
                                          },
                                          itemBuilder: (_) => const [
                                            PopupMenuItem(
                                              value: 'edit',
                                              child: Text('Edit'),
                                            ),
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: Text('Delete'),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Expense',
        onPressed: () => showExpenseFormDialog(
          context,
          onManageCategories: () => context.push(AppRoutes.categories),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
