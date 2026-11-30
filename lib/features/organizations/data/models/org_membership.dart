import '../../../../core/services/permissions.dart';

class OrgMembership {
  const OrgMembership({
    required this.id,
    required this.uid,
    required this.orgId,
    required this.role,
    required this.scopes,
    this.active = true,
    this.assignedBy,
  });

  final String id;
  final String uid;
  final String orgId;
  final OrgRole role;
  final Set<AppScope> scopes;
  final bool active;
  final String? assignedBy;

  OrgMembership copyWith({bool? active, Set<AppScope>? scopes}) => OrgMembership(
        id: id,
        uid: uid,
        orgId: orgId,
        role: role,
        scopes: scopes ?? this.scopes,
        active: active ?? this.active,
        assignedBy: assignedBy,
      );
}
