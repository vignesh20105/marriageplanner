import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/widgets/confirm_dialog.dart';
import 'package:marriageplanner/core/widgets/feedback_helpers.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/features/todo/application/todo_providers.dart';
import 'package:marriageplanner/features/todo/presentation/task_form_dialog.dart';

/// Simple To-Do checklist separating Pending and Completed tasks.
class TodosScreen extends ConsumerWidget {
  const TodosScreen({super.key});

  Future<void> _toggleTask(
    BuildContext context,
    WidgetRef ref,
    Task task,
    bool isCompleted,
  ) async {
    try {
      await ref
          .read(todoRepositoryProvider)
          .setTaskCompleted(task.id, isCompleted: isCompleted);
    } on AppFailure catch (failure) {
      if (context.mounted) showErrorSnackBar(context, failure.message);
    }
  }

  Future<void> _deleteTask(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete Task',
      message: 'Delete "${task.title}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(todoRepositoryProvider).deleteTask(task.id);
      if (context.mounted) showSuccessSnackBar(context, 'Task deleted.');
    } on AppFailure catch (failure) {
      if (context.mounted) showErrorSnackBar(context, failure.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksStreamProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('To-Do')),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (tasks) {
          final pending = tasks.where((t) => !t.isCompleted).toList();
          final completed = tasks.where((t) => t.isCompleted).toList();

          if (tasks.isEmpty) {
            return const Center(child: Text('No tasks added yet.'));
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            children: [
              Text(
                'Pending (${pending.length})',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (pending.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text('No pending tasks.'),
                )
              else
                for (final task in pending)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _TaskTile(
                      task: task,
                      onChanged: (checked) =>
                          _toggleTask(context, ref, task, checked),
                      onEdit: () => showTaskFormDialog(context, existing: task),
                      onDelete: () => _deleteTask(context, ref, task),
                    ),
                  ),
              const SizedBox(height: 16),
              Text(
                'Completed (${completed.length})',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (completed.isEmpty)
                const Text('No completed tasks.')
              else
                for (final task in completed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _TaskTile(
                      task: task,
                      onChanged: (checked) =>
                          _toggleTask(context, ref, task, checked),
                      onEdit: () => showTaskFormDialog(context, existing: task),
                      onDelete: () => _deleteTask(context, ref, task),
                    ),
                  ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Task',
        onPressed: () => showTaskFormDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.onChanged,
    required this.onEdit,
    required this.onDelete,
  });

  final Task task;
  final ValueChanged<bool> onChanged;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (value) => onChanged(value ?? false),
        ),
        title: Text(
          task.title,
          style: task.isCompleted
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Edit task',
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Delete task',
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
