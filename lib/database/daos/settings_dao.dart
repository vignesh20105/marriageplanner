import 'package:drift/drift.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/tables/app_settings_table.dart';

part 'settings_dao.g.dart';

/// Data access object for [AppSettings].
@DriftAccessor(tables: [AppSettings])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  /// Streams the string value for [key], or `null` if unset.
  Stream<String?> watchSetting(String key) {
    return (select(appSettings)..where((t) => t.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }

  /// Fetches all persisted settings once ordered by key.
  Future<List<AppSetting>> getAllSettings() {
    return (select(appSettings)..orderBy([(t) => OrderingTerm.asc(t.key)]))
        .get();
  }

  /// Upserts a setting key-value pair.
  Future<void> setSetting(String key, String value) {
    return into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(key: key, value: value),
    );
  }
}
