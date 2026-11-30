import 'dart:async';

import '../domain/entities/organization.dart';
import '../domain/repositories/organization_repository.dart';

class InMemoryOrganizationRepository implements OrganizationRepository {
  final List<Organization> _organizations = [
    const Organization(
      id: 'o-1',
      nameAr: 'جمعية النور الخيرية',
      nameEn: 'Al Noor Charity',
      status: OrganizationStatus.approved,
      governorate: 'القاهرة',
      area: 'المقطم',
      approvedBy: 'u-admin',
    ),
    const Organization(
      id: 'o-2',
      nameAr: 'جمعية الأمل للتنمية',
      nameEn: 'Al Amal Development',
      status: OrganizationStatus.pending,
      governorate: 'الجيزة',
      area: 'الهرم',
    ),
  ];

  late final StreamController<List<Organization>> _controller =
      StreamController<List<Organization>>.broadcast(
    onListen: () => _controller.add(List.unmodifiable(_organizations)),
  );

  @override
  Stream<List<Organization>> watchOrganizations() =>
      _controller.stream.map((items) => List.unmodifiable(items));

  @override
  Future<void> approve({
    required String orgId,
    required String approvedBy,
  }) async {
    _update(
      orgId,
      (org) => org.copyWith(
        status: OrganizationStatus.approved,
        approvedBy: approvedBy,
        approvedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> suspend({required String orgId, required String reason}) async {
    _update(orgId, (org) => org.copyWith(status: OrganizationStatus.suspended));
  }

  void seedStream() => _controller.add(List.unmodifiable(_organizations));

  void _update(String orgId, Organization Function(Organization) update) {
    final index = _organizations.indexWhere((org) => org.id == orgId);
    if (index < 0) return;
    _organizations[index] = update(_organizations[index]);
    _controller.add(List.unmodifiable(_organizations));
  }

  void dispose() => _controller.close();
}
