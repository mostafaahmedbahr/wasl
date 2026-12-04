import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/reports/data/models/case_report.dart';
import 'package:wasl/features/reports/data/models/report_period.dart';

@immutable
class ReportsState {
  const ReportsState({
    this.status = ListLoadStatus.loading,
    this.cases = const <HouseholdCase>[],
    this.truncated = false,
    this.period = ReportPeriod.quarter,
    this.report,
    this.errorCode,
  });

  final ListLoadStatus status;
  final List<HouseholdCase> cases;
  final bool truncated;
  final ReportPeriod period;

  /// Built from [cases] for [period]; `null` until the first load.
  final CaseReport? report;

  /// Why the load failed (see `casesError`).
  final String? errorCode;

  ReportsState copyWith({
    ListLoadStatus? status,
    List<HouseholdCase>? cases,
    bool? truncated,
    ReportPeriod? period,
    CaseReport? report,
    String? errorCode,
  }) {
    return ReportsState(
      status: status ?? this.status,
      cases: cases ?? this.cases,
      truncated: truncated ?? this.truncated,
      period: period ?? this.period,
      report: report ?? this.report,
      errorCode: errorCode,
    );
  }
}
