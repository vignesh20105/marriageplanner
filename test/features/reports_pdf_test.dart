import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';
import 'package:marriageplanner/features/reports/data/expense_pdf_service.dart';

class _FakePdfExportGateway implements PdfExportGateway {
  Uint8List? savedBytes;
  String? savedFileName;
  bool cancel = false;

  @override
  Future<Uri?> savePdfBytes({
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (cancel) return null;
    savedFileName = fileName;
    savedBytes = bytes;
    return Uri.file('/tmp/$fileName');
  }
}

/// Extracts readable text runs from uncompressed and Flate-compressed PDF streams.
String _extractPdfText(Uint8List bytes) {
  final raw = latin1.decode(bytes);
  final buffer = StringBuffer();
  final streamRegex = RegExp(r'stream\r?\n(.*?)\r?\nendstream', dotAll: true);
  final tokenRegex = RegExp(r'\[\(([^)]*)\)\]');

  void collectTokens(String content) {
    for (final token in tokenRegex.allMatches(content)) {
      buffer.write(token.group(1));
      buffer.write(' ');
    }
  }

  collectTokens(raw);
  for (final match in streamRegex.allMatches(raw)) {
    final streamBytes = latin1.encode(match.group(1)!);
    try {
      collectTokens(latin1.decode(zlib.decode(streamBytes)));
    } catch (_) {
      // Not zlib-compressed; raw text already inspected above.
    }
  }
  return buffer.toString();
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('ExpensePdfService generates valid expense-only PDF and omits invitation members', () async {
    final categories = await db.categoriesDao.getAllCategories();
    final venue = categories.firstWhere((c) => c.name == 'Venue');
    await db.expensesDao.insertExpense(
      categoryId: venue.id,
      title: 'Grand Mandap Booking',
      amountPaise: 4500000,
      expenseDate: '2026-12-02',
    );
    await db.invitationsDao.insertMember(
      name: 'Secret Guest Riya',
      district: 'Chennai',
      invitationStatus: InvitationStatusValues.given,
    );

    final gateway = _FakePdfExportGateway();
    final service = ExpensePdfService(db, gateway: gateway);

    final saved = await service.downloadExpenseReportPdf();
    expect(saved, isTrue);
    expect(gateway.savedFileName, endsWith('.pdf'));
    expect(gateway.savedBytes, isNotNull);

    final header = ascii.decode(gateway.savedBytes!.sublist(0, 5));
    expect(header, '%PDF-');

    final pdfText = _extractPdfText(gateway.savedBytes!);
    expect(pdfText, contains('Marriage Planner - Expense Report'));
    expect(pdfText, contains('Category-Wise Summary'));
    expect(pdfText, contains('Expense Records'));
    expect(pdfText, contains('Grand Mandap Booking'));
    expect(pdfText, contains('Venue'));
    expect(pdfText, contains('Catering'));
    expect(pdfText, contains('Rs. 45,000'));
    expect(pdfText, contains('Rs. 0'));
    expect(pdfText, isNot(contains('Secret Guest Riya')));
    expect(pdfText, isNot(contains('Invitation')));
  });

  test('ExpensePdfService handles zero expenses and save cancellation cleanly', () async {
    final gateway = _FakePdfExportGateway()..cancel = true;
    final service = ExpensePdfService(db, gateway: gateway);

    final bytes = await service.buildExpenseReportPdfBytes();
    final pdfText = _extractPdfText(bytes);
    expect(pdfText, contains('Rs. 0'));
    expect(pdfText, contains('No expenses recorded.'));

    expect(await service.downloadExpenseReportPdf(), isFalse);
  });
}
