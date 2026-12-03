import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/validators.dart';
import 'package:marriageplanner/core/widgets/wide_dialog.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/features/expenses/application/expenses_providers.dart';

/// Opens a modal dialog to create or rename an [ExpenseCategory].
Future<void> showCategoryFormDialog(
  BuildContext context, {
  ExpenseCategory? existing,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => CategoryFormDialog(existing: existing),
  );
}

class CategoryFormDialog extends ConsumerStatefulWidget {
  const CategoryFormDialog({super.key, this.existing});

  final ExpenseCategory? existing;

  @override
  ConsumerState<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends ConsumerState<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  String? _errorText;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorText = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(categoryRepositoryProvider);
      if (_isEditing) {
        await repo.renameCategory(widget.existing!.id, _nameController.text);
      } else {
        await repo.createCategory(_nameController.text);
      }
      if (mounted) Navigator.of(context).pop();
    } on AppFailure catch (failure) {
      if (mounted) {
        setState(() => _errorText = failure.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: WideDialogContent.defaultInsetPadding,
      title: Text(_isEditing ? 'Edit Category' : 'Add Category'),
      content: WideDialogContent(
        child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Category Name',
                hintText: 'e.g., Venue',
              ),
              validator: (value) =>
                  Validators.requiredText(value, 'Category name', maxLength: 60),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorText!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
