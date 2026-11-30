import '../../../../core/services/permissions.dart';
import '../models/org_membership.dart';

abstract interface class MembershipRepository {
  Stream<List<OrgMembership>> watchMemberships(String orgId);

  Future<void> assign({
    required String uid,
    required String orgId,
    required OrgRole role,
    required Set<AppScope> scopes,
  });

  Future<void> revoke(String membershipId);
}
