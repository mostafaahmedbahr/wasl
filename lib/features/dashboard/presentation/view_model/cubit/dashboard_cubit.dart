import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/cases/data/services/org_cases_store.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_ready_case.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_summary.dart';
import 'package:wasl/features/dashboard/data/repos/dashboard_funding_repository.dart';
import 'package:wasl/features/dashboard/presentation/view_model/states/dashboard_state.dart';

/// Builds [DashboardSummary] from the shared [OrgCasesStore], plus the
/// "Ready to deliver" list from what the charity's public cases collected.
///
/// The store loads once and patches single cases as they change, so a case
/// marked "Aid delivered" leaves the ready list without another read.
/// Funding is read again only on load and pull-to-refresh.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(
    this._store, {
    DashboardFundingRepository? funding,
    DateTime Function()? clock,
  }) : _funding = funding,
       _clock = clock ?? DateTime.now,
       super(const DashboardState()) {
    _snapshots = _store.snapshots.listen(_apply);
  }

  final OrgCasesStore _store;
  final DashboardFundingRepository? _funding;
  final DateTime Function() _clock;
  late final StreamSubscription<OrgCasesSnapshot> _snapshots;

  OrgCasesSnapshot? _snapshot;
  List<PublicCaseItem> _publicItems = const [];

  Future<void> load() async {
    final current = _store.current;
    if (current != null) {
      _apply(current);
    } else {
      emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
      await _run(_store.ensureLoaded);
    }
    await _loadFunding();
  }

  /// Pull-to-refresh: keeps the current figures on screen while reloading.
  Future<void> refresh() async {
    await _run(_store.refresh);
    await _loadFunding();
  }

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

  Future<void> _loadFunding() async {
    final funding = _funding;
    final cases = _snapshot?.cases;
    if (funding == null || cases == null || cases.isEmpty) return;
    _publicItems = await funding.openPublicCases(cases.first.ownerOrgId);
    if (isClosed) return;
    emit(state.copyWith(readyToDeliver: _ready()));
  }

  List<DashboardReadyCase> _ready() =>
      DashboardReadyCase.pick(_snapshot?.cases ?? const [], _publicItems);

  void _apply(OrgCasesSnapshot snapshot) {
    if (isClosed) return;
    _snapshot = snapshot;
    emit(
      DashboardState(
        status: ListLoadStatus.loaded,
        summary: DashboardSummary.build(snapshot.cases, now: _clock()),
        truncated: snapshot.truncated,
        isPartial: !snapshot.isComplete,
        readyToDeliver: _ready(),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _snapshots.cancel();
    return super.close();
  }
}
