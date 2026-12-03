/// Application-wide constants for Marriage Planner.
abstract final class AppConstants {
  /// Default wedding expense categories seeded on first database creation.
  static const List<String> defaultExpenseCategories = <String>[
    'Venue',
    'Catering',
    'Clothing',
    'Jewelry',
    'Photography',
    'Decoration',
    'Miscellaneous',
  ];

  /// Setting key used in `app_settings` for Material 3 theme mode.
  static const String themeModeSettingKey = 'theme_mode';

  /// Bundled wedding logo asset path.
  static const String appLogoAsset = 'assets/images/app_logo.png';

  /// Backup payload metadata constants.
  static const String backupAppIdentifier = 'marriage_planner';
  static const int backupSchemaVersion = 1;
}
