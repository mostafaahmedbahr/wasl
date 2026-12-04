import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/donations/data/models/donation.dart';

/// Result of one confirm/reject, shown once as a toast.
@immutable
class DonationReviewOutcome {
  const DonationReviewOutcome({
    required this.serial,
    required this.donation,
    this.decision,
    this.errorCode,
  });

  /// Grows with every outcome so two equal results still show twice.
  final int serial;
  final Donation donation;

  /// The status written, or `null` when the review failed.
  final DonationStatus? decision;
  final String? errorCode;

  bool get isSuccess => errorCode == null;
}

/// The charity's donation inbox: one status tab at a time, the pending
/// count for the tab badge, and the donations being decided right now.
@immutable
class DonationReviewState {
  const DonationReviewState({
    this.tab = DonationStatus.pendingReview,
    this.status = ListLoadStatus.loading,
    this.items = const <Donation>[],
    this.errorCode,
    this.cursor,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.pendingCount,
    this.busyIds = const <String>{},
    this.outcome,
  });

  /// Tabs in the order they are shown.
  static const List<DonationStatus> tabs = [
    DonationStatus.pendingReview,
    DonationStatus.confirmed,
    DonationStatus.rejected,
  ];

  final DonationStatus tab;
  final ListLoadStatus status;
  final List<Donation> items;
  final String? errorCode;
  final Object? cursor;
  final bool hasMore;
  final bool isLoadingMore;

  /// `null` until counted (or when counting failed).
  final int? pendingCount;

  /// Donations with a confirm/reject in flight; their buttons are disabled.
  final Set<String> busyIds;
  final DonationReviewOutcome? outcome;

  /// Sum of the loaded donations in the current tab.
  num get loadedTotal => items.fold<num>(0, (sum, item) => sum + item.amount);

  bool isBusy(String id) => busyIds.contains(id);

  DonationReviewState copyWith({
    DonationStatus? tab,
    ListLoadStatus? status,
    List<Donation>? items,
    String? errorCode,
    bool clearError = false,
    Object? cursor,
    bool clearCursor = false,
    bool? hasMore,
    bool? isLoadingMore,
    int? pendingCount,
    Set<String>? busyIds,
    DonationReviewOutcome? outcome,
  }) {
    return DonationReviewState(
      tab: tab ?? this.tab,
      status: status ?? this.status,
      items: items ?? this.items,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
      cursor: clearCursor ? null : cursor ?? this.cursor,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      pendingCount: pendingCount ?? this.pendingCount,
      busyIds: busyIds ?? this.busyIds,
      outcome: outcome ?? this.outcome,
    );
  }
}
