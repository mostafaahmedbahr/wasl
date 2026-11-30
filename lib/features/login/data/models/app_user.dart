import '../../../../core/services/permissions.dart';

/// Authentication snapshot. Claims are read from the ID token in the trusted
/// client SDK; this model is never written to Firestore by the app.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.globalRole,
    this.displayName,
    this.orgId,
    this.orgRole,
    this.scopes = const {},
    this.organizationApproved = false,
    this.membershipActive = true,
  });

  final String uid;
  final String email;
  final String? displayName;
  final GlobalRole globalRole;
  final String? orgId;
  final OrgRole? orgRole;
  final Set<AppScope> scopes;
  final bool organizationApproved;
  final bool membershipActive;

  bool get hasOrgMembership => orgId != null && orgRole != null;

  bool get canUseOrgTools =>
      hasOrgMembership && organizationApproved && membershipActive;

  String get roleBackendValue =>
      orgRole?.backendValue ?? globalRole.backendValue;

  factory AppUser.fromClaims({
    required String uid,
    required String email,
    required Map<String, dynamic> claims,
    String? displayName,
  }) {
    final orgId = _asString(claims['orgId']);
    return AppUser(
      uid: uid,
      email: email,
      displayName: displayName,
      globalRole: GlobalRoleX.fromBackend(_asString(claims['globalRole'])),
      orgId: orgId,
      orgRole: _readOrgRole(claims, orgId),
      scopes: _readScopes(claims['scopes']),
      organizationApproved: _readBool(
        claims['organizationApproved'],
        fallback: false,
      ),
      membershipActive: _readBool(claims['membershipActive'], fallback: true),
    );
  }

  /// Serializable snapshot for restoring a signed-in demo session. No secret
  /// (password or token) is stored here.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'globalRole': globalRole.backendValue,
    'orgId': orgId,
    'orgRole': orgRole?.backendValue,
    'scopes': scopes.map((scope) => scope.backendValue).toList(),
    'organizationApproved': organizationApproved,
    'membershipActive': membershipActive,
  };

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final rawOrgRole = _asString(json['orgRole']);
    final rawScopes = json['scopes'];
    return AppUser(
      uid: _asString(json['uid']) ?? '',
      email: _asString(json['email']) ?? '',
      displayName: _asString(json['displayName']),
      globalRole: GlobalRoleX.fromBackend(_asString(json['globalRole'])),
      orgId: _asString(json['orgId']),
      orgRole: rawOrgRole == null ? null : OrgRoleX.fromBackend(rawOrgRole),
      scopes: rawScopes is List
          ? rawScopes
                .map((value) => AppScopeX.fromBackend(_asString(value)))
                .whereType<AppScope>()
                .toSet()
          : const <AppScope>{},
      organizationApproved: _readBool(
        json['organizationApproved'],
        fallback: false,
      ),
      membershipActive: _readBool(json['membershipActive'], fallback: true),
    );
  }

  static String? _asString(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static OrgRole? _readOrgRole(Map<String, dynamic> claims, String? orgId) {
    final raw = claims['orgRoles'];
    if (raw is Map && orgId != null) {
      return OrgRoleX.fromBackend(_asString(raw[orgId]));
    }
    if (raw is List && raw.isNotEmpty) {
      return OrgRoleX.fromBackend(_asString(raw.first));
    }
    return OrgRoleX.fromBackend(_asString(raw));
  }

  static Set<AppScope> _readScopes(Object? raw) {
    if (raw is List) {
      return raw
          .map((value) => AppScopeX.fromBackend(_asString(value)))
          .whereType<AppScope>()
          .toSet();
    }
    final single = AppScopeX.fromBackend(_asString(raw));
    return single == null ? const {} : {single};
  }

  static bool _readBool(Object? raw, {required bool fallback}) => switch (raw) {
    true => true,
    false => false,
    'true' => true,
    'false' => false,
    _ => fallback,
  };
}
