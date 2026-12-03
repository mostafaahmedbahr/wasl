import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/utils/date_parsing.dart';

/// One audited step in a case's status history (append-only).
@immutable
class CaseStatusChange {
  const CaseStatusChange({
    required this.from,
    required this.to,
    required this.byUid,
    required this.byName,
    required this.at,
    this.reason,
  });

  /// `null` for the creation entry.
  final CaseStatus? from;
  final CaseStatus to;
  final String byUid;
  final String byName;
  final DateTime at;
  final String? reason;

  /// True when this change follows the [CaseStatus] state machine.
  bool get isValidTransition => from == null || from!.canTransitionTo(to);

  factory CaseStatusChange.fromMap(Map<String, dynamic> map) {
    final from = map['from'];
    return CaseStatusChange(
      from: from == null ? null : CaseStatus.fromBackend(from),
      to: CaseStatus.fromBackend(map['to']),
      byUid: map['byUid'] as String? ?? '',
      byName: map['byName'] as String? ?? '',
      at:
          parseFlexibleDate(map['at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      reason: map['reason'] as String?,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'from': from?.backendValue,
    'to': to.backendValue,
    'byUid': byUid,
    'byName': byName,
    'at': at,
    'reason': reason,
  };
}
