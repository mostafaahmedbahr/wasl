import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/services/org_cases_store.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_summary.dart';
import 'package:wasl/features/dashboard/presentation/view_model/states/dashboard_state.dart';

/// Builds [DashboardSummary] from the shared [OrgCasesStore].
///
/// The store loads once and patches single cases as they change, so this
/// cubit only rebuilds the summary; it never reads Firestore itself.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const DashboardState()) {
    _snapshots = _store.snapshots.listen(_apply);
  }

  final OrgCasesStore _store;
  final DateTime Function() _clock;
  late final StreamSubscription<OrgCasesSnapshot> _snapshots;

  Future<void> load() async {
    final current = _store.current;
    if (current != null) return _apply(current);
    emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    await _run(_store.ensureLoaded);
  }

  /// Pull-to-refresh: keeps the current figures on screen while reloading.
  Future<void> refresh() => _run(_store.refresh);

  Future<void> _run(Future<OrgCasesSnapshot> Function() action) async {
    try {
      _apply(await action());
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ListLoadStatus.failure, errorCode: failure.code),
      );
    }
  }

  void _apply(OrgCasesSnapshot snapshot) {
    if (isClosed) return;
    emit(
      DashboardState(
        status: ListLoadStatus.loaded,
        summary: DashboardSummary.build(snapshot.cases, now: _clock()),
        truncated: snapshot.truncated,
        isPartial: !snapshot.isComplete,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _snapshots.cancel();
    return super.close();
  }
}
