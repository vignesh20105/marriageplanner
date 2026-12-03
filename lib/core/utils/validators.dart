import 'package:marriageplanner/core/utils/currency_formatter.dart';

/// Shared form and domain validators.
abstract final class Validators {
  /// Validates a required trimmed text field.
  static String? requiredText(
    String? value,
    String fieldName, {
    int maxLength = 100,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$fieldName is required.';
    }
    if (trimmed.length > maxLength) {
      return '$fieldName must be at most $maxLength characters.';
    }
    return null;
  }

  /// Validates a positive INR amount string (up to 2 decimal places).
  static String? positiveInrAmount(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Amount is required.';
    }
    final paise = CurrencyFormatter.parseRupeesToPaise(trimmed);
    if (paise == null || paise <= 0) {
      return 'Enter a valid amount greater than 0.';
    }
    return null;
  }

  /// Validates an optional mobile number (empty allowed; otherwise exactly 10 digits).
  static String? optionalMobileNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (!RegExp(r'^\d{10}$').hasMatch(trimmed)) {
      return 'Enter a valid 10-digit mobile number.';
    }
    return null;
  }
}
