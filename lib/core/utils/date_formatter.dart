import 'package:intl/intl.dart';

/// Formats and validates local calendar dates (`YYYY-MM-DD`) without UTC shift.
abstract final class DateFormatter {
  static final DateFormat _displayFormat = DateFormat('dd MMM yyyy');
  static final RegExp _storagePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Returns today's local calendar date as `YYYY-MM-DD`.
  static String todayStorageDate() => toStorageDate(DateTime.now());

  /// Converts a [DateTime] to `YYYY-MM-DD` using its local calendar fields.
  static String toStorageDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a strict `YYYY-MM-DD` string into a local [DateTime], or returns `null`.
  static DateTime? tryParseStorageDate(String raw) {
    if (!_storagePattern.hasMatch(raw)) {
      return null;
    }
    final parts = raw.split('-');
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return null;
    }
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }

  /// Formats a `YYYY-MM-DD` string for display (e.g. `02 Dec 2026`).
  static String formatDisplayDate(String storageDate) {
    final parsed = tryParseStorageDate(storageDate);
    if (parsed == null) return storageDate;
    return _displayFormat.format(parsed);
  }
}
