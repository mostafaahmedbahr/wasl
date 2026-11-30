import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/backend/backend_actions.dart';
import '../domain/entities/organization.dart';
import '../domain/repositories/organization_repository.dart';

/// Reads Firestore directly; writes go through [BackendActions] (Cloud Functions).
class FirebaseOrganizationRepository implements OrganizationRepository {
  const FirebaseOrganizationRepository(this._db, this._actions);

  final FirebaseFirestore _db;
  final BackendActions _actions;

  @override
  Stream<List<Organization>> watchOrganizations() {
    return _db
        .collection('organizations')
        .orderBy('nameAr')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_map).toList());
  }

  @override
  Future<void> approve({required String orgId, required String approvedBy}) =>
      _actions.approveOrganization(orgId: orgId, approvedBy: approvedBy);

  @override
  Future<void> suspend({required String orgId, required String reason}) =>
      _actions.suspendOrganization(orgId: orgId, reason: reason);

  Organization _map(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return Organization(
      id: doc.id,
      nameAr: data['nameAr'] as String? ?? '',
      nameEn: data['nameEn'] as String? ?? '',
      status: Organization.statusFromBackend(data['status'] as String?),
      governorate: data['governorate'] as String? ?? '',
      area: data['area'] as String? ?? '',
      approvedBy: data['approvalBy'] as String?,
      approvedAt: (data['approvedAt'] as Timestamp?)?.toDate(),
    );
  }
}
