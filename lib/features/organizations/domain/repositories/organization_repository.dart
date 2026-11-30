import '../entities/organization.dart';

abstract interface class OrganizationRepository {
  Stream<List<Organization>> watchOrganizations();

  Future<void> approve({
    required String orgId,
    required String approvedBy,
  });

  Future<void> suspend({
    required String orgId,
    required String reason,
  });
}
