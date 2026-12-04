import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/donations/data/models/donation.dart';

/// The donor's own donations (DONOR-13).
@immutable
class MyDonationsState {
  const MyDonationsState({
    this.status = ListLoadStatus.loading,
    this.items = const <Donation>[],
    this.errorCode,
    this.cursor,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  final ListLoadStatus status;
  final List<Donation> items;
  final String? errorCode;
  final Object? cursor;
  final bool hasMore;
  final bool isLoadingMore;

  /// Sum of the loaded donations the charities confirmed.
  num get confirmedTotal => items
      .where((d) => d.status == DonationStatus.confirmed)
      .fold<num>(0, (sum, d) => sum + d.amount);

  MyDonationsState copyWith({
    ListLoadStatus? status,
    List<Donation>? items,
    String? errorCode,
    bool clearError = false,
    Object? cursor,
    bool? hasMore,
    bool? isLoadingMore,
  }) => MyDonationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    errorCode: clearError ? null : errorCode ?? this.errorCode,
    cursor: cursor ?? this.cursor,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );
}
