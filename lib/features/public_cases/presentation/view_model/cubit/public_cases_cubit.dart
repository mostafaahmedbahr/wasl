import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/cases/data/services/live_public_cases.dart';
import 'package:wasl/core/cases/data/models/public_case_item.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';
import 'package:wasl/features/public_cases/presentation/view_model/states/public_cases_state.dart';

/// Loads published cases page by page and keeps the donor's filters.
class PublicCasesCubit extends Cubit<PublicCasesState> {
  PublicCasesCubit(this._repository, {this.pageSize = 30, this.live})
    : super(const PublicCasesState());

  final PublicCasesRepository _repository;

  /// Live updates (DONOR-4); `null` reads once.
  final LivePublicCases? live;
  final int pageSize;
  StreamSubscription<Map<String, CaseFunding>>? _funding;

  /// Keeps the loaded cases' progress live, so a donation the charity just
  /// confirmed moves the bar at once (DONOR-4).
  void _watchFunding() {
    final live = this.live;
    if (live == null) return;
    _funding?.cancel();
    _funding = live
        .watchFunding([for (final item in state.items) item.id])
        .listen(
          (funding) {
            if (isClosed) return;
            emit(
              state.copyWith(
                items: [
                  for (final item in state.items)
                    PublicCaseItem(
                      publicCase: item.publicCase,
                      funding: funding[item.id] ?? item.funding,
                    ),
                ],
              ),
            );
          },
          // The page already shows what was read; live updates are a bonus.
          onError: (Object _) {},
        );
  }

  @override
  Future<void> close() async {
    await _funding?.cancel();
    return super.close();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent || state.status != ListLoadStatus.loaded) {
      emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    }
    try {
      final page = await _repository.publishedCases(limit: pageSize);
      if (isClosed) return;
      emit(
        PublicCasesState(
          status: ListLoadStatus.loaded,
          items: page.items,
          cursor: page.cursor,
          hasMore: page.hasMore,
          category: state.category,
          governorate: state.governorate,
        ),
      );
      _watchFunding();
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

  Future<void> refresh() => load(silent: true);

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != ListLoadStatus.loaded) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    try {
      final page = await _repository.publishedCases(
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
      _watchFunding();
    } on Failure {
      if (!isClosed) emit(state.copyWith(isLoadingMore: false, hasMore: false));
    }
  }

  void filterCategory(NeedType? category) => emit(
    category == null
        ? state.copyWith(clearCategory: true)
        : state.copyWith(category: category),
  );

  void filterGovernorate(String? governorate) => emit(
    governorate == null
        ? state.copyWith(clearGovernorate: true)
        : state.copyWith(governorate: governorate),
  );
}
