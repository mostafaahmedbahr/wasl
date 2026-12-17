import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_overview_state.dart';

/// Loads the platform figures on open and on refresh (ADM-3); not live,
/// to keep reads down.
class AdminOverviewCubit extends Cubit<AdminOverviewState> {
  AdminOverviewCubit(this._repository) : super(const AdminOverviewState());

  final AdminRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    try {
      final stats = await _repository.platformStats();
      if (!isClosed) {
        emit(state.copyWith(status: ListLoadStatus.loaded, stats: stats));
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
