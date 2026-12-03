import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/validators.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';

/// Repository managing individual wedding invitation members.
class InvitationRepository {
  const InvitationRepository(this._dao);

  final InvitationsDao _dao;

  Stream<InvitationCounts> watchCounts() => _dao.watchCounts();

  Stream<List<String>> watchDistinctTaluks() => _dao.watchDistinctTaluks();

  Stream<List<InvitationMember>> watchMembers({
    required String searchQuery,
    required InvitationFilter filter,
    String? talukFilter,
    InvitationSortOrder sortOrder = InvitationSortOrder.nameAsc,
  }) {
    return _dao.watchMembers(
      searchQuery: searchQuery,
      filter: filter,
      talukFilter: talukFilter,
      sortOrder: sortOrder,
    );
  }

  Future<int> addMember({
    required String name,
    String? address,
    String? mobileNumber,
    String? district,
    String? taluk,
    String invitationStatus = InvitationStatusValues.notGiven,
  }) async {
    _validateMemberInput(
      name: name,
      mobileNumber: mobileNumber,
      invitationStatus: invitationStatus,
    );
    try {
      return await _dao.insertMember(
        name: name.trim(),
        address: address,
        mobileNumber: mobileNumber,
        district: district,
        taluk: taluk,
        invitationStatus: invitationStatus,
      );
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not add invitation member.',
      );
    }
  }

  Future<void> updateMember({
    required int id,
    required String name,
    String? address,
    String? mobileNumber,
    String? district,
    String? taluk,
    required String invitationStatus,
  }) async {
    _validateMemberInput(
      name: name,
      mobileNumber: mobileNumber,
      invitationStatus: invitationStatus,
    );
    try {
      final updated = await _dao.updateMember(
        id: id,
        name: name.trim(),
        address: address,
        mobileNumber: mobileNumber,
        district: district,
        taluk: taluk,
        invitationStatus: invitationStatus,
      );
      if (!updated) {
        throw const DatabaseFailure('Invitation member was not found.');
      }
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not update invitation member.',
      );
    }
  }

  Future<void> toggleStatus(InvitationMember member) async {
    final nextStatus =
        member.invitationStatus == InvitationStatusValues.given
            ? InvitationStatusValues.notGiven
            : InvitationStatusValues.given;
    await setStatus(member.id, nextStatus);
  }

  Future<void> setStatus(int id, String status) async {
    if (status != InvitationStatusValues.given &&
        status != InvitationStatusValues.notGiven) {
      throw const ValidationFailure('Invalid invitation status.');
    }
    try {
      await _dao.setStatus(id: id, invitationStatus: status);
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not update invitation status.',
      );
    }
  }

  Future<void> deleteMember(int id) async {
    try {
      await _dao.deleteMember(id);
    } catch (error) {
      throw mapToAppFailure(
        error,
        fallbackMessage: 'Could not delete invitation member.',
      );
    }
  }

  void _validateMemberInput({
    required String name,
    String? mobileNumber,
    required String invitationStatus,
  }) {
    final nameError = Validators.requiredText(name, 'Name', maxLength: 120);
    if (nameError != null) {
      throw ValidationFailure(nameError);
    }
    final mobileError = Validators.optionalMobileNumber(mobileNumber);
    if (mobileError != null) {
      throw ValidationFailure(mobileError);
    }
    if (invitationStatus != InvitationStatusValues.given &&
        invitationStatus != InvitationStatusValues.notGiven) {
      throw const ValidationFailure('Invalid invitation status.');
    }
  }
}
