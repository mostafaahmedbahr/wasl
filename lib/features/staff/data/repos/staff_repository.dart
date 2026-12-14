import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/features/staff/data/models/new_staff_member.dart';

/// The signed-in charity's staff (docs v1.9). Only the charity account and
/// its ORG_ADMIN staff may use it; the rules refuse everyone else.
abstract interface class StaffRepository {
  /// Everyone the charity added, active first, then by name.
  Future<List<OrgMembership>> members();

  /// Opens the staff account and adds it to the charity.
  Future<OrgMembership> add(NewStaffMember member);

  Future<OrgMembership> changeRole(OrgMembership member, OrgRole role);

  /// Turns the account's access off ([active] false) or back on.
  Future<OrgMembership> setActive(OrgMembership member, {required bool active});
}
