import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/backend_enum.dart';

/// What happened. The text is built by the presentation layer from these
/// fields, so stored notifications follow the app language.
enum AppNotificationKind implements BackendEnum {
  /// Charity: a donor uploaded a receipt that waits for review.
  newDonation('new_donation'),

  /// Donor: the charity confirmed the donation.
  donationConfirmed('donation_confirmed'),

  /// Donor: the charity rejected the donation (with a reason).
  donationRejected('donation_rejected'),

  /// Donor: a case they gave to was closed as completed (aid delivered).
  /// Only donors with a confirmed donation to that case get it.
  caseCompleted('case_completed'),

  /// Charity: the app admin approved the charity.
  charityApproved('charity_approved'),

  /// Charity: the app admin rejected the charity.
  charityRejected('charity_rejected'),

  /// Owning charity: another charity asked to correct one of its families
  /// (docs v1.9). Only for those who decide (the charity, ORG_ADMIN).
  editRequestReceived('edit_request_received'),

  /// Requesting charity: the owner (or the app admin) answered its edit
  /// request. [AppNotification.reason] carries the owner's note.
  editRequestApproved('edit_request_approved'),
  editRequestRejected('edit_request_rejected'),
  editRequestClarification('edit_request_clarification');

  /// Opens the edit requests inbox rather than the donations list.
  bool get isEditRequest => switch (this) {
    editRequestReceived ||
    editRequestApproved ||
    editRequestRejected ||
    editRequestClarification => true,
    _ => false,
  };

  const AppNotificationKind(this.backendValue);

  @override
  final String backendValue;

  static AppNotificationKind? fromBackend(Object? raw) =>
      enumFromBackendOrNull(values, raw);
}

/// One entry of the in-app notification center, kept on the device.
@immutable
class AppNotification {
  const AppNotification({
    required this.key,
    required this.kind,
    required this.createdAt,
    this.amount,
    this.caseCode,
    this.caseTitle,
    this.reason,
    this.read = false,
  });

  /// Stable id of the event (for example `donation:<id>:confirmed`), so the
  /// same event is never announced twice.
  final String key;
  final AppNotificationKind kind;
  final DateTime createdAt;
  final num? amount;
  final String? caseCode;
  final String? caseTitle;
  final String? reason;
  final bool read;

  /// Stable small integer for the system notification id.
  int get systemId => key.hashCode & 0x7fffffff;

  AppNotification markRead() => AppNotification(
    key: key,
    kind: kind,
    createdAt: createdAt,
    amount: amount,
    caseCode: caseCode,
    caseTitle: caseTitle,
    reason: reason,
    read: true,
  );

  Map<String, Object?> toJson() => {
    'key': key,
    'kind': kind.backendValue,
    'createdAt': createdAt.toIso8601String(),
    'amount': amount,
    'caseCode': caseCode,
    'caseTitle': caseTitle,
    'reason': reason,
    'read': read,
  };

  static AppNotification? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final kind = AppNotificationKind.fromBackend(raw['kind']);
    final key = raw['key'];
    final createdAt = DateTime.tryParse('${raw['createdAt']}');
    if (kind == null || key is! String || createdAt == null) return null;
    final amount = raw['amount'];
    return AppNotification(
      key: key,
      kind: kind,
      createdAt: createdAt,
      amount: amount is num ? amount : null,
      caseCode: raw['caseCode'] as String?,
      caseTitle: raw['caseTitle'] as String?,
      reason: raw['reason'] as String?,
      read: raw['read'] == true,
    );
  }
}
