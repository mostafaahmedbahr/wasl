import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_summary.dart';
import 'package:wasl/features/dashboard/data/repos/dashboard_repository.dart';
import 'package:wasl/features/dashboard/presentation/view_model/states/dashboard_state.dart';

/// Loads the charity's cases and builds [DashboardSummary].
///
/// Reloads quietly when [changes] emits an added or updated case id.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(
    this._repository, {
    Stream<String>? changes,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const DashboardState()) {
    _changes = changes?.listen((_) => load(silent: true));
  }

  final DashboardRepository _repository;
  final DateTime Function() _clock;
  StreamSubscription<String>? _changes;

  Future<void> load({bool silent = false}) async {
    if (!silent || state.status != ListLoadStatus.loaded) {
      emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    }
    try {
      final source = await _repository.organizationCases();
      if (isClosed) return;
      emit(
        DashboardState(
          status: ListLoadStatus.loaded,
          summary: DashboardSummary.build(source.cases, now: _clock()),
          truncated: source.truncated,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ListLoadStatus.failure, errorCode: failure.code),
      );
    }
  }

  Future<void> refresh() => load(silent: true);

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
