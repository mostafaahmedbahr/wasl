import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/publish_case/data/models/publish_case_models.dart';
import 'package:wasl/features/publish_case/data/repos/publish_case_repository.dart';
import 'package:wasl/features/publish_case/presentation/view_model/states/publish_case_state.dart';

/// Loads the publish form for one case, then publishes, edits, pauses or
/// resumes its public copy.
class PublishCaseCubit extends Cubit<PublishCaseState> {
  PublishCaseCubit(this._repository, this.householdCase)
    : super(const PublishCaseState());

  final PublishCaseRepository _repository;
  final HouseholdCase householdCase;

  Future<void> load() async {
    emit(const PublishCaseState());
    try {
      final context = await _repository.load(householdCase);
      if (!isClosed) {
        emit(PublishCaseState(step: PublishCaseStep.ready, context: context));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          PublishCaseState(
            step: PublishCaseStep.failure,
            errorCode: failure.code,
          ),
        );
      }
    }
  }

  Future<void> publish(PublishCaseDraft draft) async {
    final context = state.context;
    if (context == null || state.isSaving) return;
    final wasPublished = context.isPublishedBefore;
    await _save(
      () => _repository.publish(context, draft),
      wasPublished ? PublishCaseNotice.updated : PublishCaseNotice.published,
    );
  }

  Future<void> togglePaused() async {
    final existing = state.context?.existing;
    if (existing == null || existing.isClosed || state.isSaving) return;
    final next = existing.isPublished
        ? PublicCaseStatus.paused
        : PublicCaseStatus.published;
    await _save(
      () => _repository.setStatus(existing, next),
      next == PublicCaseStatus.paused
          ? PublishCaseNotice.paused
          : PublishCaseNotice.resumed,
    );
  }

  Future<void> _save(
    Future<PublicCase> Function() write,
    PublishCaseNotice success,
  ) async {
    final context = state.context!;
    emit(state.copyWith(step: PublishCaseStep.saving));
    try {
      final saved = await write();
      if (isClosed) return;
      emit(
        PublishCaseState(
          step: PublishCaseStep.ready,
          context: context.withExisting(saved),
          notice: success,
          noticeSerial: state.noticeSerial + 1,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        PublishCaseState(
          step: PublishCaseStep.ready,
          context: context,
          errorCode: failure.code,
          notice: PublishCaseNotice.failed,
          noticeSerial: state.noticeSerial + 1,
        ),
      );
    }
  }
}
