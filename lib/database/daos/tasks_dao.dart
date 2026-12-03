import 'package:drift/drift.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/tables/tasks_table.dart';

part 'tasks_dao.g.dart';

/// Data access object for [Tasks].
@DriftAccessor(tables: [Tasks])
class TasksDao extends DatabaseAccessor<AppDatabase> with _$TasksDaoMixin {
  TasksDao(super.db);

  /// Streams all tasks ordered with pending first and newest created first.
  Stream<List<Task>> watchAllTasks() {
    return (select(tasks)..orderBy([
          (t) => OrderingTerm.asc(t.isCompleted),
          (t) => OrderingTerm.desc(t.createdAt),
          (t) => OrderingTerm.desc(t.id),
        ]))
        .watch();
  }

  /// Fetches all tasks once ordered by id.
  Future<List<Task>> getAllTasks() {
    return (select(tasks)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  }

  /// Inserts a new pending task.
  Future<int> insertTask(String title) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return into(tasks).insert(
      TasksCompanion.insert(
        title: title.trim(),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  /// Updates a task's title by [id].
  Future<bool> updateTaskTitle(int id, String title) async {
    final updated = await (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        title: Value(title.trim()),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
    return updated > 0;
  }

  /// Updates a task's completion status by [id].
  Future<bool> setTaskCompleted(int id, {required bool isCompleted}) async {
    final updated = await (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        isCompleted: Value(isCompleted),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
    return updated > 0;
  }

  /// Deletes a task by [id].
  Future<int> deleteTask(int id) {
    return (delete(tasks)..where((t) => t.id.equals(id))).go();
  }
}
