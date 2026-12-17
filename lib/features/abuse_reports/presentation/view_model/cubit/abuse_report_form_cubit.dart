import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';
import 'package:wasl/features/abuse_reports/data/repos/abuse_reports_repository.dart';
import 'package:wasl/features/abuse_reports/presentation/view_model/states/abuse_report_form_state.dart';

/// The donor's report about a published case or its charity (REP-1/2).
class AbuseReportFormCubit extends Cubit<AbuseReportFormState> {
  AbuseReportFormCubit(
    this._repository, {
    required this.caseId,
    required this.orgId,
    required this.reporterName,
  }) : super(const AbuseReportFormState());

  final AbuseReportsRepository _repository;
  final String caseId;
  final String orgId;
  final String reporterName;

  /// Reads the reports the donor already sent from this case.
  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final existing = await _repository.myReports(
        caseId: caseId,
        orgId: orgId,
      );
      if (!isClosed) emit(state.copyWith(isLoading: false, existing: existing));
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorCode: failure.code));
      }
    }
  }

  void selectTarget(AbuseReportTarget target) =>
      emit(state.copyWith(target: target, clearError: true));

  void selectReason(AbuseReportReason reason) =>
      emit(state.copyWith(reason: reason, clearError: true));

  /// Sends the report. Validation is the view's form; the repository checks
  /// again.
  Future<void> submit(String details) async {
    final reason = state.reason;
    if (reason == null || state.isSubmitting) return;
    if (state.existingForTarget != null) {
      emit(state.copyWith(errorCode: 'already_reported'));
      return;
    }
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      final report = await _repository.submit(
        caseId: caseId,
        reporterName: reporterName,
        draft: AbuseReportDraft(
          target: state.target,
          reason: reason,
          details: details,
        ),
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          isSubmitting: false,
          submitted: report,
          existing: {...state.existing, report.target: report},
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(isSubmitting: false, errorCode: failure.code));
      // Someone (another phone) already sent it: show its status instead.
      if (failure.code == 'already_reported') await load();
    }
  }
}
