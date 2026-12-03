import 'package:drift/drift.dart';

/// Drift table storing individual wedding invitation members.
@TableIndex(name: 'idx_invitations_status', columns: {#invitationStatus})
@TableIndex.sql(
  'CREATE INDEX idx_invitations_name '
  'ON invitation_members (name COLLATE NOCASE)',
)
@TableIndex.sql(
  'CREATE INDEX idx_invitations_taluk '
  'ON invitation_members (taluk COLLATE NOCASE)',
)
class InvitationMembers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get address => text().nullable()();
  TextColumn get mobileNumber => text().nullable()();
  TextColumn get district => text().nullable()();
  TextColumn get taluk => text().nullable()();
  // Drift's check() DSL references the column getter inside its builder expression.
  TextColumn get invitationStatus => text()
      .withDefault(const Constant('not_given'))
      // ignore: recursive_getters
      .check(invitationStatus.isIn(const ['given', 'not_given']))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
