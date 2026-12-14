import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/activity_log/data/models/activity_entry.dart';
import 'package:wasl/features/activity_log/data/repos/activity_log_repository.dart';
import 'package:wasl/features/activity_log/presentation/view_model/states/activity_log_state.dart';

/// Loads the activity log and filters it by group.
class ActivityLogCubit extends Cubit<ActivityLogState> {
  ActivityLogCubit(this._repository, {required this.unknownActor})
    : super(const ActivityLogState());

  final ActivityLogRepository _repository;
  final String unknownActor;

  Future<void> load() async {
    emit(state.copyWith(status: ListLoadStatus.loading));
    try {
      final entries = await _repository.recent(unknownActor: unknownActor);
      if (!isClosed) {
        emit(state.copyWith(status: ListLoadStatus.loaded, entries: entries));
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

  void filter(ActivityGroup group) => emit(state.copyWith(group: group));
}
