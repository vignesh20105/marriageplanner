import 'package:intl/intl.dart';

/// Formats and parses fixed INR (`₹`) amounts stored as integer paise.
abstract final class CurrencyFormatter {
  static final NumberFormat _wholeInrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _decimalInrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final RegExp _amountPattern = RegExp(r'^\d+(\.\d{1,2})?$');

  /// Formats integer [amountPaise] as Indian Rupee currency (e.g. `₹1,25,000`).
  static String formatInr(int amountPaise) {
    final rupees = amountPaise / 100.0;
    if (amountPaise % 100 == 0) {
      return _wholeInrFormat.format(rupees);
    }
    return _decimalInrFormat.format(rupees);
  }

  /// Parses a rupee input string into integer paise, returning `null` if invalid or <= 0.
  static int? parseRupeesToPaise(String raw) {
    final trimmed = raw.trim().replaceAll(',', '');
    if (trimmed.isEmpty || !_amountPattern.hasMatch(trimmed)) {
      return null;
    }
    final parts = trimmed.split('.');
    final whole = int.tryParse(parts[0]);
    if (whole == null) return null;
    var paisePart = 0;
    if (parts.length == 2) {
      final frac = parts[1].padRight(2, '0');
      paisePart = int.tryParse(frac) ?? -1;
      if (paisePart < 0) return null;
    }
    final totalPaise = whole * 100 + paisePart;
    return totalPaise > 0 ? totalPaise : null;
  }

  /// Formats integer [amountPaise] as a plain numeric string for form pre-fill.
  static String formatPaiseForInput(int amountPaise) {
    if (amountPaise % 100 == 0) {
      return (amountPaise ~/ 100).toString();
    }
    final whole = amountPaise ~/ 100;
    final frac = (amountPaise % 100).abs().toString().padLeft(2, '0');
    return '$whole.$frac';
  }
}
