import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/services/org_cases_store.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/reports/data/models/case_report.dart';
import 'package:wasl/features/reports/data/models/report_period.dart';
import 'package:wasl/features/reports/data/models/report_workbook.dart';
import 'package:wasl/features/reports/data/repos/report_export_repository.dart';
import 'package:wasl/features/reports/presentation/view_model/states/reports_state.dart';

/// Builds the report from the shared [OrgCasesStore] (the same cases the
/// dashboard uses, read once) and rebuilds it when the period or a case
/// changes.
class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit(
    this._store, {
    this._exporter,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const ReportsState()) {
    _snapshots = _store.snapshots.listen(_apply);
  }

  final OrgCasesStore _store;
  final ReportExportRepository? _exporter;
  final DateTime Function() _clock;
  late final StreamSubscription<OrgCasesSnapshot> _snapshots;

  Future<void> load() async {
    final current = _store.current;
    if (current != null) return _apply(current);
    emit(state.copyWith(status: ListLoadStatus.loading));
    await _run(_store.ensureLoaded);
  }

  /// Pull-to-refresh: keeps the current report on screen while reloading.
  Future<void> refresh() => _run(_store.refresh);

  Future<void> _run(Future<OrgCasesSnapshot> Function() action) async {
    try {
      _apply(await action());
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ListLoadStatus.failure, errorCode: failure.code),
      );
    }
  }

  void _apply(OrgCasesSnapshot snapshot) {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: ListLoadStatus.loaded,
        cases: snapshot.cases,
        truncated: snapshot.truncated,
        report: _build(snapshot.cases, state.period),
      ),
    );
  }

  void selectPeriod(ReportPeriod period) {
    if (period == state.period) return;
    emit(state.copyWith(period: period, report: _build(state.cases, period)));
  }

  /// Builds the Excel file for the current period and opens the share
  /// sheet. [strings] picks the file's language.
  Future<void> export(AppStrings strings) async {
    final exporter = _exporter;
    final report = state.report;
    if (exporter == null || report == null || state.isExporting) return;
    emit(state.copyWith(isExporting: true));
    var notice = ReportsExportNotice.shared;
    try {
      await exporter.exportAndShare(
        ReportWorkbook.build(
          report: report,
          cases: state.cases,
          strings: strings,
          now: _clock(),
        ),
      );
    } on Failure {
      notice = ReportsExportNotice.failed;
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        isExporting: false,
        exportNotice: notice,
        exportSerial: state.exportSerial + 1,
      ),
    );
  }

  CaseReport _build(List<HouseholdCase> cases, ReportPeriod period) =>
      CaseReport.build(cases, period: period, now: _clock());

  @override
  Future<void> close() async {
    await _snapshots.cancel();
    return super.close();
  }
}
