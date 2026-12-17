import 'package:flutter/foundation.dart';

import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';

/// The donor's report sheet: which target and reason are picked, the
/// reports they already sent from this case, and the send progress.
@immutable
class AbuseReportFormState {
  const AbuseReportFormState({
    this.target = AbuseReportTarget.publicCase,
    this.reason,
    this.existing = const {},
    this.isLoading = true,
    this.isSubmitting = false,
    this.submitted,
    this.errorCode,
  });

  final AbuseReportTarget target;
  final AbuseReportReason? reason;

  /// Reports the donor already sent, by target (REP-2).
  final Map<AbuseReportTarget, AbuseReport> existing;
  final bool isLoading;
  final bool isSubmitting;

  /// Set once the report was sent; the sheet closes on it.
  final AbuseReport? submitted;

  /// Why loading or sending failed (see `reportError`).
  final String? errorCode;

  /// The report already sent about the selected [target], if any.
  AbuseReport? get existingForTarget => existing[target];

  bool get detailsRequired => reason == AbuseReportReason.other;

  AbuseReportFormState copyWith({
    AbuseReportTarget? target,
    AbuseReportReason? reason,
    Map<AbuseReportTarget, AbuseReport>? existing,
    bool? isLoading,
    bool? isSubmitting,
    AbuseReport? submitted,
    String? errorCode,
    bool clearError = false,
  }) {
    return AbuseReportFormState(
      target: target ?? this.target,
      reason: reason ?? this.reason,
      existing: existing ?? this.existing,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitted: submitted ?? this.submitted,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
    );
  }
}
