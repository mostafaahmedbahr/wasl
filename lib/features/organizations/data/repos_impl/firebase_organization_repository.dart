import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/backend/backend_actions.dart';
import '../models/organization.dart';
import '../repos/organization_repository.dart';

/// Client reads organizations; every mutation goes through a trusted callable.
class FirebaseOrganizationRepository implements OrganizationRepository {
  const FirebaseOrganizationRepository(this._firestore, this._backend);

  final FirebaseFirestore _firestore;
  final BackendActions _backend;

  @override
  Stream<List<Organization>> watchOrganizations() =>
      _firestore.collection('organizations').snapshots().map(
            (snapshot) => snapshot.docs
                .map((doc) => Organization(
                      id: doc.id,
                      nameAr: _text(doc.data()['nameAr']),
                      nameEn: _text(doc.data()['nameEn']),
                      status: OrganizationStatusX.fromBackend(
                        _text(doc.data()['status']),
                      ),
                      governorate: _text(doc.data()['governorate']),
                      area: _text(doc.data()['area']),
                      approvedBy: _optionalText(doc.data()['approvedBy']),
                      approvedAt: _time(doc.data()['approvedAt']),
                    ))
                .toList(),
          );

  @override
  Future<void> approve({
    required String orgId,
    required String approvedBy,
  }) =>
      _backend.approveOrganization(orgId: orgId, approvedBy: approvedBy);

  @override
  Future<void> suspend({required String orgId, required String reason}) =>
      _backend.suspendOrganization(orgId: orgId, reason: reason);

  static String _text(Object? value) => value is String ? value : '';

  static String? _optionalText(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static DateTime? _time(Object? value) =>
      value is Timestamp ? value.toDate() : null;
}
