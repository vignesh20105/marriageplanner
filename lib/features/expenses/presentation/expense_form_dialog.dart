import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/currency_formatter.dart';
import 'package:marriageplanner/core/utils/date_formatter.dart';
import 'package:marriageplanner/core/utils/validators.dart';
import 'package:marriageplanner/core/widgets/wide_dialog.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/features/expenses/application/expenses_providers.dart';

/// Opens the Add/Edit Expense modal dialog.
Future<void> showExpenseFormDialog(
  BuildContext context, {
  Expense? existing,
  VoidCallback? onManageCategories,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => ExpenseFormDialog(
      existing: existing,
      onManageCategories: onManageCategories,
    ),
  );
}

class ExpenseFormDialog extends ConsumerStatefulWidget {
  const ExpenseFormDialog({
    super.key,
    this.existing,
    this.onManageCategories,
  });

  final Expense? existing;
  final VoidCallback? onManageCategories;

  @override
  ConsumerState<ExpenseFormDialog> createState() => _ExpenseFormDialogState();
}

class _ExpenseFormDialogState extends ConsumerState<ExpenseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  int? _selectedCategoryId;
  late DateTime _selectedDate;
  String? _errorText;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.title ?? '');
    _amountController = TextEditingController(
      text: widget.existing != null
          ? CurrencyFormatter.formatPaiseForInput(widget.existing!.amountPaise)
          : '',
    );
    _selectedCategoryId = widget.existing?.categoryId;
    _selectedDate = widget.existing != null
        ? (DateFormatter.tryParseStorageDate(widget.existing!.expenseDate) ??
              DateTime.now())
        : DateTime.now();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit(List<ExpenseCategory> categories) async {
    setState(() => _errorText = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final categoryId = _selectedCategoryId;
    if (categoryId == null || !categories.any((c) => c.id == categoryId)) {
      setState(() => _errorText = 'Please select a category.');
      return;
    }

    final paise = CurrencyFormatter.parseRupeesToPaise(_amountController.text);
    if (paise == null) {
      setState(() => _errorText = 'Enter a valid amount greater than 0.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(expenseRepositoryProvider);
      final dateStr = DateFormatter.toStorageDate(_selectedDate);
      if (_isEditing) {
        await repo.updateExpense(
          id: widget.existing!.id,
          categoryId: categoryId,
          title: _nameController.text,
          amountPaise: paise,
          expenseDate: dateStr,
        );
      } else {
        await repo.addExpense(
          categoryId: categoryId,
          title: _nameController.text,
          amountPaise: paise,
          expenseDate: dateStr,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _errorText = failure.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    return AlertDialog(
      insetPadding: WideDialogContent.defaultInsetPadding,
      title: Text(_isEditing ? 'Edit Expense' : 'Add Expense'),
      content: WideDialogContent(
        child: categoriesAsync.when(
        loading: () => const SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => Text(error.toString()),
        data: (categories) {
          if (categories.isEmpty) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Create at least one expense category before adding an expense.',
                ),
                if (widget.onManageCategories != null) ...[
                  const SizedBox(height: 16),
                  FilledButton.tonal(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onManageCategories!();
                    },
                    child: const Text('Manage Categories'),
                  ),
                ],
              ],
            );
          }

          final currentCategoryId =
              categories.any((c) => c.id == _selectedCategoryId)
                  ? _selectedCategoryId
                  : null;

          return SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Expense Name',
                      hintText: 'e.g., Mandap Booking',
                    ),
                    validator: (v) => Validators.requiredText(
                      v,
                      'Expense name',
                      maxLength: 120,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: currentCategoryId,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      for (final category in categories)
                        DropdownMenuItem(
                          value: category.id,
                          child: Text(category.name),
                        ),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedCategoryId = value);
                    },
                    validator: (value) =>
                        value == null ? 'Category is required.' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '₹ ',
                      hintText: '0',
                    ),
                    validator: Validators.positiveInrAmount,
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        suffixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(
                        DateFormatter.formatDisplayDate(
                          DateFormatter.toStorageDate(_selectedDate),
                        ),
                      ),
                    ),
                  ),
                  if (_errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorText!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        if (categoriesAsync.value != null && categoriesAsync.value!.isNotEmpty)
          FilledButton(
            onPressed: _isSaving ? null : () => _submit(categoriesAsync.value!),
            child: Text(_isEditing ? 'Save' : 'Add'),
          ),
      ],
    );
  }
}
