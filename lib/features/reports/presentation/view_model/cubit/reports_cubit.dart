import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/reports/data/models/case_report.dart';
import 'package:wasl/features/reports/data/models/report_period.dart';
import 'package:wasl/features/reports/data/repos/reports_repository.dart';
import 'package:wasl/features/reports/presentation/view_model/states/reports_state.dart';

/// Loads the organization's cases once and rebuilds the report when the
/// period changes. Reloads quietly when [changes] reports a new case.
class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit(
    this._repository, {
    Stream<String>? changes,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const ReportsState()) {
    _changes = changes?.listen((_) => load(silent: true));
  }

  final ReportsRepository _repository;
  final DateTime Function() _clock;
  StreamSubscription<String>? _changes;

  Future<void> load({bool silent = false}) async {
    if (!silent || state.status != ListLoadStatus.loaded) {
      emit(state.copyWith(status: ListLoadStatus.loading));
    }
    try {
      final source = await _repository.organizationCases();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ListLoadStatus.loaded,
          cases: source.cases,
          truncated: source.truncated,
          report: _build(source.cases, state.period),
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ListLoadStatus.failure, errorCode: failure.code),
      );
    }
  }

  void selectPeriod(ReportPeriod period) {
    if (period == state.period) return;
    emit(state.copyWith(period: period, report: _build(state.cases, period)));
  }

  CaseReport _build(List<HouseholdCase> cases, ReportPeriod period) =>
      CaseReport.build(cases, period: period, now: _clock());

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
