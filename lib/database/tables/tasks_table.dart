import 'package:drift/drift.dart';

/// Drift table storing simple wedding To-Do tasks.
@TableIndex(name: 'idx_tasks_completed', columns: {#isCompleted, #createdAt})
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 160)();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
