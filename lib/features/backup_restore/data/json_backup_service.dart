import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:marriageplanner/core/constants/app_constants.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/date_formatter.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';

/// Abstraction over platform file save/open dialogs for testability.
abstract interface class BackupFileGateway {
  Future<Uri?> saveBackupBytes({
    required String fileName,
    required Uint8List bytes,
  });

  Future<Uint8List?> pickBackupBytes();
}

/// Default Android SAF implementation powered by `file_picker`.
class FilePickerBackupGateway implements BackupFileGateway {
  const FilePickerBackupGateway();

  @override
  Future<Uri?> saveBackupBytes({
    required String fileName,
    required Uint8List bytes,
  }) {
    return FilePicker.saveFile(
      dialogTitle: 'Save Marriage Planner Backup',
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/json',
    );
  }

  @override
  Future<Uint8List?> pickBackupBytes() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Select Backup File',
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (picked == null) return null;
    return picked.readAsBytes();
  }
}

/// Validated backup payload ready for atomic transactional restore.
class ValidatedBackupPayload {
  const ValidatedBackupPayload({
    required this.categories,
    required this.expenses,
    required this.members,
    required this.tasks,
    required this.settings,
  });

  final List<ExpenseCategoriesCompanion> categories;
  final List<ExpensesCompanion> expenses;
  final List<InvitationMembersCompanion> members;
  final List<TasksCompanion> tasks;
  final List<AppSettingsCompanion> settings;
}

/// Offline JSON backup exporter, validator, and atomic restorer.
class JsonBackupService {
  const JsonBackupService(this._db, {BackupFileGateway? gateway})
    : _gateway = gateway ?? const FilePickerBackupGateway();

  final AppDatabase _db;
  final BackupFileGateway _gateway;

