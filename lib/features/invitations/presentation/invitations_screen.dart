import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/widgets/confirm_dialog.dart';
import 'package:marriageplanner/core/widgets/feedback_helpers.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';
import 'package:marriageplanner/features/invitations/application/invitations_providers.dart';
import 'package:marriageplanner/features/invitations/presentation/member_form_dialog.dart';
import 'package:marriageplanner/theme/app_theme.dart';

/// Individual invitation member management page with left-aligned status &
/// Taluk selector bars, compact single-line rows, and expandable details.
class InvitationsScreen extends ConsumerStatefulWidget {
  const InvitationsScreen({super.key});

  @override
  ConsumerState<InvitationsScreen> createState() => _InvitationsScreenState();
}

class _InvitationsScreenState extends ConsumerState<InvitationsScreen> {
  late final TextEditingController _searchController;
  final Set<int> _expandedMemberIds = <int>{};

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(invitationSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleExpanded(int memberId) {
    setState(() {
      if (!_expandedMemberIds.remove(memberId)) {
        _expandedMemberIds.add(memberId);
      }
    });
  }

  Future<void> _toggleStatus(InvitationMember member) async {
    try {
      await ref.read(invitationRepositoryProvider).toggleStatus(member);
    } on AppFailure catch (failure) {
      if (mounted) showErrorSnackBar(context, failure.message);
    }
  }

  Future<void> _deleteMember(InvitationMember member) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete Member',
      message: 'Delete "${member.name}" from invitations?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(invitationRepositoryProvider).deleteMember(member.id);
      if (mounted) showSuccessSnackBar(context, 'Member deleted.');
    } on AppFailure catch (failure) {
      if (mounted) showErrorSnackBar(context, failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeFilter = ref.watch(invitationFilterProvider);
    final selectedTaluk = ref.watch(invitationTalukFilterProvider);
    final sortOrder = ref.watch(invitationSortOrderProvider);
    final taluks = ref.watch(distinctTaluksStreamProvider).value ?? const [];
    final counts =
        ref.watch(invitationCountsStreamProvider).value ??
        InvitationCounts.zero;
    final membersAsync = ref.watch(filteredMembersStreamProvider);
    final query = ref.watch(invitationSearchQueryProvider);
    final theme = Theme.of(context);
    final summaryColors =
        theme.extension<AppSummaryColors>() ?? AppSummaryColors.light;

    final effectiveTaluk =
        selectedTaluk != null &&
                taluks.any(
                  (t) => t.toLowerCase() == selectedTaluk.toLowerCase(),
                )
            ? selectedTaluk
            : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invitations'),
        actions: [
          PopupMenuButton<InvitationSortOrder>(
            tooltip: 'Sort members',
            icon: const Icon(Icons.sort),
            initialValue: sortOrder,
            onSelected: (value) => ref
                .read(invitationSortOrderProvider.notifier)
                .setSortOrder(value),
            itemBuilder: (_) => [
              for (final option in InvitationSortOrder.values)
                CheckedPopupMenuItem<InvitationSortOrder>(
                  value: option,
                  checked: sortOrder == option,
                  child: Text(option.label),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search members by name',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(invitationSearchQueryProvider.notifier)
                              .setQuery('');
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                ref
                    .read(invitationSearchQueryProvider.notifier)
                    .setQuery(value);
              },
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('All (${counts.total})'),
                    selected: activeFilter == InvitationFilter.all,
                    onSelected: (_) => ref
                        .read(invitationFilterProvider.notifier)
                        .setFilter(InvitationFilter.all),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('Given (${counts.given})'),
                    selected: activeFilter == InvitationFilter.given,
                    onSelected: (_) => ref
                        .read(invitationFilterProvider.notifier)
                        .setFilter(InvitationFilter.given),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('Not Given (${counts.notGiven})'),
                    selected: activeFilter == InvitationFilter.notGiven,
                    onSelected: (_) => ref
                        .read(invitationFilterProvider.notifier)
                        .setFilter(InvitationFilter.notGiven),
                  ),
                ],
              ),
            ),
          ),
          if (taluks.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All Taluks'),
                      selected: effectiveTaluk == null,
                      onSelected: (_) => ref
                          .read(invitationTalukFilterProvider.notifier)
                          .setTaluk(null),
                    ),
                    for (final taluk in taluks) ...[
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(taluk),
                        selected:
                            effectiveTaluk?.toLowerCase() ==
                            taluk.toLowerCase(),
                        onSelected: (_) => ref
                            .read(invitationTalukFilterProvider.notifier)
                            .setTaluk(taluk),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 4),
          Expanded(
            child: membersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(error.toString())),
              data: (members) {
                if (members.isEmpty) {
                  return const Center(
                    child: Text('No invitation members found.'),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: members.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final member = members[index];
                    final isGiven =
                        member.invitationStatus == InvitationStatusValues.given;
                    final isExpanded = _expandedMemberIds.contains(member.id);

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () => _toggleExpanded(member.id),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              member.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            isExpanded
                                                ? Icons.expand_less
                                                : Icons.expand_more,
                                            size: 18,
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                isGiven
                                    ? FilledButton.tonal(
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              summaryColors.givenContainer,
                                          foregroundColor:
                                              summaryColors.givenAccent,
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 4,
                                          ),
                                        ),
                                        onPressed: () => _toggleStatus(member),
                                        child: const Text('Given'),
                                      )
                                    : OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              summaryColors.notGivenAccent,
                                          side: BorderSide(
                                            color: summaryColors.notGivenAccent
                                                .withValues(alpha: 0.5),
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 4,
                                          ),
                                        ),
                                        onPressed: () => _toggleStatus(member),
                                        child: const Text('Not Given'),
                                      ),
                                PopupMenuButton<String>(
                                  tooltip: 'Member actions',
                                  icon: const Icon(Icons.more_vert),
                                  onSelected: (action) {
                                    if (action == 'edit') {
                                      showMemberFormDialog(
                                        context,
                                        existing: member,
                                      );
                                    } else if (action == 'delete') {
                                      _deleteMember(member);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (isExpanded) ...[
                              const Divider(height: 8),
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 6,
                                  top: 2,
                                ),
                                child: _MemberDetailsPanel(member: member),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Member',
        onPressed: () => showMemberFormDialog(context),
        child: const Icon(Icons.person_add_alt_1),
      ),
    );
  }
}

class _MemberDetailsPanel extends StatelessWidget {
  const _MemberDetailsPanel({required this.member});

  final InvitationMember member;

  @override
  Widget build(BuildContext context) {
    final details = <(IconData, String, String)>[
      if (member.mobileNumber != null)
        (Icons.phone_outlined, 'Mobile', member.mobileNumber!),
      if (member.taluk != null)
        (Icons.map_outlined, 'Taluk', member.taluk!),
      if (member.district != null)
        (Icons.location_city_outlined, 'District', member.district!),
      if (member.address != null)
        (Icons.home_outlined, 'Address', member.address!),
    ];

    if (details.isEmpty) {
      return Text(
        'No additional details added.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (icon, label, value) in details)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  '$label: ',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Expanded(
                  child: Text(
                    value,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
