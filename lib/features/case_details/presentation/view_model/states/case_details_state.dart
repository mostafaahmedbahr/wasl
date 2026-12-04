import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/features/case_details/data/models/case_donations_summary.dart';

/// A one-off result of an action, shown as a toast.
enum CaseDetailsNotice { statusChanged, actionFailed }

/// The case on screen. [householdCase] may be the copy handed over by the
/// list while the fresh read is still [isLoading].
@immutable
class CaseDetailsState {
  const CaseDetailsState({
    this.householdCase,
    this.isLoading = false,
    this.errorCode,
    this.summary = CaseDonationsSummary.none,
    this.isSaving = false,
    this.notice,
    this.noticeSerial = 0,
    this.noticeCode,
    this.changedTo,
  });

  final HouseholdCase? householdCase;
  final bool isLoading;

  /// Why the last read failed (see `casesError`).
  final String? errorCode;

  /// The public copy and its funding (charity view only).
  final CaseDonationsSummary summary;

  /// A status change is being written.
  final bool isSaving;

  final CaseDetailsNotice? notice;

  /// Grows with every notice so the same notice twice still shows.
  final int noticeSerial;

  /// Why the last action failed (see `caseManageError`).
  final String? noticeCode;

  /// The status the case just moved to.
  final CaseStatus? changedTo;

  bool get hasCase => householdCase != null;

  CaseDetailsState copyWith({
    HouseholdCase? householdCase,
    bool? isLoading,
    String? errorCode,
    bool clearError = false,
    CaseDonationsSummary? summary,
    bool? isSaving,
  }) => CaseDetailsState(
    householdCase: householdCase ?? this.householdCase,
    isLoading: isLoading ?? this.isLoading,
    errorCode: clearError ? null : errorCode ?? this.errorCode,
    summary: summary ?? this.summary,
    isSaving: isSaving ?? this.isSaving,
    notice: notice,
    noticeSerial: noticeSerial,
    noticeCode: noticeCode,
    changedTo: changedTo,
  );

  CaseDetailsState withNotice(
    CaseDetailsNotice value, {
    String? code,
    CaseStatus? changedTo,
  }) => CaseDetailsState(
    householdCase: householdCase,
    isLoading: isLoading,
    errorCode: errorCode,
    summary: summary,
    isSaving: false,
    notice: value,
    noticeSerial: noticeSerial + 1,
    noticeCode: code,
    changedTo: changedTo,
  );
}
