import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';
import 'package:wasl/features/donations/presentation/view_model/states/my_donations_state.dart';

/// Loads the signed-in donor's donations page by page.
class MyDonationsCubit extends Cubit<MyDonationsState> {
  MyDonationsCubit(this._repository, {this.pageSize = 20})
    : super(const MyDonationsState());

  final DonationsRepository _repository;
  final int pageSize;

  Future<void> load({bool silent = false}) async {
    if (!silent || state.status != ListLoadStatus.loaded) {
      emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    }
    try {
      final page = await _repository.myDonations(limit: pageSize);
      if (!isClosed) {
        emit(
          MyDonationsState(
            status: ListLoadStatus.loaded,
            items: page.items,
            cursor: page.cursor,
            hasMore: page.hasMore,
          ),
        );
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

  Future<void> refresh() => load(silent: true);

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != ListLoadStatus.loaded) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    try {
      final page = await _repository.myDonations(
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
}
