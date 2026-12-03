import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/currency_formatter.dart';
import 'package:marriageplanner/core/widgets/feedback_helpers.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';
import 'package:marriageplanner/features/expenses/application/expenses_providers.dart';
import 'package:marriageplanner/features/invitations/application/invitations_providers.dart';
import 'package:marriageplanner/features/reports/application/reports_providers.dart';

/// Offline Reports screen showing high-level summary cards and an offline
/// Download PDF action exporting expenses alone (without invitation members).
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _isExporting = false;

  Future<void> _downloadPdf() async {
    setState(() => _isExporting = true);
    try {
      final saved = await ref
          .read(expensePdfServiceProvider)
          .downloadExpenseReportPdf();
      if (!mounted) return;
      if (saved) {
        showSuccessSnackBar(context, 'Expense PDF report saved.');
      }
    } on AppFailure catch (failure) {
      if (mounted) showErrorSnackBar(context, failure.message);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPaise = ref.watch(totalSpentPaiseStreamProvider).value ?? 0;
    final categorySummaries =
        ref.watch(categoryExpenseSummariesStreamProvider).value ?? const [];
    final invitationCounts =
        ref.watch(invitationCountsStreamProvider).value ??
        InvitationCounts.zero;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Total Expense Report',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text('Total Spent', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.formatInr(totalPaise),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _isExporting ? null : _downloadPdf,
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: Text(
                      _isExporting ? 'Generating PDF...' : 'Download PDF',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Category-Wise Expense Report',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  if (categorySummaries.isEmpty)
                    const Text('No expense categories available.')
                  else
                    for (final item in categorySummaries)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(item.categoryName)),
                            Text(
                              CurrencyFormatter.formatInr(item.totalPaise),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Invitation Status Report',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _ReportRow(
                    label: 'Total Members',
                    value: '${invitationCounts.total}',
                  ),
                  const SizedBox(height: 8),
                  _ReportRow(
                    label: 'Given',
                    value: '${invitationCounts.given}',
                  ),
                  const SizedBox(height: 8),
                  _ReportRow(
                    label: 'Not Given',
                    value: '${invitationCounts.notGiven}',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  const _ReportRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
