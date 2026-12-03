import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/date_parsing.dart';

/// A social researcher's home visit to a household.
@immutable
class FieldVisit {
  const FieldVisit({
    required this.caseId,
    required this.date,
    required this.researcherUid,
    required this.researcherName,
    required this.result,
    this.id,
    this.recommendations,
    this.notes,
    this.attachments = const <String>[],
  });

  final String? id;
  final String caseId;
  final DateTime date;
  final String researcherUid;
  final String researcherName;

  /// Free-text outcome of the visit (the vocabulary is not fixed yet).
  final String result;
  final String? recommendations;
  final String? notes;

  /// Uploaded attachment URLs (photos, signed research forms).
  final List<String> attachments;

  factory FieldVisit.fromMap(Map<String, dynamic> map, {String? id}) {
    final attachments = map['attachments'];
    return FieldVisit(
      id: id,
      caseId: map['caseId'] as String? ?? '',
      date:
          parseFlexibleDate(map['date']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      researcherUid: map['researcherUid'] as String? ?? '',
      researcherName: map['researcherName'] as String? ?? '',
      result: map['result'] as String? ?? '',
      recommendations: map['recommendations'] as String?,
      notes: map['notes'] as String?,
      attachments: attachments is List
          ? List<String>.unmodifiable(attachments.whereType<String>())
          : const <String>[],
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'caseId': caseId,
    'date': date,
    'researcherUid': researcherUid,
    'researcherName': researcherName,
    'result': result.trim(),
    'recommendations': recommendations?.trim(),
    'notes': notes?.trim(),
    'attachments': attachments,
  };
}