  /// Exports all 5 tables as a schema-versioned JSON string.
  Future<String> exportToJsonString() async {
    try {
      final categories = await _db.categoriesDao.getAllCategories();
      final expenses = await _db.expensesDao.getAllExpenses();
      final members = await _db.invitationsDao.getAllMembers();
      final tasks = await _db.tasksDao.getAllTasks();
      final settings = await _db.settingsDao.getAllSettings();

      final payload = <String, Object?>{
        'app': AppConstants.backupAppIdentifier,
        'schema_version': AppConstants.backupSchemaVersion,
        'exported_at': DateTime.now().toUtc().toIso8601String(),
        'data': <String, Object?>{
          'expense_categories': [
            for (final c in categories)
              {'id': c.id, 'name': c.name, 'created_at': c.createdAt},
          ],
          'expenses': [
            for (final e in expenses)
              {
                'id': e.id,
                'category_id': e.categoryId,
                'title': e.title,
                'amount_paise': e.amountPaise,
                'expense_date': e.expenseDate,
                'created_at': e.createdAt,
                'updated_at': e.updatedAt,
              },
          ],
          'invitation_members': [
            for (final m in members)
              {
                'id': m.id,
                'name': m.name,
                'address': m.address,
                'mobile_number': m.mobileNumber,
                'district': m.district,
                'taluk': m.taluk,
                'invitation_status': m.invitationStatus,
                'created_at': m.createdAt,
                'updated_at': m.updatedAt,
              },
          ],
          'tasks': [
            for (final t in tasks)
              {
                'id': t.id,
                'title': t.title,
                'is_completed': t.isCompleted,
                'created_at': t.createdAt,
                'updated_at': t.updatedAt,
              },
          ],
          'app_settings': [
            for (final s in settings) {'key': s.key, 'value': s.value},
          ],
        },
      };

      return const JsonEncoder.withIndent('  ').convert(payload);
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Failed to export backup data.',
      );
    }
  }

  /// Opens the Android save file dialog and writes the JSON backup.
  /// Returns `true` if written, `false` if canceled by the user.
  Future<bool> createLocalBackup() async {
    final jsonString = await exportToJsonString();
    final bytes = Uint8List.fromList(utf8.encode(jsonString));
    final fileName =
        'marriage_planner_backup_${DateFormatter.todayStorageDate()}.json';

    try {
      final savedUri = await _gateway.saveBackupBytes(
        fileName: fileName,
        bytes: bytes,
      );
      return savedUri != null;
    } catch (error) {
      throw BackupFailure('Could not save backup file.', error);
    }
  }

  /// Picks and validates a local backup file without modifying the database.
  /// Returns `null` if the user canceled the picker.
  Future<ValidatedBackupPayload?> pickAndValidateBackup() async {
    final Uint8List? bytes;
    try {
      bytes = await _gateway.pickBackupBytes();
    } catch (error) {
      throw BackupFailure('Could not read selected backup file.', error);
    }
    if (bytes == null) return null;

    final String content;
    try {
      content = utf8.decode(bytes);
    } catch (error) {
      throw BackupFailure('Backup file is not valid UTF-8 text.', error);
    }
    return parseAndValidateJson(content);
  }

  /// Strictly validates JSON format, app ID, schema version, field types,
  /// enum constraints, and foreign-key integrity.
  ValidatedBackupPayload parseAndValidateJson(String rawJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (error) {
      throw BackupFailure('Backup file is not valid JSON.', error);
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BackupFailure('Invalid backup structure.');
    }

    if (decoded['app'] != AppConstants.backupAppIdentifier) {
      throw const BackupFailure(
        'Selected file is not a Marriage Planner backup.',
      );
    }

    final schemaVersion = decoded['schema_version'];
    if (schemaVersion is! int ||
        schemaVersion < 1 ||
        schemaVersion > AppConstants.backupSchemaVersion) {
      throw const BackupFailure('Unsupported backup schema version.');
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackupFailure('Backup is missing the data section.');
    }

    final rawCategories = _requireList(data, 'expense_categories');
    final rawExpenses = _requireList(data, 'expenses');
    final rawMembers = _requireList(data, 'invitation_members');
    final rawTasks = _requireList(data, 'tasks');
    final rawSettings = _requireList(data, 'app_settings');

    final categoryIds = <int>{};
    final categoryNamesLower = <String>{};
    final categories = <ExpenseCategoriesCompanion>[];

    for (final item in rawCategories) {
      final map = _requireMap(item, 'expense_categories');
      final id = _requirePositiveInt(map, 'id', 'expense_categories');
      final name = _requireNonEmptyString(
        map,
        'name',
        'expense_categories',
        maxLength: 60,
      );
      final createdAt = _requireInt(map, 'created_at', 'expense_categories');

      if (!categoryIds.add(id)) {
        throw const BackupFailure('Backup contains duplicate category IDs.');
      }
      if (!categoryNamesLower.add(name.toLowerCase())) {
        throw const BackupFailure('Backup contains duplicate category names.');
      }
      categories.add(
        ExpenseCategoriesCompanion.insert(
          id: Value(id),
          name: name,
          createdAt: createdAt,
        ),
      );
    }

    final expenseIds = <int>{};
    final expenses = <ExpensesCompanion>[];
    for (final item in rawExpenses) {
      final map = _requireMap(item, 'expenses');
      final id = _requirePositiveInt(map, 'id', 'expenses');
      final categoryId = _requirePositiveInt(map, 'category_id', 'expenses');
      final title = _requireNonEmptyString(
        map,
        'title',
        'expenses',
        maxLength: 120,
      );
      final amountPaise = _requirePositiveInt(map, 'amount_paise', 'expenses');
      final expenseDate = _requireNonEmptyString(
        map,
        'expense_date',
        'expenses',
      );
      if (DateFormatter.tryParseStorageDate(expenseDate) == null) {
        throw const BackupFailure('Backup contains an invalid expense date.');
      }
      final createdAt = _requireInt(map, 'created_at', 'expenses');
      final updatedAt = _requireInt(map, 'updated_at', 'expenses');

      if (!expenseIds.add(id)) {
        throw const BackupFailure('Backup contains duplicate expense IDs.');
      }
      if (!categoryIds.contains(categoryId)) {
        throw const BackupFailure(
          'Backup contains an expense referencing a missing category.',
        );
      }

      expenses.add(
        ExpensesCompanion.insert(
          id: Value(id),
          categoryId: categoryId,
          title: title,
          amountPaise: amountPaise,
          expenseDate: expenseDate,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      );
    }

    final memberIds = <int>{};
    final members = <InvitationMembersCompanion>[];
    for (final item in rawMembers) {
      final map = _requireMap(item, 'invitation_members');
      final id = _requirePositiveInt(map, 'id', 'invitation_members');
      final name = _requireNonEmptyString(
        map,
        'name',
        'invitation_members',
        maxLength: 120,
      );
      final address = _optionalString(map, 'address', 'invitation_members');
      final mobileNumber = _optionalString(
        map,
        'mobile_number',
        'invitation_members',
      );
      final district = _optionalString(map, 'district', 'invitation_members');
      final taluk = _optionalString(map, 'taluk', 'invitation_members');
      final status = _requireNonEmptyString(
        map,
        'invitation_status',
        'invitation_members',
      );
      if (status != InvitationStatusValues.given &&
          status != InvitationStatusValues.notGiven) {
        throw const BackupFailure(
          'Backup contains an invalid invitation status.',
        );
      }
      final createdAt = _requireInt(map, 'created_at', 'invitation_members');
      final updatedAt = _requireInt(map, 'updated_at', 'invitation_members');

      if (!memberIds.add(id)) {
        throw const BackupFailure('Backup contains duplicate member IDs.');
      }

      members.add(
        InvitationMembersCompanion.insert(
          id: Value(id),
          name: name,
          address: Value(address),
          mobileNumber: Value(mobileNumber),
          district: Value(district),
          taluk: Value(taluk),
          invitationStatus: Value(status),
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      );
    }

    final taskIds = <int>{};
    final tasks = <TasksCompanion>[];
    for (final item in rawTasks) {
      final map = _requireMap(item, 'tasks');
      final id = _requirePositiveInt(map, 'id', 'tasks');
      final title = _requireNonEmptyString(
        map,
        'title',
        'tasks',
        maxLength: 160,
      );
      final isCompleted = map['is_completed'];
      if (isCompleted is! bool) {
        throw const BackupFailure('Backup contains an invalid task completion flag.');
      }
      final createdAt = _requireInt(map, 'created_at', 'tasks');
      final updatedAt = _requireInt(map, 'updated_at', 'tasks');

      if (!taskIds.add(id)) {
        throw const BackupFailure('Backup contains duplicate task IDs.');
      }

      tasks.add(
        TasksCompanion.insert(
          id: Value(id),
          title: title,
          isCompleted: Value(isCompleted),
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      );
    }

    final settingKeys = <String>{};
    final settings = <AppSettingsCompanion>[];
    for (final item in rawSettings) {
      final map = _requireMap(item, 'app_settings');
      final key = _requireNonEmptyString(map, 'key', 'app_settings');
      final value = _requireNonEmptyString(map, 'value', 'app_settings');
      if (key == AppConstants.themeModeSettingKey &&
          value != 'system' &&
          value != 'light' &&
          value != 'dark') {
        throw const BackupFailure('Backup contains an invalid theme_mode setting.');
      }
      if (!settingKeys.add(key)) {
        throw const BackupFailure('Backup contains duplicate setting keys.');
      }
      settings.add(AppSettingsCompanion.insert(key: key, value: value));
    }

    return ValidatedBackupPayload(
      categories: categories,
      expenses: expenses,
      members: members,
      tasks: tasks,
      settings: settings,
    );
  }

  /// Replaces all local data atomically with [payload] inside one transaction.
  Future<void> restoreValidatedBackup(ValidatedBackupPayload payload) async {
    try {
      await _db.transaction(() async {
        // Delete in foreign-key safe order.
        await _db.delete(_db.expenses).go();
        await _db.delete(_db.expenseCategories).go();
        await _db.delete(_db.invitationMembers).go();
        await _db.delete(_db.tasks).go();
        await _db.delete(_db.appSettings).go();

        await _db.batch((b) {
          if (payload.categories.isNotEmpty) {
            b.insertAll(_db.expenseCategories, payload.categories);
          }
          if (payload.expenses.isNotEmpty) {
            b.insertAll(_db.expenses, payload.expenses);
          }
          if (payload.members.isNotEmpty) {
            b.insertAll(_db.invitationMembers, payload.members);
          }
          if (payload.tasks.isNotEmpty) {
            b.insertAll(_db.tasks, payload.tasks);
          }
          if (payload.settings.isNotEmpty) {
            b.insertAll(_db.appSettings, payload.settings);
          } else {
            b.insert(
              _db.appSettings,
              AppSettingsCompanion.insert(
                key: AppConstants.themeModeSettingKey,
                value: 'system',
              ),
            );
          }
        });
      });
    } catch (error) {
      throw BackupFailure(
        'Restore failed and all existing data was preserved.',
        error,
      );
    }
  }

  List<dynamic> _requireList(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! List<dynamic>) {
      throw BackupFailure('Backup is missing valid "$key" list.');
    }
    return value;
  }

  Map<String, dynamic> _requireMap(Object? item, String section) {
    if (item is! Map<String, dynamic>) {
      throw BackupFailure('Invalid record format in "$section".');
    }
    return item;
  }

  int _requireInt(Map<String, dynamic> map, String key, String section) {
    final value = map[key];
    if (value is! int) {
      throw BackupFailure('Invalid integer "$key" in "$section".');
    }
    return value;
  }

  int _requirePositiveInt(
    Map<String, dynamic> map,
    String key,
    String section,
  ) {
    final value = _requireInt(map, key, section);
    if (value <= 0) {
      throw BackupFailure('Field "$key" in "$section" must be positive.');
    }
    return value;
  }

  String _requireNonEmptyString(
    Map<String, dynamic> map,
    String key,
    String section, {
    int? maxLength,
  }) {
    final value = map[key];
    if (value is! String || value.trim().isEmpty) {
      throw BackupFailure('Missing or empty "$key" in "$section".');
    }
    final trimmed = value.trim();
    if (maxLength != null && trimmed.length > maxLength) {
      throw BackupFailure('Field "$key" in "$section" exceeds max length.');
    }
    return trimmed;
  }

  String? _optionalString(
    Map<String, dynamic> map,
    String key,
    String section,
  ) {
    final value = map[key];
    if (value == null) return null;
    if (value is! String) {
      throw BackupFailure('Invalid string "$key" in "$section".');
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
