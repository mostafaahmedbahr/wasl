import '../entities/audit_event.dart';

abstract interface class AuditRepository {
  /// Audit entries are append-only: no update or delete operation is exposed.
  Future<void> record(AuditEvent event);

  Stream<List<AuditEvent>> watchRecent({int limit = 20});
}
