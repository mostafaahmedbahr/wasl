import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';
import 'package:wasl/features/case_details/presentation/view_model/states/case_details_state.dart';

/// Shows [initial] at once (when the list passed it) and reads the case
/// again so the screen reflects the stored document.
class CaseDetailsCubit extends Cubit<CaseDetailsState> {
  CaseDetailsCubit(this._repository, this.caseId, {HouseholdCase? initial})
    : super(CaseDetailsState(householdCase: initial));

  final CaseDetailsRepository _repository;
  final String caseId;

  Future<void> load() async {
    emit(CaseDetailsState(householdCase: state.householdCase, isLoading: true));
    try {
      final item = await _repository.caseById(caseId);
      if (!isClosed) emit(CaseDetailsState(householdCase: item));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        CaseDetailsState(
          householdCase: state.householdCase,
          errorCode: failure.code,
        ),
      );
    }
  }
}
