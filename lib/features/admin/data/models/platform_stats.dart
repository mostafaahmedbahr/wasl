import 'package:flutter/foundation.dart';

/// Platform-wide figures for the app admin's overview (ADM-1/2). Every
/// count comes from an aggregation query, so no document is downloaded.
@immutable
class PlatformStats {
  const PlatformStats({
    required this.charities,
    required this.charitiesApproved,
    required this.charitiesRejected,
    required this.charitiesSuspended,
    required this.donors,
    required this.staff,
    required this.cases,
    required this.casesCompleted,
    required this.casesPublished,
    required this.donationsConfirmed,
    required this.donationsConfirmedAmount,
    required this.donationsPending,
    required this.donationsRejected,
    required this.inKindOpen,
    required this.inKindReceived,
    required this.openReports,
    this.reviewTime,
  });

  final int charities;
  final int charitiesApproved;
  final int charitiesRejected;
  final int charitiesSuspended;
  final int donors;
  final int staff;
  final int cases;
  final int casesCompleted;
  final int casesPublished;
  final int donationsConfirmed;

  /// Sum of confirmed donations, EGP.
  final double donationsConfirmedAmount;
  final int donationsPending;
  final int donationsRejected;

  /// Open in-kind offers that have not expired yet.
  final int inKindOpen;
  final int inKindReceived;
  final int openReports;

  /// `null` while no donation has been reviewed (ADM-2).
  final ReviewTime? reviewTime;

  /// Charities nobody approved or rejected yet. Older accounts without a
  /// review status count as pending, so it is derived (ADM-1).
  int get charitiesPending {
    final pending = charities - charitiesApproved - charitiesRejected;
    return pending < 0 ? 0 : pending;
  }
}

/// Average time from a donation receipt to the charity's decision (ADM-2).
@immutable
class ReviewTime {
  const ReviewTime({required this.average, required this.sampleSize});

  /// How many recent reviews the average is taken over.
  static const int sampleLimit = 200;

  final Duration average;
  final int sampleSize;

  /// Averages `reviewed − created` over [pairs]; pairs reviewed before
  /// they were created (clock skew) count as zero. `null` when empty.
  static ReviewTime? fromPairs(Iterable<(DateTime, DateTime)> pairs) {
    var total = Duration.zero;
    var count = 0;
    for (final (created, reviewed) in pairs) {
      final wait = reviewed.difference(created);
      total += wait.isNegative ? Duration.zero : wait;
      count++;
    }
    if (count == 0) return null;
    return ReviewTime(
      average: Duration(microseconds: total.inMicroseconds ~/ count),
      sampleSize: count,
    );
  }
}
