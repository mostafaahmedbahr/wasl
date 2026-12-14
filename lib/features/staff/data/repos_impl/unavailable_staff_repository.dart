import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/staff/data/models/new_staff_member.dart';
import 'package:wasl/features/staff/data/repos/staff_password_repository.dart';
import 'package:wasl/features/staff/data/repos/staff_repository.dart';

/// Used when Firebase is not configured on this device.
class UnavailableStaffRepository
    implements StaffRepository, StaffPasswordRepository {
  const UnavailableStaffRepository();

  static const _failure = StaffFailure('firebase_unavailable');

  @override
  Future<List<OrgMembership>> members() async => throw _failure;

  @override
  Future<OrgMembership> add(NewStaffMember member) async => throw _failure;

  @override
  Future<OrgMembership> changeRole(OrgMembership member, OrgRole role) async =>
      throw _failure;

  @override
  Future<OrgMembership> setActive(
    OrgMembership member, {
    required bool active,
  }) async => throw _failure;

  @override
  Future<void> setOwnPassword(String password) async => throw _failure;
}
