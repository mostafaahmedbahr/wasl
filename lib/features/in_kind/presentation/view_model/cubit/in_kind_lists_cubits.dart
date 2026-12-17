import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/in_kind/data/repos/in_kind_repository.dart';
import 'package:wasl/features/in_kind/presentation/view_model/states/in_kind_lists_state.dart';

Future<InKindList> _loadList(Future<List<InKindOffer>> Function() read) async {
  try {
    return InKindList(status: ListLoadStatus.loaded, offers: await read());
  } on Failure catch (failure) {
    return InKindList(status: ListLoadStatus.failure, errorCode: failure.code);
  }
}

/// "My in-kind donations": the donor's offers, and withdrawing one.
class MyInKindOffersCubit extends Cubit<MyInKindOffersState> {
  MyInKindOffersCubit(this._repository) : super(const MyInKindOffersState());

  final InKindRepository _repository;

  Future<void> load() async {
    if (state.list.status != ListLoadStatus.loading) {
      emit(state.copyWith(list: InKindList(offers: state.list.offers)));
    }
    final list = await _loadList(_repository.myOffers);
    if (!isClosed) emit(state.copyWith(list: list));
  }

  Future<void> cancel(InKindOffer offer) async {
    if (state.busyId != null) return;
    emit(state.copyWith(busyId: offer.id));
    try {
      final updated = await _repository.cancel(offer);
      if (isClosed) return;
      emit(
        state
            .copyWith(
              list: InKindList(
                status: ListLoadStatus.loaded,
                offers: [
                  for (final item in state.list.offers)
                    item.id == updated.id ? updated : item,
                ],
              ),
            )
            .withResult(cancelled: true),
      );
    } on Failure catch (failure) {
      if (!isClosed) emit(state.withResult(error: failure.code));
    }
  }
}

/// The charity's in-kind board (INK-3).
class InKindBoardCubit extends Cubit<InKindBoardState> {
  InKindBoardCubit(this._repository) : super(const InKindBoardState());

  final InKindRepository _repository;

  /// Both tabs at once.
  Future<void> load() async {
    emit(
      state.copyWith(
        available: InKindList(offers: state.available.offers),
        mine: InKindList(offers: state.mine.offers),
      ),
    );
    final orgId = state.orgId ?? await _orgIdOrNull();
    final (available, mine) = await (
      _loadList(_repository.available),
      _loadList(_repository.claimed),
    ).wait;
    if (!isClosed) {
      emit(state.copyWith(available: available, mine: mine, orgId: orgId));
    }
  }

  Future<String?> _orgIdOrNull() async {
    try {
      return await _repository.myOrgId();
    } on Failure {
      // The lists say what is wrong.
      return null;
    }
  }

  void filter(InKindCategory? category) =>
      emit(state.copyWith(category: category, clearCategory: category == null));
}
