import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/database/database_provider.dart';
import 'package:marriageplanner/features/backup_restore/data/json_backup_service.dart';

/// Provides [JsonBackupService] wired to [appDatabaseProvider].
final jsonBackupServiceProvider = Provider<JsonBackupService>((ref) {
  return JsonBackupService(ref.watch(appDatabaseProvider));
});
