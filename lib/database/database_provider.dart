import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/database/app_database.dart';

/// Root Riverpod provider supplying the singleton [AppDatabase] instance.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
