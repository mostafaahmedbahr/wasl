import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/cases/data/models/case_documents.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';
import 'package:wasl/features/add_new_case/presentation/models/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/states/add_case_state.dart';

/// Owns the six-stage add-case flow, duplicate lookup and submission.
class AddCaseCubit extends Cubit<AddCaseState> {
  AddCaseCubit(this._repository, {ImageUploader? imageUploader})
    : _imageUploader = imageUploader ?? const CloudinaryService(),
      super(const AddCaseState());

  final AddNewCaseRepository _repository;
  final ImageUploader _imageUploader;

  int _lookupToken = 0;

  void next() {
    if (state.isSaving || state.isSuccess) return;
    if (state.isReviewStep) return;
    emit(
      state.copyWith(
        step: CaseFormStep.values[state.step.index + 1],
        clearError: true,
      ),
    );
  }

  void back() {
    if (state.isSaving || state.isSuccess || state.isFirstStep) return;
    emit(
      state.copyWith(
        step: CaseFormStep.values[state.step.index - 1],
        clearError: true,
      ),
    );
  }

  void goToStep(CaseFormStep step) {
    if (state.isSaving || state.isSuccess) return;
    emit(state.copyWith(step: step, clearError: true));
  }

  void resetDuplicateCheck() {
    _lookupToken++;
    emit(
      state.copyWith(
        duplicateStatus: DuplicateStatus.idle,
        duplicates: const <CaseDuplicate>[],
        clearDuplicateError: true,
        clearCheckedNationalId: true,
      ),
    );
  }

  Future<void> checkDuplicates(String nationalId) async {
    final digits = nationalId.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 14) {
      resetDuplicateCheck();
      return;
    }
    if (state.checkedNationalId == digits &&
        state.duplicateStatus != DuplicateStatus.failure) {
      return;
    }

    final token = ++_lookupToken;
    emit(
      state.copyWith(
        duplicateStatus: DuplicateStatus.checking,
        duplicates: const <CaseDuplicate>[],
        clearDuplicateError: true,
        checkedNationalId: digits,
      ),
    );

    try {
      final duplicates = await _repository.findDuplicates(digits);
      if (isClosed || token != _lookupToken) return;
      emit(
        state.copyWith(
          duplicateStatus: duplicates.isEmpty
              ? DuplicateStatus.clear
              : DuplicateStatus.found,
          duplicates: duplicates,
          clearDuplicateError: true,
        ),
      );
    } on CaseFailure catch (failure) {
      if (!isClosed && token == _lookupToken) {
        emit(
          state.copyWith(
            duplicateStatus: DuplicateStatus.failure,
            duplicateErrorCode: failure.code,
            clearCheckedNationalId: true,
          ),
        );
      }
    } catch (_) {
      if (!isClosed && token == _lookupToken) {
        emit(
          state.copyWith(
            duplicateStatus: DuplicateStatus.failure,
            duplicateErrorCode: 'case_lookup_failed',
            clearCheckedNationalId: true,
          ),
        );
      }
    }
  }

  Future<void> submit(AddCaseFormData form) async {
    if (state.isSaving || state.isSuccess) return;
    emit(
      state.copyWith(
        step: CaseFormStep.review,
        saveStatus: CaseSaveStatus.saving,
        clearError: true,
      ),
    );

    try {
      final documents = CaseDocumentUrls(
        idCardFrontUrl: await _upload(form.idCardFront),
        idCardBackUrl: await _upload(form.idCardBack),
        personalPhotoUrl: await _upload(form.personalPhoto),
        medicalDocumentUrl: await _upload(form.medicalDocument),
        socialResearchUrl: await _upload(form.socialResearch),
      );

      final created = await _repository.createCase(
        form.toDraft(documents: documents),
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          saveStatus: CaseSaveStatus.success,
          createdCase: created,
          clearError: true,
        ),
      );
    } on CaseFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            saveStatus: CaseSaveStatus.failure,
            errorCode: failure.code,
          ),
        );
      }
    } on ImageUploadFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            saveStatus: CaseSaveStatus.failure,
            errorCode: failure.code,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            saveStatus: CaseSaveStatus.failure,
            errorCode: 'case_write_failed',
          ),
        );
      }
    }
  }

  Future<String?> _upload(XFile? file) async {
    if (file == null) return null;
    final upload = await _imageUploader.uploadImage(file);
    return upload.url;
  }

  void reset() {
    resetDuplicateCheck();
    emit(const AddCaseState());
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
