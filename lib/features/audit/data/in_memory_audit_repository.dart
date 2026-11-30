import 'dart:async';

import '../domain/entities/audit_event.dart';
import '../domain/repositories/audit_repository.dart';

class InMemoryAuditRepository implements AuditRepository {
  final List<AuditEvent> _events = [];
  final _controller = StreamController<List<AuditEvent>>.broadcast();

  @override
  Future<void> record(AuditEvent event) async {
    _events.insert(0, event);
    _controller.add(List.unmodifiable(_events));
  }

  @override
  Stream<List<AuditEvent>> watchRecent({int limit = 20}) =>
      _controller.stream.map((events) => List.unmodifiable(events.take(limit)));

  List<AuditEvent> get snapshot => List.unmodifiable(_events);

  void dispose() => _controller.close();
}
