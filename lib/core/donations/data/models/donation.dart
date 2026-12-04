import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/backend_enum.dart';
import 'package:wasl/core/utils/date_parsing.dart';

/// Lifecycle of a donation (docs/02-data-model.md, "حالة التبرع").
///
/// Only [pendingReview] can change; the other three are final (DONOR-8).
enum DonationStatus implements BackendEnum {
  pendingReview('pending_review'),
  confirmed('confirmed'),
  rejected('rejected'),
  cancelled('cancelled');

  const DonationStatus(this.backendValue);

  @override
  final String backendValue;

  static DonationStatus fromBackend(Object? raw) =>
      enumFromBackend(values, raw, fallback: DonationStatus.pendingReview);
}

/// A donor's receipt for a case (`donations/{id}`), as a charity reviews it.
///
/// The money moved outside the app; [proofUrl] is the receipt image the donor
/// uploaded. [orgId] is the charity that owns the case and the only one that
/// may confirm or reject it (DONOR-9).
@immutable
class Donation {
  const Donation({
    required this.id,
    required this.donorUid,
    required this.donorName,
    required this.caseId,
    required this.orgId,
    required this.amount,
    required this.status,
    this.caseCode = '',
    this.caseTitle = '',
    this.currency = 'EGP',
    this.proofUrl = '',
    this.proofSha256 = '',
    this.note,
    this.rejectReason,
    this.reviewedByUid,
    this.reviewedAt,
    this.createdAt,
  });

  final String id;
  final String donorUid;

  /// The donor's name, or empty when they chose to stay anonymous (REG-7).
  final String donorName;
  final String caseId;
  final String caseCode;

  /// The published case's title (what the donor saw; docs v1.5).
  final String caseTitle;
  final String orgId;

  /// Stored as written (int or double) so the funding rule's sum matches.
  final num amount;
  final String currency;
  final DonationStatus status;
  final String proofUrl;
  final String proofSha256;
  final String? note;
  final String? rejectReason;
  final String? reviewedByUid;
  final DateTime? reviewedAt;
  final DateTime? createdAt;

  bool get isPending => status == DonationStatus.pendingReview;
  bool get hasProof => proofUrl.startsWith('http');

  /// How the case is named on screen: its title, else its code.
  String get caseLabel => caseTitle.isNotEmpty ? caseTitle : caseCode;

  factory Donation.fromMap(String id, Map<String, dynamic> map) {
    final amount = map['amount'];
    return Donation(
      id: id,
      donorUid: map['donorUid'] as String? ?? '',
      donorName: (map['donorName'] as String? ?? '').trim(),
      caseId: map['caseId'] as String? ?? '',
      caseCode: map['caseCode'] as String? ?? '',
      caseTitle: (map['caseTitle'] as String? ?? '').trim(),
      orgId: map['orgId'] as String? ?? '',
      amount: amount is num ? amount : parseDouble(amount) ?? 0,
      currency: map['currency'] as String? ?? 'EGP',
      status: DonationStatus.fromBackend(map['status']),
      proofUrl: map['proofUrl'] as String? ?? '',
      proofSha256: map['proofSha256'] as String? ?? '',
      note: _text(map['note']),
      rejectReason: _text(map['rejectReason']),
      reviewedByUid: map['reviewedByUid'] as String?,
      reviewedAt: parseFlexibleDate(map['reviewedAt']),
      createdAt: parseFlexibleDate(map['createdAt']),
    );
  }

  /// A local copy after a decision, so the list updates without a reload.
  Donation reviewed({
    required DonationStatus status,
    required String reviewedByUid,
    String? rejectReason,
    DateTime? reviewedAt,
  }) {
    return Donation(
      id: id,
      donorUid: donorUid,
      donorName: donorName,
      caseId: caseId,
      caseCode: caseCode,
      caseTitle: caseTitle,
      orgId: orgId,
      amount: amount,
      currency: currency,
      status: status,
      proofUrl: proofUrl,
      proofSha256: proofSha256,
      note: note,
      rejectReason: rejectReason,
      reviewedByUid: reviewedByUid,
      reviewedAt: reviewedAt ?? DateTime.now(),
      createdAt: createdAt,
    );
  }
}

String? _text(Object? value) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty ? null : text;
}
