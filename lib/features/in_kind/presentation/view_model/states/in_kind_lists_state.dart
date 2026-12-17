import 'package:flutter/foundation.dart';

import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/utils/list_load_status.dart';

/// One loadable list of offers.
@immutable
class InKindList {
  const InKindList({
    this.status = ListLoadStatus.loading,
    this.offers = const <InKindOffer>[],
    this.errorCode,
  });

  final ListLoadStatus status;
  final List<InKindOffer> offers;
  final String? errorCode;
}

/// The donor's own offers.
@immutable
class MyInKindOffersState {
  const MyInKindOffersState({
    this.list = const InKindList(),
    this.busyId,
    this.actionError,
    this.cancelledSerial = 0,
    this.serial = 0,
  });

  final InKindList list;

  /// The offer being withdrawn.
  final String? busyId;
  final String? actionError;

  /// Grows each time an offer was withdrawn.
  final int cancelledSerial;

  /// Grows with every action result.
  final int serial;

  MyInKindOffersState copyWith({
    InKindList? list,
    String? busyId,
    bool clearBusy = false,
  }) => MyInKindOffersState(
    list: list ?? this.list,
    busyId: clearBusy ? null : busyId ?? this.busyId,
    actionError: actionError,
    cancelledSerial: cancelledSerial,
    serial: serial,
  );

  MyInKindOffersState withResult({String? error, bool cancelled = false}) =>
      MyInKindOffersState(
        list: list,
        actionError: error,
        cancelledSerial: cancelled ? cancelledSerial + 1 : cancelledSerial,
        serial: serial + 1,
      );
}

/// The charity's board: open offers of its governorate, and its claims.
@immutable
class InKindBoardState {
  const InKindBoardState({
    this.available = const InKindList(),
    this.mine = const InKindList(),
    this.category,
    this.orgId,
  });

  final InKindList available;
  final InKindList mine;

  /// Filter on the open offers; null shows all.
  final InKindCategory? category;

  /// The charity this account acts for, to tell its own claims apart.
  final String? orgId;

  List<InKindOffer> get visibleAvailable {
    final filter = category;
    return filter == null
        ? available.offers
        : [
            for (final offer in available.offers)
              if (offer.category == filter) offer,
          ];
  }

  InKindBoardState copyWith({
    InKindList? available,
    InKindList? mine,
    InKindCategory? category,
    bool clearCategory = false,
    String? orgId,
  }) => InKindBoardState(
    available: available ?? this.available,
    mine: mine ?? this.mine,
    category: clearCategory ? null : category ?? this.category,
    orgId: orgId ?? this.orgId,
  );
}
