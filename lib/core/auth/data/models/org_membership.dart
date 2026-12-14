import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/models/app_role.dart';

/// Whether a staff member may still work for the charity.
enum MembershipStatus {
  active('active'),
  revoked('revoked');

  const MembershipStatus(this.backendValue);

  final String backendValue;

  static MembershipStatus fromBackend(Object? value) =>
      value == 'active' ? MembershipStatus.active : MembershipStatus.revoked;
}

/// `orgMemberships/{staffUid}` (docs v1.9): the one charity a staff account
/// works for and its role there. Written by the charity (or its
/// ORG_ADMIN); the rules read it in place of custom claims.
@immutable
class OrgMembership {
  const OrgMembership({
    required this.uid,
    required this.orgId,
    required this.orgName,
    required this.role,
    required this.status,
    required this.displayName,
    required this.email,
    this.assignedAt,
  });

  static const String collection = 'orgMemberships';

  final String uid;
  final String orgId;
  final String orgName;
  final OrgRole role;
  final MembershipStatus status;
  final String displayName;
  final String email;
  final DateTime? assignedAt;

  bool get isActive => status == MembershipStatus.active;

  /// Null when [data] is not a usable membership (no org or unknown role).
  static OrgMembership? fromMap(String uid, Map<String, dynamic>? data) {
    if (data == null) return null;
    final orgId = data['orgId'];
    final role = OrgRole.fromBackend(data['role']);
    if (orgId is! String || orgId.isEmpty || role == null) return null;
    final assignedAt = data['assignedAt'];
    return OrgMembership(
      uid: uid,
      orgId: orgId,
      orgName: _text(data['orgName']),
      role: role,
      status: MembershipStatus.fromBackend(data['status']),
      displayName: _text(data['displayName']),
      email: _text(data['email']),
      assignedAt: assignedAt is Timestamp ? assignedAt.toDate() : null,
    );
  }

  OrgMembership copyWith({OrgRole? role, MembershipStatus? status}) =>
      OrgMembership(
        uid: uid,
        orgId: orgId,
        orgName: orgName,
        role: role ?? this.role,
        status: status ?? this.status,
        displayName: displayName,
        email: email,
        assignedAt: assignedAt,
      );

  static String _text(Object? value) => value is String ? value.trim() : '';
}
