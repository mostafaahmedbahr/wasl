import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/aid_records/data/models/aid_record_draft.dart';
import 'package:wasl/features/aid_records/data/repos/aid_records_repository.dart';
import 'package:wasl/features/aid_records/presentation/view_model/states/aid_records_state.dart';

/// Reads a case's aid records (AID-7).
class AidRecordsCubit extends Cubit<AidRecordsState> {
  AidRecordsCubit(this._repository, this.householdCase)
    : super(AidRecordsState(isLoading: true));

  final AidRecordsRepository _repository;
  final HouseholdCase householdCase;

  Future<void> load() async {
    emit(AidRecordsState(history: state.history, isLoading: true));
    try {
      final records = await _repository.recordsFor(householdCase);
      if (!isClosed) emit(AidRecordsState(history: AidHistory(records)));
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(AidRecordsState(history: state.history, errorCode: failure.code));
      }
    }
  }
}
