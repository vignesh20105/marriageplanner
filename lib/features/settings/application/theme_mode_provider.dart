import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/database/database_provider.dart';
import 'package:marriageplanner/features/settings/data/settings_repository.dart';

/// Provides [SettingsRepository].
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(appDatabaseProvider).settingsDao);
});

/// Streams the active [ThemeMode] directly from SQLite.
final themeModeStreamProvider = StreamProvider<ThemeMode>((ref) {
  return ref.watch(settingsRepositoryProvider).watchThemeMode();
});

/// Convenience controller to update persisted [ThemeMode].
final themeModeControllerProvider = Provider<ThemeModeController>((ref) {
  return ThemeModeController(ref.watch(settingsRepositoryProvider));
});

class ThemeModeController {
  const ThemeModeController(this._repository);

  final SettingsRepository _repository;

  Future<void> setThemeMode(ThemeMode mode) => _repository.setThemeMode(mode);
}
