import 'package:drift/drift.dart';

/// Drift key-value table for persisted application settings (e.g., theme mode).
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
