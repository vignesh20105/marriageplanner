import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/date_formatter.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/expenses_dao.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Abstraction over platform PDF file saving for offline testability.
abstract interface class PdfExportGateway {
  Future<Uri?> savePdfBytes({
    required String fileName,
    required Uint8List bytes,
  });
}

/// Default Android SAF implementation using `file_picker`.
class FilePickerPdfExportGateway implements PdfExportGateway {
  const FilePickerPdfExportGateway();

  @override
  Future<Uri?> savePdfBytes({
    required String fileName,
    required Uint8List bytes,
  }) {
    return FilePicker.saveFile(
      dialogTitle: 'Save Expense Report PDF',
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/pdf',
    );
  }
}

/// Offline PDF generator exporting category-wise summary and all expense
/// records with amounts (excluding invitation member data).
class ExpensePdfService {
  ExpensePdfService(this._db, {PdfExportGateway? gateway})
    : _gateway = gateway ?? const FilePickerPdfExportGateway();

  final AppDatabase _db;
  final PdfExportGateway _gateway;

  static final NumberFormat _wholeRsFormat = NumberFormat('#,##,##0', 'en_IN');
  static final NumberFormat _decimalRsFormat = NumberFormat(
    '#,##,##0.00',
    'en_IN',
  );

  /// Formats integer [amountPaise] using ASCII-safe `Rs.` for built-in PDF fonts.
  static String formatPdfInr(int amountPaise) {
    final rupees = amountPaise / 100.0;
    if (amountPaise % 100 == 0) {
      return 'Rs. ${_wholeRsFormat.format(rupees)}';
    }
    return 'Rs. ${_decimalRsFormat.format(rupees)}';
  }

  /// Builds PDF bytes listing total spent, category-wise summary, and all
  /// expense records with amounts (no invitation members).
  Future<Uint8List> buildExpenseReportPdfBytes() async {
    try {
      final items = await _db.expensesDao.getExpensesSorted(
        ExpenseSortOrder.newestFirst,
      );
      final categorySummaries = await _db.expensesDao.getCategorySummaries();
      final totalPaise = items.fold<int>(
        0,
        (sum, item) => sum + item.expense.amountPaise,
      );
      final generatedDate = DateFormatter.formatDisplayDate(
        DateFormatter.todayStorageDate(),
      );

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(28),
          build: (context) => [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Marriage Planner - Expense Report',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#0F3460'),
                    ),
                  ),
                  pw.Text(
                    'Generated: $generatedDate',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#EBF1F6'),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Total Spent',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    formatPdfInr(totalPaise),
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#0F3460'),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 18),
            pw.Text(
              'Category-Wise Summary',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex('#0F3460'),
              ),
            ),
            pw.SizedBox(height: 8),
            if (categorySummaries.isEmpty)
              pw.Text(
                'No expense categories defined.',
                style: const pw.TextStyle(fontSize: 11),
              )
            else
              pw.TableHelper.fromTextArray(
                headers: const ['Category', 'Amount'],
                data: [
                  for (final summary in categorySummaries)
                    [
                      summary.categoryName,
                      formatPdfInr(summary.totalPaise),
                    ],
                ],
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                  fontSize: 10,
                ),
                headerDecoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#0F3460'),
                ),
                cellStyle: const pw.TextStyle(fontSize: 10),
                cellAlignment: pw.Alignment.centerLeft,
                cellAlignments: const {1: pw.Alignment.centerRight},
                border: pw.TableBorder.all(
                  color: PdfColor.fromHex('#CBD5E1'),
                  width: 0.5,
                ),
                cellPadding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
              ),
            pw.SizedBox(height: 18),
            pw.Text(
              'Expense Records',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex('#0F3460'),
              ),
            ),
            pw.SizedBox(height: 8),
            if (items.isEmpty)
              pw.Text(
                'No expenses recorded.',
                style: const pw.TextStyle(fontSize: 12),
              )
            else
              pw.TableHelper.fromTextArray(
                headers: const ['Date', 'Expense Name', 'Category', 'Amount'],
                data: [
                  for (final item in items)
                    [
                      DateFormatter.formatDisplayDate(item.expense.expenseDate),
                      item.expense.title,
                      item.categoryName,
                      formatPdfInr(item.expense.amountPaise),
                    ],
                ],
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                  fontSize: 10,
                ),
                headerDecoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#0F3460'),
                ),
                cellStyle: const pw.TextStyle(fontSize: 10),
                cellAlignment: pw.Alignment.centerLeft,
                cellAlignments: const {3: pw.Alignment.centerRight},
                border: pw.TableBorder.all(
                  color: PdfColor.fromHex('#CBD5E1'),
                  width: 0.5,
                ),
                cellPadding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
              ),
          ],
        ),
      );

      return await doc.save();
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Failed to generate expense PDF.',
      );
    }
  }

  /// Generates and writes the expense-only PDF via Android SAF.
  /// Returns `true` if saved, `false` if canceled by the user.
  Future<bool> downloadExpenseReportPdf() async {
    final bytes = await buildExpenseReportPdfBytes();
    final fileName =
        'marriage_planner_expenses_${DateFormatter.todayStorageDate()}.pdf';
    try {
      final uri = await _gateway.savePdfBytes(fileName: fileName, bytes: bytes);
      return uri != null;
    } catch (error) {
      throw BackupFailure('Could not save expense PDF.', error);
    }
  }
}
