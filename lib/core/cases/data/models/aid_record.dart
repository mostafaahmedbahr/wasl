import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/utils/date_parsing.dart';

/// Aid actually delivered to a household.
///
/// **Append-only** (docs/02-data-model.md): records are never updated or
/// deleted. A correction is a new record whose [supersedes] points at the
/// record it replaces, so there is deliberately no `copyWith`.
@immutable
class AidRecord {
  const AidRecord({
    required this.caseId,
    required this.type,
    required this.date,
    required this.deliveredByUid,
    required this.deliveryMethod,
    this.id,
    this.orgId,
    this.quantity,
    this.value,
    this.deliveredByName = '',
    this.proofUrl,
    this.proofPublicId,
    this.notes,
    this.supersedes,
    this.createdAt,
  });

  /// Firestore document id; `null` before the record is written.
  final String? id;
  final String caseId;
  final String? orgId;
  final NeedType type;
  final double? quantity;

  /// Monetary value in EGP.
  final double? value;
  final DateTime date;
  final String deliveredByUid;
  final String deliveredByName;
  final DeliveryMethod deliveryMethod;
  final String? proofUrl;
  final String? proofPublicId;
  final String? notes;

  /// Id of the record this one corrects.
  final String? supersedes;

  /// Server time of the write; `null` before it is read back.
  final DateTime? createdAt;

  bool get isCorrection => supersedes != null;

  factory AidRecord.fromMap(Map<String, dynamic> map, {String? id}) {
    return AidRecord(
      id: id,
      caseId: map['caseId'] as String? ?? '',
      orgId: map['orgId'] as String?,
      type: NeedType.fromBackend(map['type']),
      quantity: parseDouble(map['quantity']),
      value: parseDouble(map['value']),
      date:
          parseFlexibleDate(map['date']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      deliveredByUid: map['deliveredByUid'] as String? ?? '',
      deliveredByName: map['deliveredByName'] as String? ?? '',
      deliveryMethod: DeliveryMethod.fromBackend(map['deliveryMethod']),
      proofUrl: map['proofUrl'] as String?,
      proofPublicId: map['proofPublicId'] as String?,
      notes: map['notes'] as String?,
      supersedes: map['supersedes'] as String?,
      createdAt: parseFlexibleDate(map['createdAt']),
    );
  }

  /// Every field the rules allow except `createdAt`, which the repository
  /// sets to the server time.
  Map<String, dynamic> toMap() => <String, dynamic>{
    'caseId': caseId,
    'orgId': orgId,
    'type': type.backendValue,
    'quantity': quantity,
    'value': value,
    'date': date,
    'deliveredByUid': deliveredByUid,
    'deliveredByName': deliveredByName,
    'deliveryMethod': deliveryMethod.backendValue,
    'proofUrl': proofUrl,
    'proofPublicId': proofPublicId,
    'notes': notes,
    'supersedes': supersedes,
  };
}
