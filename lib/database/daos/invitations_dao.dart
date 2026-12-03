import 'package:drift/drift.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/tables/invitation_members_table.dart';

part 'invitations_dao.g.dart';

/// Persisted invitation status values for individual members.
abstract final class InvitationStatusValues {
  static const String given = 'given';
  static const String notGiven = 'not_given';
}

/// Filter options on the Invitations screen.
enum InvitationFilter {
  all('All'),
  given('Given'),
  notGiven('Not Given');

  const InvitationFilter(this.label);
  final String label;
}

/// Sort options on the Invitations screen.
enum InvitationSortOrder {
  nameAsc('Name (A-Z)'),
  talukAsc('Taluk (A-Z)');

  const InvitationSortOrder(this.label);
  final String label;
}

/// Live invitation member counts across all statuses.
class InvitationCounts {
  const InvitationCounts({
    required this.total,
    required this.given,
    required this.notGiven,
  });

  static const zero = InvitationCounts(total: 0, given: 0, notGiven: 0);

  final int total;
  final int given;
  final int notGiven;
}

/// Data access object for [InvitationMembers].
@DriftAccessor(tables: [InvitationMembers])
class InvitationsDao extends DatabaseAccessor<AppDatabase>
    with _$InvitationsDaoMixin {
  InvitationsDao(super.db);

  /// Streams total, given, and not-given counts reactively.
  Stream<InvitationCounts> watchCounts() {
    return select(invitationMembers).watch().map((rows) {
      var givenCount = 0;
      for (final member in rows) {
        if (member.invitationStatus == InvitationStatusValues.given) {
          givenCount++;
        }
      }
      final total = rows.length;
      return InvitationCounts(
        total: total,
        given: givenCount,
        notGiven: total - givenCount,
      );
    });
  }

  /// Streams distinct non-empty taluk names sorted alphabetically.
  Stream<List<String>> watchDistinctTaluks() {
    return select(invitationMembers).watch().map((rows) {
      final seen = <String, String>{};
      for (final row in rows) {
        final taluk = row.taluk?.trim();
        if (taluk != null && taluk.isNotEmpty) {
          seen.putIfAbsent(taluk.toLowerCase(), () => taluk);
        }
      }
      final list = seen.values.toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      return list;
    });
  }

  /// Streams members filtered by [filter], optional [talukFilter], and
  /// case-insensitive [searchQuery] on name, ordered by [sortOrder].
  Stream<List<InvitationMember>> watchMembers({
    String searchQuery = '',
    InvitationFilter filter = InvitationFilter.all,
    String? talukFilter,
    InvitationSortOrder sortOrder = InvitationSortOrder.nameAsc,
  }) {
    final trimmedQuery = searchQuery.trim().toLowerCase();
    final trimmedTaluk = talukFilter?.trim().toLowerCase();
    final query = select(invitationMembers);

    if (filter == InvitationFilter.given) {
      query.where(
        (t) => t.invitationStatus.equals(InvitationStatusValues.given),
      );
    } else if (filter == InvitationFilter.notGiven) {
      query.where(
        (t) => t.invitationStatus.equals(InvitationStatusValues.notGiven),
      );
    }

    if (trimmedTaluk != null && trimmedTaluk.isNotEmpty) {
      query.where((t) => t.taluk.lower().equals(trimmedTaluk));
    }

    if (trimmedQuery.isNotEmpty) {
      query.where((t) => t.name.lower().contains(trimmedQuery));
    }

    if (sortOrder == InvitationSortOrder.talukAsc) {
      query.orderBy([
        (t) => OrderingTerm(
          expression: const CustomExpression<int>(
            "CASE WHEN taluk IS NULL OR TRIM(taluk) = '' THEN 1 ELSE 0 END",
          ),
        ),
        (t) => OrderingTerm(
          expression: CustomExpression<String>('taluk COLLATE NOCASE'),
        ),
        (t) => OrderingTerm(
          expression: CustomExpression<String>('name COLLATE NOCASE'),
        ),
        (t) => OrderingTerm.asc(t.id),
      ]);
    } else {
      query.orderBy([
        (t) => OrderingTerm(
          expression: CustomExpression<String>('name COLLATE NOCASE'),
        ),
        (t) => OrderingTerm.asc(t.id),
      ]);
    }

    return query.watch();
  }

  /// Fetches all invitation members once ordered by id.
  Future<List<InvitationMember>> getAllMembers() {
    return (select(invitationMembers)..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  /// Inserts a new individual invitation member.
  Future<int> insertMember({
    required String name,
    String? address,
    String? mobileNumber,
    String? district,
    String? taluk,
    String invitationStatus = InvitationStatusValues.notGiven,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return into(invitationMembers).insert(
      InvitationMembersCompanion.insert(
        name: name.trim(),
        address: Value(_normalizeOptional(address)),
        mobileNumber: Value(_normalizeOptional(mobileNumber)),
        district: Value(_normalizeOptional(district)),
        taluk: Value(_normalizeOptional(taluk)),
        invitationStatus: Value(invitationStatus),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  /// Updates an existing invitation member by [id].
  Future<bool> updateMember({
    required int id,
    required String name,
    String? address,
    String? mobileNumber,
    String? district,
    String? taluk,
    required String invitationStatus,
  }) async {
    final updated = await (update(invitationMembers)
          ..where((t) => t.id.equals(id)))
        .write(
          InvitationMembersCompanion(
            name: Value(name.trim()),
            address: Value(_normalizeOptional(address)),
            mobileNumber: Value(_normalizeOptional(mobileNumber)),
            district: Value(_normalizeOptional(district)),
            taluk: Value(_normalizeOptional(taluk)),
            invitationStatus: Value(invitationStatus),
            updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
    return updated > 0;
  }

  /// Updates only the invitation status of member [id].
  Future<bool> setStatus({
    required int id,
    required String invitationStatus,
  }) async {
    final updated = await (update(invitationMembers)
          ..where((t) => t.id.equals(id)))
        .write(
          InvitationMembersCompanion(
            invitationStatus: Value(invitationStatus),
            updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
    return updated > 0;
  }

  /// Deletes an invitation member by [id].
  Future<int> deleteMember(int id) {
    return (delete(invitationMembers)..where((t) => t.id.equals(id))).go();
  }

  String? _normalizeOptional(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
