// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitations_dao.dart';

// ignore_for_file: type=lint
mixin _$InvitationsDaoMixin on DatabaseAccessor<AppDatabase> {
  $InvitationMembersTable get invitationMembers =>
      attachedDatabase.invitationMembers;
  InvitationsDaoManager get managers => InvitationsDaoManager(this);
}

class InvitationsDaoManager {
  final _$InvitationsDaoMixin _db;
  InvitationsDaoManager(this._db);
  $$InvitationMembersTableTableManager get invitationMembers =>
      $$InvitationMembersTableTableManager(
        _db.attachedDatabase,
        _db.invitationMembers,
      );
}
