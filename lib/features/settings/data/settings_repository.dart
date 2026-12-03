import 'package:flutter/material.dart';
import 'package:marriageplanner/core/constants/app_constants.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/database/daos/settings_dao.dart';

/// Persists and streams application settings such as Material 3 [ThemeMode].
class SettingsRepository {
  const SettingsRepository(this._settingsDao);

  final SettingsDao _settingsDao;

  /// Streams the persisted [ThemeMode], defaulting to [ThemeMode.system].
  Stream<ThemeMode> watchThemeMode() {
    return _settingsDao
        .watchSetting(AppConstants.themeModeSettingKey)
        .map(parseThemeMode);
  }

  /// Persists the selected [ThemeMode] into SQLite.
  Future<void> setThemeMode(ThemeMode mode) async {
    try {
      await _settingsDao.setSetting(
        AppConstants.themeModeSettingKey,
        serializeThemeMode(mode),
      );
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not save appearance setting.',
      );
    }
  }

  static ThemeMode parseThemeMode(String? raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static String serializeThemeMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }
}
