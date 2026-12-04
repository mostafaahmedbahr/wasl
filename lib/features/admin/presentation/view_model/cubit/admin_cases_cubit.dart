import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_list_state.dart';

/// Loads the latest cases of every charity with each charity's name.
class AdminCasesCubit extends Cubit<AdminListState<AdminCaseRow>> {
  AdminCasesCubit(this._repository) : super(const AdminListState());

  final AdminRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    try {
      final (cases, charities) = await (
        _repository.allCases(),
        _repository.charities(),
      ).wait;
      if (isClosed) return;
      // A charity account is its own organization: ownerOrgId == its uid.
      final names = <String, String>{
        for (final charity in charities)
          charity.uid: charity.organizationNameAr ?? charity.displayName,
      };
      emit(
        state.copyWith(
          status: ListLoadStatus.loaded,
          items: [
            for (final item in cases)
              AdminCaseRow(
                householdCase: item,
                charityName: names[item.ownerOrgId],
              ),
          ],
        ),
      );
    } on ParallelWaitError<dynamic, dynamic> catch (error) {
      // Report the first failure of the two parallel reads.
      final (casesError, charitiesError) =
          error.errors as (AsyncError?, AsyncError?);
      final failure = (casesError ?? charitiesError)?.error;
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ListLoadStatus.failure,
            errorCode: failure is Failure ? failure.code : 'admin_load_failed',
          ),
        );
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ListLoadStatus.failure,
            errorCode: failure.code,
          ),
        );
      }
    }
  }
}
