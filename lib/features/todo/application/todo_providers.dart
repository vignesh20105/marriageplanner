import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/database_provider.dart';
import 'package:marriageplanner/features/todo/data/todo_repository.dart';

/// Provides [TodoRepository].
final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  return TodoRepository(ref.watch(appDatabaseProvider).tasksDao);
});

/// Streams all tasks ordered with pending tasks first.
final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(todoRepositoryProvider).watchAllTasks();
});
