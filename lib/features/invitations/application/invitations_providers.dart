import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';
import 'package:marriageplanner/database/database_provider.dart';
import 'package:marriageplanner/features/invitations/data/invitation_repository.dart';

/// Provides [InvitationRepository].
final invitationRepositoryProvider = Provider<InvitationRepository>((ref) {
  return InvitationRepository(ref.watch(appDatabaseProvider).invitationsDao);
});

/// Shared invitation status filter (`All`, `Given`, `Not Given`).
class InvitationFilterNotifier extends Notifier<InvitationFilter> {
  @override
  InvitationFilter build() => InvitationFilter.all;

  void setFilter(InvitationFilter filter) {
    state = filter;
  }
}

final invitationFilterProvider =
    NotifierProvider<InvitationFilterNotifier, InvitationFilter>(
      InvitationFilterNotifier.new,
    );

/// Holds the active Taluk filter (`null` = All Taluks).
class InvitationTalukFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setTaluk(String? taluk) {
    state = taluk;
  }
}

final invitationTalukFilterProvider =
    NotifierProvider<InvitationTalukFilterNotifier, String?>(
      InvitationTalukFilterNotifier.new,
    );

/// Holds the active sort order on the Invitations page (`Name (A-Z)` / `Taluk (A-Z)`).
class InvitationSortOrderNotifier extends Notifier<InvitationSortOrder> {
  @override
  InvitationSortOrder build() => InvitationSortOrder.nameAsc;

  void setSortOrder(InvitationSortOrder sortOrder) {
    state = sortOrder;
  }
}

final invitationSortOrderProvider =
    NotifierProvider<InvitationSortOrderNotifier, InvitationSortOrder>(
      InvitationSortOrderNotifier.new,
    );

/// Holds the current search query on the Invitations page.
class InvitationSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) {
    state = query;
  }
}

final invitationSearchQueryProvider =
    NotifierProvider<InvitationSearchQueryNotifier, String>(
      InvitationSearchQueryNotifier.new,
    );

/// Streams total, given, and not-given invitation counts.
final invitationCountsStreamProvider = StreamProvider<InvitationCounts>((ref) {
  return ref.watch(invitationRepositoryProvider).watchCounts();
});

/// Streams distinct non-empty taluk names for quick filtering.
final distinctTaluksStreamProvider = StreamProvider<List<String>>((ref) {
  return ref.watch(invitationRepositoryProvider).watchDistinctTaluks();
});

/// Streams filtered, searched, and sorted invitation members.
final filteredMembersStreamProvider =
    StreamProvider<List<InvitationMember>>((ref) {
      final searchQuery = ref.watch(invitationSearchQueryProvider);
      final filter = ref.watch(invitationFilterProvider);
      final talukFilter = ref.watch(invitationTalukFilterProvider);
      final sortOrder = ref.watch(invitationSortOrderProvider);
      return ref.watch(invitationRepositoryProvider).watchMembers(
        searchQuery: searchQuery,
        filter: filter,
        talukFilter: talukFilter,
        sortOrder: sortOrder,
      );
    });
