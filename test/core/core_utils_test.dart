import 'package:flutter_test/flutter_test.dart';
import 'package:marriageplanner/core/utils/currency_formatter.dart';
import 'package:marriageplanner/core/utils/date_formatter.dart';
import 'package:marriageplanner/core/utils/validators.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats whole rupees in Indian numbering without decimals', () {
      expect(CurrencyFormatter.formatInr(0), '₹0');
      expect(CurrencyFormatter.formatInr(50000), '₹500');
      expect(CurrencyFormatter.formatInr(12500000), '₹1,25,000');
    });

    test('formats fractional paise with 2 decimals', () {
      expect(CurrencyFormatter.formatInr(15050), '₹150.50');
      expect(CurrencyFormatter.formatInr(1234505), '₹12,345.05');
    });

    test('parses valid rupee strings to integer paise', () {
      expect(CurrencyFormatter.parseRupeesToPaise('100'), 10000);
      expect(CurrencyFormatter.parseRupeesToPaise('1,250.5'), 125050);
      expect(CurrencyFormatter.parseRupeesToPaise('99.05'), 9905);
    });

    test('rejects zero, negative, malformed, or >2 decimal inputs', () {
      expect(CurrencyFormatter.parseRupeesToPaise(''), isNull);
      expect(CurrencyFormatter.parseRupeesToPaise('0'), isNull);
      expect(CurrencyFormatter.parseRupeesToPaise('0.00'), isNull);
      expect(CurrencyFormatter.parseRupeesToPaise('-50'), isNull);
      expect(CurrencyFormatter.parseRupeesToPaise('12.345'), isNull);
      expect(CurrencyFormatter.parseRupeesToPaise('abc'), isNull);
    });
  });

  group('DateFormatter', () {
    test('serializes and parses local calendar dates strictly', () {
      final date = DateTime(2026, 12, 2, 23, 59);
      final stored = DateFormatter.toStorageDate(date);
      expect(stored, '2026-12-02');
      expect(DateFormatter.tryParseStorageDate(stored), DateTime(2026, 12, 2));
      expect(DateFormatter.formatDisplayDate(stored), '02 Dec 2026');
    });

    test('rejects invalid calendar dates', () {
      expect(DateFormatter.tryParseStorageDate('2026-02-30'), isNull);
      expect(DateFormatter.tryParseStorageDate('02-12-2026'), isNull);
    });
  });

  group('Validators', () {
    test('requiredText rejects blank or whitespace strings', () {
      expect(Validators.requiredText(null, 'Name'), isNotNull);
      expect(Validators.requiredText('   ', 'Name'), isNotNull);
      expect(Validators.requiredText('Aarav', 'Name'), isNull);
    });

    test('positiveInrAmount enforces positive amounts', () {
      expect(Validators.positiveInrAmount(''), isNotNull);
      expect(Validators.positiveInrAmount('0'), isNotNull);
      expect(Validators.positiveInrAmount('250.50'), isNull);
    });

    test('optionalMobileNumber permits empty or exact 10-digit numbers only', () {
      expect(Validators.optionalMobileNumber(''), isNull);
      expect(Validators.optionalMobileNumber(null), isNull);
      expect(Validators.optionalMobileNumber('9876543210'), isNull);
      expect(Validators.optionalMobileNumber('987654321'), isNotNull);
      expect(Validators.optionalMobileNumber('98765432101'), isNotNull);
      expect(Validators.optionalMobileNumber('+91 98765-43210'), isNotNull);
      expect(Validators.optionalMobileNumber('123'), isNotNull);
    });
  });
}
