import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/notifications/data/services/case_completion_push.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';
import 'package:wasl/features/case_details/presentation/view_model/states/case_details_state.dart';

/// Shows [initial] at once (when the list passed it) and reads the case
/// again so the screen reflects the stored document. For the owning charity
/// ([withSummary]) it also reads the public copy's funding, and moves the
/// status (HH-8).
class CaseDetailsCubit extends Cubit<CaseDetailsState> {
  CaseDetailsCubit(
    this._repository,
    this.caseId, {
    HouseholdCase? initial,
    this.withSummary = false,
    this._completionPush,
  }) : super(CaseDetailsState(householdCase: initial));

  final CaseDetailsRepository _repository;

  /// Pushes "aid delivered" to the case's donors after it is completed.
  final CaseCompletionPush? _completionPush;
  final String caseId;
  final bool withSummary;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    if (withSummary) _loadSummary();
    try {
      final item = await _repository.caseById(caseId);
      if (!isClosed) {
        emit(state.copyWith(householdCase: item, isLoading: false));
      }
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, errorCode: failure.code));
    }
  }

  Future<void> _loadSummary() async {
    final summary = await _repository.donationsSummary(caseId);
    if (!isClosed) emit(state.copyWith(summary: summary));
  }

  Future<void> changeStatus(CaseStatus next, {String? reason}) async {
    final item = state.householdCase;
    if (item == null || state.isSaving) return;
    emit(state.copyWith(isSaving: true));
    try {
      final saved = await _repository.changeStatus(item, next, reason: reason);
      if (next == CaseStatus.completed) {
        // In the background: the status change is done either way.
        unawaited(
          _completionPush?.notifyDonors(
            saved,
            caseTitle: state.summary.publicCase?.title ?? '',
          ),
        );
      }
      if (isClosed) return;
      emit(
        state
            .copyWith(householdCase: saved)
            .withNotice(CaseDetailsNotice.statusChanged, changedTo: next),
      );
      if (withSummary && next.isClosed) _loadSummary();
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.withNotice(CaseDetailsNotice.actionFailed, code: failure.code),
      );
    }
  }
}
