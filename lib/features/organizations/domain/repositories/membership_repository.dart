import '../../../access/domain/entities/permissions.dart';
import '../entities/org_membership.dart';

abstract interface class MembershipRepository {
  Stream<List<OrgMembership>> watchMemberships(String orgId);

  Future<List<OrgMembership>> membershipsFor(String uid);

  Future<void> assign({
    required String uid,
    required String orgId,
    required OrgRole role,
    required Set<AppScope> scopes,
  });

  Future<void> revoke(String membershipId);
}
