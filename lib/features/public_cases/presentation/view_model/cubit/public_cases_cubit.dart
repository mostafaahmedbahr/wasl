import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';
import 'package:wasl/features/public_cases/presentation/view_model/states/public_cases_state.dart';

/// Loads published cases page by page and keeps the donor's filters.
class PublicCasesCubit extends Cubit<PublicCasesState> {
  PublicCasesCubit(this._repository, {this.pageSize = 30})
    : super(const PublicCasesState());

  final PublicCasesRepository _repository;
  final int pageSize;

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
