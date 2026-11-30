class AuditEvent {
  const AuditEvent({
    required this.id,
    required this.event,
    required this.actorUid,
    required this.timestamp,
    this.actorOrgId,
    this.targetType,
    this.targetId,
    this.reason,
  });

  final String id;
  final String event;
  final String actorUid;
  final String? actorOrgId;
  final String? targetType;
  final String? targetId;
  final String? reason;
  final DateTime timestamp;
}
