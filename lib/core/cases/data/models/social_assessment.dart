import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/utils/backend_enum.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/utils/date_parsing.dart';

/// Economic and social picture of the household, as written by the
/// registration clerk / social researcher. Stored under `assessment`.
@immutable
class SocialAssessment {
  const SocialAssessment({
    required this.classification,
    required this.socialStatusDetails,
    required this.incomeSource,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.hasDebts,
    required this.hasBreadwinner,
    required this.hasHealthIssues,
    this.debtsAmount,
    this.healthDetails,
    this.notes,
    this.visitDate,
    this.visitResult,
  });

  final CaseClassification classification;
  final String socialStatusDetails;
  final String incomeSource;
  final double monthlyIncome;
  final double monthlyExpenses;
  final bool hasDebts;
  final double? debtsAmount;
  final bool hasBreadwinner;
  final bool hasHealthIssues;
  final String? healthDetails;
  final String? notes;
  final DateTime? visitDate;
  final String? visitResult;

  /// Negative when expenses exceed income.
  double get monthlyBalance => monthlyIncome - monthlyExpenses;

  factory SocialAssessment.fromMap(Map<String, dynamic> map) {
    final visit = map['visit'];
    final visitMap = visit is Map ? Map<String, dynamic>.from(visit) : null;
    return SocialAssessment(
      classification: enumFromBackend(
        CaseClassification.values,
        map['classification'],
        fallback: CaseClassification.poor,
      ),
      socialStatusDetails: map['socialStatusDetails'] as String? ?? '',
      incomeSource: map['incomeSource'] as String? ?? '',
      monthlyIncome: parseDouble(map['monthlyIncome']) ?? 0,
      monthlyExpenses: parseDouble(map['monthlyExpenses']) ?? 0,
      hasDebts: map['hasDebts'] == true,
      debtsAmount: parseDouble(map['debtsAmount']),
      hasBreadwinner: map['hasBreadwinner'] != false,
      hasHealthIssues: map['hasHealthIssues'] == true,
      healthDetails: _nonEmpty(map['healthDetails']),
      notes: _nonEmpty(map['notes']),
      visitDate: parseFlexibleDate(_nonEmpty(visitMap?['date'])),
      visitResult: _nonEmpty(visitMap?['result']),
    );
  }

  /// Same shape `CaseDraft.toDocument` has always written.
  Map<String, dynamic> toMap() => <String, dynamic>{
    'classification': classification.backendValue,
    'socialStatusDetails': socialStatusDetails.trim(),
    'incomeSource': incomeSource.trim(),
    'monthlyIncome': monthlyIncome,
    'monthlyExpenses': monthlyExpenses,
    'hasDebts': hasDebts,
    'debtsAmount': debtsAmount,
    'hasBreadwinner': hasBreadwinner,
    'hasHealthIssues': hasHealthIssues,
    'healthDetails': healthDetails?.trim() ?? '',
    'notes': notes?.trim() ?? '',
    'visit': <String, dynamic>{
      'date': formatDateOnly(visitDate),
      'result': visitResult?.trim() ?? '',
    },
  };

  static String? _nonEmpty(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;
}
