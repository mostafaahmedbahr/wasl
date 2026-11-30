import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entities/audit_event.dart';
import '../domain/repositories/audit_repository.dart';

/// Writes only to `auditLogs`. Firestore rules must deny update/delete.
class FirebaseAuditRepository implements AuditRepository {
  const FirebaseAuditRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Future<void> record(AuditEvent event) async {
    // Each trusted callable writes its own audit entry on the server. Client
    // writes to auditLogs are denied by firestore.rules, so this is a no-op.
    return;
  }

  @override
  Stream<List<AuditEvent>> watchRecent({int limit = 20}) {
    return _db
        .collection('auditLogs')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_map).toList());
  }

  AuditEvent _map(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return AuditEvent(
      id: doc.id,
      event: data['event'] as String? ?? 'UNKNOWN',
      actorUid: data['actorUid'] as String? ?? '',
      actorOrgId: data['actorOrgId'] as String?,
      targetType: data['targetType'] as String?,
      targetId: data['targetId'] as String?,
      reason: data['reason'] as String?,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
