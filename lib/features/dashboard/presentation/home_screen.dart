import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:marriageplanner/core/constants/app_constants.dart';
import 'package:marriageplanner/core/utils/currency_formatter.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';
import 'package:marriageplanner/features/expenses/application/expenses_providers.dart';
import 'package:marriageplanner/features/invitations/application/invitations_providers.dart';
import 'package:marriageplanner/routing/app_router.dart';
import 'package:marriageplanner/theme/app_theme.dart';

/// Home screen presenting Total Spent with expandable category breakdown,
/// 3-tile Invitation Summary deep-links, logo header, and top-right Settings.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _categoriesExpanded = false;

  void _openInvitationsWithFilter(InvitationFilter filter) {
    ref.read(invitationFilterProvider.notifier).setFilter(filter);
    context.go(AppRoutes.invitations);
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
    final summaryColors =
        theme.extension<AppSummaryColors>() ?? AppSummaryColors.light;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                AppConstants.appLogoAsset,
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Marriage Planner'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Expense Summary',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: summaryColors.totalContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Spent',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: summaryColors.totalAccent,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          CurrencyFormatter.formatInr(totalPaise),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: summaryColors.totalAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      setState(() {
                        _categoriesExpanded = !_categoriesExpanded;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Category Breakdown',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            _categoriesExpanded
                                ? Icons.expand_less
                                : Icons.expand_more,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_categoriesExpanded) ...[
                    const SizedBox(height: 8),
                    for (final item in categorySummaries)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 4,
                        ),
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.mail_outline,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Invitation Summary',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _InvitationMetricTile(
                            label: 'Total',
                            count: invitationCounts.total,
                            backgroundColor: summaryColors.totalContainer,
                            accentColor: summaryColors.totalAccent,
                            onTap: () =>
                                _openInvitationsWithFilter(InvitationFilter.all),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _InvitationMetricTile(
                            label: 'Given',
                            count: invitationCounts.given,
                            backgroundColor: summaryColors.givenContainer,
                            accentColor: summaryColors.givenAccent,
                            icon: Icons.check_circle_outline,
                            onTap: () => _openInvitationsWithFilter(
                              InvitationFilter.given,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _InvitationMetricTile(
                            label: 'Not Given',
                            count: invitationCounts.notGiven,
                            backgroundColor: summaryColors.notGivenContainer,
                            accentColor: summaryColors.notGivenAccent,
                            icon: Icons.pending_actions_outlined,
                            onTap: () => _openInvitationsWithFilter(
                              InvitationFilter.notGiven,
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _InvitationMetricTile extends StatelessWidget {
  const _InvitationMetricTile({
    required this.label,
    required this.count,
    required this.backgroundColor,
    required this.accentColor,
    required this.onTap,
    this.icon,
  });

  final String label;
  final int count;
  final Color backgroundColor;
  final Color accentColor;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accentColor.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: accentColor),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
