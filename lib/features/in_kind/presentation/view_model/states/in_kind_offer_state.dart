import 'package:flutter/foundation.dart';

import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';

/// What the last action on the offer did, for the screen's message.
enum InKindAction { claimed, released, received, cancelled }

enum InKindContactStatus { hidden, loading, loaded, failed }

/// One offer's details screen.
@immutable
class InKindOfferState {
  const InKindOfferState({
    required this.offer,
    this.contact,
    this.contactStatus = InKindContactStatus.hidden,
    this.claimer,
    this.claimerStatus = InKindContactStatus.hidden,
    this.isBusy = false,
    this.done,
    this.errorCode,
    this.serial = 0,
    this.changed = false,
  });

  final InKindOffer offer;
  final InKindContact? contact;
  final InKindContactStatus contactStatus;

  /// The charity holding the claim, for the donor (INK-10).
  final InKindClaimer? claimer;
  final InKindContactStatus claimerStatus;
  final bool isBusy;
  final InKindAction? done;
  final String? errorCode;

  /// Grows with every action result.
  final int serial;

  /// Something changed, so the list behind should reload.
  final bool changed;

  InKindOfferState copyWith({
    InKindOffer? offer,
    InKindContact? contact,
    bool clearContact = false,
    InKindContactStatus? contactStatus,
    InKindClaimer? claimer,
    bool clearClaimer = false,
    InKindContactStatus? claimerStatus,
    bool? isBusy,
  }) => InKindOfferState(
    offer: offer ?? this.offer,
    contact: clearContact ? null : contact ?? this.contact,
    contactStatus: contactStatus ?? this.contactStatus,
    claimer: clearClaimer ? null : claimer ?? this.claimer,
    claimerStatus: claimerStatus ?? this.claimerStatus,
    isBusy: isBusy ?? this.isBusy,
    done: done,
    errorCode: errorCode,
    serial: serial,
    changed: changed,
  );

  InKindOfferState withResult({InKindAction? done, String? errorCode}) =>
      InKindOfferState(
        offer: offer,
        contact: contact,
        contactStatus: contactStatus,
        claimer: claimer,
        claimerStatus: claimerStatus,
        done: done,
        errorCode: errorCode,
        serial: serial + 1,
        changed: changed || done != null,
      );
}
