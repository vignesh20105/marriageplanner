import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/validators.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/tasks_dao.dart';

/// Repository managing simple pending and completed wedding tasks.
class TodoRepository {
  const TodoRepository(this._dao);

  final TasksDao _dao;

  Stream<List<Task>> watchAllTasks() => _dao.watchAllTasks();

  Future<int> addTask(String rawTitle) async {
    final trimmed = rawTitle.trim();
    final validation = Validators.requiredText(
      trimmed,
      'Task title',
      maxLength: 160,
    );
    if (validation != null) {
      throw ValidationFailure(validation);
    }
    try {
      return await _dao.insertTask(trimmed);
    } catch (error) {
      throw mapToAppFailure(error, fallbackMessage: 'Could not add task.');
    }
  }

  Future<void> updateTaskTitle(int id, String rawTitle) async {
    final trimmed = rawTitle.trim();
    final validation = Validators.requiredText(
      trimmed,
      'Task title',
      maxLength: 160,
    );
    if (validation != null) {
      throw ValidationFailure(validation);
    }
    try {
      final updated = await _dao.updateTaskTitle(id, trimmed);
      if (!updated) {
        throw const DatabaseFailure('Task was not found.');
      }
    } catch (error) {
      throw mapToAppFailure(error, fallbackMessage: 'Could not update task.');
    }
  }

  Future<void> setTaskCompleted(int id, {required bool isCompleted}) async {
    try {
      await _dao.setTaskCompleted(id, isCompleted: isCompleted);
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not update task status.',
      );
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await _dao.deleteTask(id);
    } catch (error) {
      throw mapToAppFailure(error, fallbackMessage: 'Could not delete task.');
    }
  }
}
