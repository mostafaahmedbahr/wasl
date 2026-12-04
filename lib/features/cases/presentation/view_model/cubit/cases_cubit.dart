import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/cases/data/repos/cases_repository.dart';
import 'package:wasl/features/cases/presentation/view_model/states/cases_state.dart';

/// Loads the organization's cases page by page and keeps the search text
/// and status filter. When [changes] reports a case, only that case is read
/// again and patched in place, so loaded pages and scroll position stay.
class CasesCubit extends Cubit<CasesState> {
  CasesCubit(this._repository, {Stream<String>? changes, this.pageSize = 20})
    : super(const CasesState()) {
    _changes = changes?.listen(_patch);
  }

  final CasesRepository _repository;
  final int pageSize;
  StreamSubscription<String>? _changes;

  /// Reads the first page again. [silent] keeps the current list on screen
  /// while it loads (pull-to-refresh, a case added elsewhere).
  Future<void> load({bool silent = false}) async {
    if (!silent || state.status != ListLoadStatus.loaded) {
      emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    }
    try {
      final page = await _repository.organizationCases(limit: pageSize);
      if (isClosed) return;
      emit(
        CasesState(
          status: ListLoadStatus.loaded,
          items: page.items,
          cursor: page.cursor,
          hasMore: page.hasMore,
          query: state.query,
          statusFilter: state.statusFilter,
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

  /// Appends the next page; a failure only stops the spinner, the loaded
  /// cases stay.
  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != ListLoadStatus.loaded) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    try {
      final page = await _repository.organizationCases(
        after: state.cursor,
        limit: pageSize,
      );
      if (isClosed) return;
      final known = {for (final item in state.items) item.id};
      emit(
        state.copyWith(
          items: [
            ...state.items,
            ...page.items.where((item) => !known.contains(item.id)),
          ],
          cursor: page.cursor,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
      );
    } on Failure {
      if (!isClosed) emit(state.copyWith(isLoadingMore: false, hasMore: false));
    }
  }

  /// Re-reads one case: replaces its row, adds a new case on top, or drops
  /// one that is gone. Before the first load there is nothing to patch.
  Future<void> _patch(String caseId) async {
    if (state.status != ListLoadStatus.loaded) return;
    final HouseholdCase? updated;
    try {
      updated = await _repository.caseById(caseId);
    } on Failure {
      return; // The next pull-to-refresh corrects it.
    }
    if (isClosed) return;
    final items = [...state.items];
    final index = items.indexWhere((item) => item.id == caseId);
    if (updated == null) {
      if (index < 0) return;
      items.removeAt(index);
    } else if (index >= 0) {
      items[index] = updated;
    } else {
      items.insert(0, updated);
    }
    emit(state.copyWith(items: items));
  }

  void search(String query) => emit(state.copyWith(query: query));

  void filterBy(CaseStatus? status) => emit(
    status == null
        ? state.copyWith(clearStatusFilter: true)
        : state.copyWith(statusFilter: status),
  );

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
