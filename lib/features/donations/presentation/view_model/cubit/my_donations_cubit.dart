import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';
import 'package:wasl/features/donations/presentation/view_model/states/my_donations_state.dart';

/// Follows the signed-in donor's donations live, so a charity's decision
/// shows without a refresh (DONOR-13). «More» widens the live window.
class MyDonationsCubit extends Cubit<MyDonationsState> {
  MyDonationsCubit(this._repository, {this.pageSize = 20})
    : _limit = pageSize,
      super(const MyDonationsState());

  final DonationsRepository _repository;
  final int pageSize;
  int _limit;
  StreamSubscription<List<Donation>>? _subscription;

  Future<void> load({bool silent = false}) async {
    if (!silent || state.status != ListLoadStatus.loaded) {
      emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    }
    await _subscription?.cancel();
    final limit = _limit;
    _subscription = _repository
        .watchMyDonations(limit: limit)
        .listen(
          (items) {
            if (isClosed) return;
            emit(
              MyDonationsState(
                status: ListLoadStatus.loaded,
                items: items,
                hasMore: items.length >= limit,
              ),
            );
          },
          onError: (Object error) {
            if (isClosed) return;
            if (state.status == ListLoadStatus.loaded) {
              emit(state.copyWith(isLoadingMore: false, hasMore: false));
              return;
            }
            emit(
              state.copyWith(
                status: ListLoadStatus.failure,
                errorCode: error is Failure
                    ? error.code
                    : 'donations_load_failed',
              ),
            );
          },
        );
  }

  Future<void> refresh() => load(silent: true);

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != ListLoadStatus.loaded) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    _limit += pageSize;
    await load(silent: true);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
