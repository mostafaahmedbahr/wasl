import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/backend_enum.dart';

/// Platform-wide role from the `globalRole` custom claim.
enum GlobalRole implements BackendEnum {
  superAdmin('SUPER_ADMIN', 'مدير المنصة', 'Platform admin'),
  donor('DONOR', 'متبرع', 'Donor'),
  none('NONE', 'بدون دور', 'No role');

  const GlobalRole(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;

  static GlobalRole fromBackend(Object? value) =>
      enumFromBackend(values, value, fallback: GlobalRole.none);
}

/// Role inside one organization, from the `orgRoles` custom claim.
enum OrgRole implements BackendEnum {
  orgAdmin('ORG_ADMIN', 'مدير النظام', 'Organization admin'),
  registrationClerk('REGISTRATION_CLERK', 'موظف تسجيل', 'Registration clerk'),
  socialResearcher('SOCIAL_RESEARCHER', 'باحث اجتماعي', 'Social researcher'),
  caseReviewer('CASE_REVIEWER', 'مراجع حالات', 'Case reviewer'),
  aidOfficer('AID_OFFICER', 'مسؤول المساعدات', 'Aid officer'),
  viewer('VIEWER', 'عرض وتقارير', 'Viewer and reports');

  const OrgRole(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;

  /// Claims issued before the Phase 2 role split.
  static const Map<String, OrgRole> legacyAliases = {
    'ORG_STAFF': OrgRole.registrationClerk,
    'FIELD_RESEARCHER': OrgRole.socialResearcher,
  };

  static OrgRole? fromBackend(Object? value) {
    if (value is! String) return null;
    return enumFromBackendOrNull(values, value) ?? legacyAliases[value];
  }
}

/// What a signed-in user may do, decoded from Firebase custom claims.
///
/// Claims are written only by the Admin SDK; the client reads them to shape
/// the UI. Firestore rules stay the real enforcement point.
@immutable
class UserRoles {
  const UserRoles({
    this.globalRole = GlobalRole.none,
    this.orgId,
    this.orgRoles = const <OrgRole>{},
  });

  /// Parses `globalRole`, `orgId` and `orgRoles` (a list of role strings or a
  /// single string). Unknown role strings are ignored.
  factory UserRoles.fromClaims(Map<String, dynamic>? claims) {
    if (claims == null) return const UserRoles();
    final rawRoles = claims['orgRoles'];
    final roleValues = switch (rawRoles) {
      final List<dynamic> list => list,
      final String single => <dynamic>[single],
      _ => const <dynamic>[],
    };
    final orgId = claims['orgId'];

    return UserRoles(
      globalRole: GlobalRole.fromBackend(claims['globalRole']),
      orgId: orgId is String && orgId.isNotEmpty ? orgId : null,
      orgRoles: Set.unmodifiable(
        roleValues.map(OrgRole.fromBackend).whereType<OrgRole>(),
      ),
    );
  }

  final GlobalRole globalRole;
  final String? orgId;
  final Set<OrgRole> orgRoles;

  bool get isSuperAdmin => globalRole == GlobalRole.superAdmin;
  bool get isDonor => globalRole == GlobalRole.donor;

  /// Member of an organization with at least one operational role.
  bool get isOrgMember => orgId != null && orgRoles.isNotEmpty;

  bool hasRole(OrgRole role) => orgRoles.contains(role);
}
