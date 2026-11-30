import 'dart:async';

import '../models/organization.dart';
import '../repos/organization_repository.dart';

/// Deterministic demo organizations aligned with README.md demo accounts.
class InMemoryOrganizationRepository implements OrganizationRepository {
  final List<Organization> _organizations = [
    const Organization(
      id: 'demo-org-1',
      nameAr: 'جمعية النور الخيرية',
      nameEn: 'Al Noor Charity',
      status: OrganizationStatus.approved,
      governorate: 'القاهرة',
      area: 'المقطم',
      approvedBy: 'demo-admin',
    ),
    const Organization(
      id: 'demo-org-2',
      nameAr: 'جمعية الأمل للتنمية',
      nameEn: 'Al Amal Development',
      status: OrganizationStatus.pending,
      governorate: 'الجيزة',
      area: 'الهرم',
    ),
  ];

  late final StreamController<List<Organization>> _controller =
      StreamController<List<Organization>>.broadcast(
    onListen: () => _controller.add(_snapshot()),
  );

  @override
  Stream<List<Organization>> watchOrganizations() => _controller.stream;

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

  List<Organization> _snapshot() => List.unmodifiable(_organizations);

  void _update(String orgId, Organization Function(Organization) update) {
    final index = _organizations.indexWhere((org) => org.id == orgId);
    if (index < 0) return;
    _organizations[index] = update(_organizations[index]);
    if (_controller.hasListener) _controller.add(_snapshot());
  }

  Future<void> dispose() => _controller.close();
}
