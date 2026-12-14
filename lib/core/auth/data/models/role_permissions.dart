import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';

/// Operations on household cases and their aid, used to gate UI actions.
enum CasePermission {
  /// Register a new household case.
  create,

  /// Change case data or add field visits.
  edit,

  /// Move a case through review (accept, reject, needs completion).
  review,

  /// Final approval of a case for aid.
  approve,

  /// Record delivered aid (append-only AidRecords).
  disburse,

  /// Archive a case.
  archive,

  /// Read case files of the user's own organization.
  view,

  /// Read organization reports and statistics.
  viewReports,

  /// Invite, change or revoke organization members.
  manageMembers,

  /// Confirm or reject donors' receipts (moves the funding counter).
  reviewDonations,
}

/// Single source of truth for "which role can do what" on the client.
///
/// Mirrors docs/03-access-control.md. Everything is scoped to the user's own
/// organization; Firestore rules and Cloud Functions enforce it server-side.
abstract final class RolePermissions {
  static const Map<OrgRole, Set<CasePermission>> _byRole = {
    OrgRole.orgAdmin: {...CasePermission.values},
    OrgRole.registrationClerk: {
      CasePermission.create,
      CasePermission.edit,
      CasePermission.view,
    },
    OrgRole.socialResearcher: {
      CasePermission.create,
      CasePermission.edit,
      CasePermission.view,
    },
    OrgRole.caseReviewer: {
      CasePermission.review,
      CasePermission.view,
      CasePermission.viewReports,
    },
    OrgRole.aidOfficer: {
      CasePermission.disburse,
      CasePermission.reviewDonations,
      CasePermission.view,
    },
    OrgRole.viewer: {CasePermission.view, CasePermission.viewReports},
  };

  /// Permissions granted by one organization role.
  static Set<CasePermission> forRole(OrgRole role) => _byRole[role] ?? const {};

  /// Union of everything [roles] allows. Super admins may do everything
  /// (each use is audited server-side); donors and role-less users nothing.
  static Set<CasePermission> forUser(UserRoles roles) {
    if (roles.isSuperAdmin) return {...CasePermission.values};
    if (!roles.isOrgMember) return const {};
    return {for (final role in roles.orgRoles) ...forRole(role)};
  }

  static bool can(UserRoles roles, CasePermission permission) =>
      forUser(roles).contains(permission);

  /// The permission one status step needs; mirrors `statusPermission` in
  /// firestore.rules.
  static CasePermission forStatusChange(CaseStatus from, CaseStatus to) =>
      switch (to) {
        CaseStatus.archived => CasePermission.archive,
        CaseStatus.completed => CasePermission.disburse,
        CaseStatus.approved => CasePermission.approve,
        CaseStatus.rejected when from == CaseStatus.accepted =>
          CasePermission.approve,
        CaseStatus.accepted ||
        CaseStatus.needsCompletion ||
        CaseStatus.rejected => CasePermission.review,
        _ => CasePermission.edit,
      };
}
