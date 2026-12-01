import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/org_case.dart';
import '../repos/org_cases_repository.dart';

class FirebaseOrgCasesRepository implements OrgCasesRepository {
  const FirebaseOrgCasesRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Future<List<OrgCase>> fetchCases({String? orgId}) async {
    Query<Map<String, dynamic>> query = _db.collection('publicCases');
    if (orgId != null && orgId.isNotEmpty) {
      query = query.where('orgId', isEqualTo: orgId);
    }
    final snapshot = await query.get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      DateTime? createdAt;
      final rawCreated = data['createdAt'];
      if (rawCreated is Timestamp) createdAt = rawCreated.toDate();
      return OrgCase(
        id: doc.id,
        title: (data['title'] as String?) ?? '',
        category: (data['category'] as String?) ?? '',
        governorate: (data['governorate'] as String?) ?? '',
        area: (data['area'] as String?) ?? '',
        status: (data['status'] as String?) ?? 'published',
        needLevel: data['needLevel'] as String?,
        estimatedCost: (data['requiredAmount'] as num?)?.toDouble(),
        coverUrl: data['coverUrl'] as String?,
        createdAt: createdAt,
      );
    }).toList();
  }
}