import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/validators.dart';
import 'package:marriageplanner/core/widgets/wide_dialog.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/features/todo/application/todo_providers.dart';

/// Opens a modal dialog to create or edit a simple To-Do [Task].
Future<void> showTaskFormDialog(BuildContext context, {Task? existing}) {
  return showDialog<void>(
    context: context,
    builder: (_) => TaskFormDialog(existing: existing),
  );
}

class TaskFormDialog extends ConsumerStatefulWidget {
  const TaskFormDialog({super.key, this.existing});

  final Task? existing;

  @override
  ConsumerState<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends ConsumerState<TaskFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  String? _errorText;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existing?.title ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorText = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(todoRepositoryProvider);
      if (_isEditing) {
        await repo.updateTaskTitle(widget.existing!.id, _titleController.text);
      } else {
        await repo.addTask(_titleController.text);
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
    return AlertDialog(
      insetPadding: WideDialogContent.defaultInsetPadding,
      title: Text(_isEditing ? 'Edit Task' : 'Add Task'),
      content: WideDialogContent(
        child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                hintText: 'e.g., Finalize invitation card design',
              ),
              validator: (v) =>
                  Validators.requiredText(v, 'Task title', maxLength: 160),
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
