import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/utils/backend_enum.dart';
import 'package:wasl/core/utils/date_parsing.dart';

/// Whether donors can give to a published case right now.
enum PublicCaseStatus implements BackendEnum {
  published('published'),
  paused('paused'),

  /// The case was closed (completed, rejected or archived): final, and hidden
  /// from donors (HH-9).
  closed('closed');

  const PublicCaseStatus(this.backendValue);

  @override
  final String backendValue;
}

/// Where the donor sends the money, copied from the charity's profile plus
/// the charity's own instructions (InstaPay, wallet...).
@immutable
class PublicCasePayment {
  const PublicCasePayment({
    this.bankName = '',
    this.bankAccountNumber = '',
    this.note = '',
  });

  final String bankName;
  final String bankAccountNumber;
  final String note;

  bool get isEmpty =>
      bankName.isEmpty && bankAccountNumber.isEmpty && note.isEmpty;

  factory PublicCasePayment.fromMap(Map<String, dynamic> map) =>
      PublicCasePayment(
        bankName: (map['bankName'] as String? ?? '').trim(),
        bankAccountNumber: (map['bankAccountNumber'] as String? ?? '').trim(),
        note: (map['note'] as String? ?? '').trim(),
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
    'bankName': bankName.trim(),
    'bankAccountNumber': bankAccountNumber.trim(),
    'note': note.trim(),
  };
}

/// The donor-facing copy of a case (`publicCases/{caseId}`, docs v1.5).
///
/// [id] is the household id. It carries no names, phone numbers, national
/// ID digits or detailed address; the charity writes [title] and [story]
/// itself.
@immutable
class PublicCase {
  const PublicCase({
    required this.id,
    required this.ownerOrgId,
    required this.orgName,
    required this.title,
    required this.story,
    required this.category,
    required this.governorate,
    required this.area,
    required this.requiredAmount,
    required this.status,
    this.orgLogoUrl,
    this.payment = const PublicCasePayment(),
    this.closedReason,
    this.publishedAt,
  });

  static const int titleMin = 5;
  static const int titleMax = 80;
  static const int storyMin = 20;
  static const int storyMax = 1000;

  final String id;
  final String ownerOrgId;
  final String orgName;
  final String? orgLogoUrl;
  final String title;
  final String story;
  final NeedType category;
  final String governorate;
  final String area;
  final num requiredAmount;
  final PublicCasePayment payment;
  final PublicCaseStatus status;

  /// Why a closed case was closed: the case's final status (`completed`,
  /// `rejected` or `archived`). `null` while open, and on cases closed
  /// before this field existed.
  final CaseStatus? closedReason;
  final DateTime? publishedAt;

  bool get isPublished => status == PublicCaseStatus.published;
  bool get isClosed => status == PublicCaseStatus.closed;

  /// Closed because the family received the aid (HH-9).
  bool get isCompleted => isClosed && closedReason == CaseStatus.completed;

  factory PublicCase.fromMap(String id, Map<String, dynamic> map) {
    final amount = map['requiredAmount'];
    final payment = map['payment'];
    return PublicCase(
      id: id,
      ownerOrgId: map['ownerOrgId'] as String? ?? '',
      orgName: (map['orgName'] as String? ?? '').trim(),
      orgLogoUrl: map['orgLogoUrl'] as String?,
      title: (map['title'] as String? ?? '').trim(),
      story: (map['story'] as String? ?? '').trim(),
      category: NeedType.fromBackend(map['category']),
      governorate: map['governorate'] as String? ?? '',
      area: map['area'] as String? ?? '',
      requiredAmount: amount is num ? amount : parseDouble(amount) ?? 0,
      payment: payment is Map
          ? PublicCasePayment.fromMap(Map<String, dynamic>.from(payment))
          : const PublicCasePayment(),
      status: enumFromBackend(
        PublicCaseStatus.values,
        map['status'],
        fallback: PublicCaseStatus.paused,
      ),
      closedReason: map['closedReason'] == null
          ? null
          : CaseStatus.fromBackend(map['closedReason']),
      publishedAt: parseFlexibleDate(map['publishedAt']),
    );
  }
}

/// What a case has collected from confirmed donations (`caseFunding`).
@immutable
class CaseFunding {
  const CaseFunding({this.collectedAmount = 0, this.confirmedCount = 0});

  static const CaseFunding none = CaseFunding();

  final num collectedAmount;
  final int confirmedCount;

  factory CaseFunding.fromMap(Map<String, dynamic>? map) {
    final collected = map?['collectedAmount'];
    return CaseFunding(
      collectedAmount: collected is num ? collected : 0,
      confirmedCount: parseInt(map?['confirmedCount']) ?? 0,
    );
  }

  num remainingOf(num required) {
    final left = required - collectedAmount;
    return left > 0 ? left : 0;
  }

  /// 0..1 for the progress bar.
  double progressOf(num required) {
    if (required <= 0) return 0;
    return (collectedAmount / required).clamp(0, 1).toDouble();
  }

  bool isFunded(num required) => required > 0 && collectedAmount >= required;
}
