import 'package:flutter/foundation.dart';

import 'package:wasl/features/add_new_case/data/models/case_draft.dart';

enum CaseFormStep {
  basics,
  address,
  family,
  assessment,
  needs,
  documents,
  review,
}

enum CaseSaveStatus { idle, saving, success, failure }

enum DuplicateStatus { idle, checking, clear, found, failure }

/// State for the add-case flow (see [CaseFormStep]).
@immutable
class AddCaseState {
  const AddCaseState({
    this.step = CaseFormStep.basics,
    this.saveStatus = CaseSaveStatus.idle,
    this.createdCase,
    this.errorCode,
    this.duplicateStatus = DuplicateStatus.idle,
    this.duplicates = const <CaseDuplicate>[],
    this.duplicateErrorCode,
    this.checkedNationalId,
  });

  static final int totalSteps = CaseFormStep.values.length;

  final CaseFormStep step;
  final CaseSaveStatus saveStatus;
  final CreatedCase? createdCase;
  final String? errorCode;

  final DuplicateStatus duplicateStatus;
  final List<CaseDuplicate> duplicates;
  final String? duplicateErrorCode;
  final String? checkedNationalId;

  bool get isSaving => saveStatus == CaseSaveStatus.saving;
  bool get isSuccess =>
      saveStatus == CaseSaveStatus.success && createdCase != null;
  bool get isFirstStep => step == CaseFormStep.basics;
  bool get isReviewStep => step == CaseFormStep.review;
  int get stepNumber => step.index + 1;

  bool get isCheckingDuplicates => duplicateStatus == DuplicateStatus.checking;
  bool get hasDuplicates => duplicateStatus == DuplicateStatus.found;
  bool get hasClearDuplicates => duplicateStatus == DuplicateStatus.clear;

  AddCaseState copyWith({
    CaseFormStep? step,
    CaseSaveStatus? saveStatus,
    CreatedCase? createdCase,
    String? errorCode,
    bool clearError = false,
    DuplicateStatus? duplicateStatus,
    List<CaseDuplicate>? duplicates,
    String? duplicateErrorCode,
    bool clearDuplicateError = false,
    String? checkedNationalId,
    bool clearCheckedNationalId = false,
  }) {
    return AddCaseState(
      step: step ?? this.step,
      saveStatus: saveStatus ?? this.saveStatus,
      createdCase: createdCase ?? this.createdCase,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
      duplicateStatus: duplicateStatus ?? this.duplicateStatus,
      duplicates: duplicates ?? this.duplicates,
      duplicateErrorCode: clearDuplicateError
          ? null
          : duplicateErrorCode ?? this.duplicateErrorCode,
      checkedNationalId: clearCheckedNationalId
          ? null
          : checkedNationalId ?? this.checkedNationalId,
    );
  }
}
