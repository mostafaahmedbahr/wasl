import '../../features/access/domain/entities/permissions.dart';

/// Trusted write boundary. The Flutter client never writes Firestore directly;
/// every mutation goes through a Cloud Function that re-checks authority.
abstract interface class BackendActions {
  Future<void> approveOrganization({
    required String orgId,
    required String approvedBy,
  });

  Future<void> suspendOrganization({
    required String orgId,
    required String reason,
  });

  Future<void> assignStaff({
    required String uid,
    required String orgId,
    required OrgRole role,
    required Set<AppScope> scopes,
  });

  Future<void> revokeMembership({required String membershipId});
}
