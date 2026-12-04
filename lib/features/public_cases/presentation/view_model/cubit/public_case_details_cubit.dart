import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/public_cases/data/models/public_case_item.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';
import 'package:wasl/features/public_cases/presentation/view_model/states/public_case_details_state.dart';

/// Reads one published case again (its status and funding may have moved
/// since the list loaded).
class PublicCaseDetailsCubit extends Cubit<PublicCaseDetailsState> {
  PublicCaseDetailsCubit(
    this._repository,
    this.caseId, {
    PublicCaseItem? initial,
  }) : super(PublicCaseDetailsState(item: initial));

  final PublicCasesRepository _repository;
  final String caseId;

  Future<void> load() async {
    emit(PublicCaseDetailsState(item: state.item));
    try {
      final item = await _repository.caseById(caseId);
      if (!isClosed) {
        emit(PublicCaseDetailsState(item: item, isLoading: false));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          PublicCaseDetailsState(
            item: state.item,
            isLoading: false,
            errorCode: failure.code,
          ),
        );
      }
    }
  }
}
