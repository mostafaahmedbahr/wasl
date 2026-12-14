import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/cases/data/services/org_cases_store.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/edit_requests/data/services/identity_lookup_backfill.dart';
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
    EditRequestsRepository? editRequests,
    IdentityLookupBackfill? backfill,
    DateTime Function()? clock,
  }) : _funding = funding,
       _editRequests = editRequests,
       _backfill = backfill,
       _clock = clock ?? DateTime.now,
       super(const DashboardState()) {
    _snapshots = _store.snapshots.listen(_apply);
  }

  final OrgCasesStore _store;
  final DashboardFundingRepository? _funding;
  final EditRequestsRepository? _editRequests;
  final IdentityLookupBackfill? _backfill;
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
    final cases = _snapshot?.cases;
    if (cases != null) unawaited(_backfill?.ensure(cases));
    await Future.wait([_loadFunding(), refreshEditRequests()]);
  }

  /// Pull-to-refresh: keeps the current figures on screen while reloading.
  Future<void> refresh() async {
    await _run(_store.refresh);
    await Future.wait([_loadFunding(), refreshEditRequests()]);
  }

  /// Re-counts pending incoming edit requests (after the inbox closes).
  /// A failure leaves the count as it was: the banner is only a hint.
  Future<void> refreshEditRequests() async {
    final repository = _editRequests;
    if (repository == null) return;
    try {
      final incoming = await repository.incoming();
      if (isClosed) return;
      emit(
        state.copyWith(
          pendingEditRequests: incoming.where((r) => r.isPending).length,
        ),
      );
    } on Failure {
      return;
    }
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
        pendingEditRequests: state.pendingEditRequests,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _snapshots.cancel();
    return super.close();
  }
}
