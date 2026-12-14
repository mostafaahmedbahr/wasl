import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/edit_requests/presentation/view_model/states/edit_requests_state.dart';

/// Loads the edit-request lists for [mode] and records decisions.
class EditRequestsCubit extends Cubit<EditRequestsState> {
  EditRequestsCubit(this._repository, {required this.mode})
    : super(const EditRequestsState());

  final EditRequestsRepository _repository;
  final EditRequestsMode mode;

  Future<void> load() async {
    emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    await refresh();
  }

  Future<void> refresh() async {
    try {
      if (mode == EditRequestsMode.admin) {
        final overdue = await _repository.overdue();
        if (isClosed) return;
        emit(
          state.copyWith(
            status: ListLoadStatus.loaded,
            overdue: overdue,
            clearError: true,
          ),
        );
        return;
      }
      final results = await Future.wait([
        _repository.incoming(),
        _repository.sent(),
      ]);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ListLoadStatus.loaded,
          incoming: results[0],
          sent: results[1],
          clearError: true,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ListLoadStatus.failure, errorCode: failure.code),
      );
    }
  }

  /// Returns `null` on success, otherwise the failure code.
  Future<String?> decide(
    EditRequest request,
    EditRequestStatus status, {
    String note = '',
  }) async {
    if (state.busyIds.contains(request.id)) return null;
    emit(state.copyWith(busyIds: {...state.busyIds, request.id}));
    try {
      final updated = await _repository.decide(
        request,
        status,
        note: note,
        asAdmin: mode == EditRequestsMode.admin,
      );
      if (isClosed) return null;
      List<EditRequest> swap(List<EditRequest> list) => [
        for (final item in list) item.id == updated.id ? updated : item,
      ];
      emit(
        state.copyWith(
          incoming: swap(state.incoming),
          overdue: [
            for (final item in state.overdue)
              if (item.id != updated.id) item,
          ],
          busyIds: {...state.busyIds}..remove(request.id),
        ),
      );
      return null;
    } on Failure catch (failure) {
      if (isClosed) return failure.code;
      emit(state.copyWith(busyIds: {...state.busyIds}..remove(request.id)));
      if (failure.code == 'already_decided') await refresh();
      return failure.code;
    }
  }

  /// A new version was sent: show it in the sent list.
  Future<void> resubmitted() => refresh();
}
