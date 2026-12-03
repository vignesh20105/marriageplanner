import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/database/database_provider.dart';
import 'package:marriageplanner/features/reports/data/expense_pdf_service.dart';

/// Provides [ExpensePdfService] wired to [appDatabaseProvider].
final expensePdfServiceProvider = Provider<ExpensePdfService>((ref) {
  return ExpensePdfService(ref.watch(appDatabaseProvider));
});
