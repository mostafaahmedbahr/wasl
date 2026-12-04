import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/reports/data/models/case_report.dart';
import 'package:wasl/features/reports/data/models/report_period.dart';

/// Result of the last Excel export, shown once as a toast.
enum ReportsExportNotice { shared, failed }

@immutable
class ReportsState {
  const ReportsState({
    this.isExporting = false,
    this.exportNotice,
    this.exportSerial = 0,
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

  final bool isExporting;
  final ReportsExportNotice? exportNotice;

  /// Grows with every export result so the same toast can show twice.
  final int exportSerial;

  ReportsState copyWith({
    bool? isExporting,
    ReportsExportNotice? exportNotice,
    int? exportSerial,
    ListLoadStatus? status,
    List<HouseholdCase>? cases,
    bool? truncated,
    ReportPeriod? period,
    CaseReport? report,
    String? errorCode,
  }) {
    return ReportsState(
      isExporting: isExporting ?? this.isExporting,
      exportNotice: exportNotice ?? this.exportNotice,
      exportSerial: exportSerial ?? this.exportSerial,
      status: status ?? this.status,
      cases: cases ?? this.cases,
      truncated: truncated ?? this.truncated,
      period: period ?? this.period,
      report: report ?? this.report,
      errorCode: errorCode,
    );
  }
}
