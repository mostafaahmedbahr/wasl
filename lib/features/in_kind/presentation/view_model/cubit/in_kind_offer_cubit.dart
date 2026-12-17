import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/features/in_kind/data/repos/in_kind_repository.dart';
import 'package:wasl/features/in_kind/presentation/view_model/states/in_kind_offer_state.dart';

/// One offer: claim, release, receive (charity) or withdraw (donor), the
/// donor's contact once this viewer may read it (INK-2), and for the donor
/// the charity holding the claim (INK-10).
class InKindOfferCubit extends Cubit<InKindOfferState> {
  /// [orgId] is the charity this viewer acts for (null for the donor).
  InKindOfferCubit(this._repository, InKindOffer offer, {this.orgId})
    : super(InKindOfferState(offer: offer));

  final InKindRepository _repository;
  final String? orgId;

  bool get isDonorView => orgId == null;

  /// The donor's contact and, for the donor, the claiming charity.
  Future<void> load() => Future.wait([loadContact(), loadClaimer()]);

  /// Loads the claiming charity for the donor while one holds or received
  /// the offer.
  Future<void> loadClaimer() async {
    final offer = state.offer;
    final held =
        offer.claimedOrgId != null &&
        (offer.status == InKindStatus.claimed ||
            offer.status == InKindStatus.received);
    if (!isDonorView || !held) {
      emit(
        state.copyWith(
          clearClaimer: true,
          claimerStatus: InKindContactStatus.hidden,
        ),
      );
      return;
    }
    emit(state.copyWith(claimerStatus: InKindContactStatus.loading));
    try {
      final claimer = await _repository.claimerOf(offer);
      if (!isClosed) {
        emit(
          state.copyWith(
            claimer: claimer,
            claimerStatus: InKindContactStatus.loaded,
          ),
        );
      }
    } on Failure {
      if (!isClosed) {
        emit(state.copyWith(claimerStatus: InKindContactStatus.failed));
      }
    }
  }

  /// The phone and name of this charity's last claim, to fill the claim
  /// form.
  Future<InKindClaimDetails?> claimDefaults() => _repository.lastClaimDetails();

  /// Loads the contact when the viewer may read it: the donor, or the
  /// charity holding the claim.
  Future<void> loadContact() async {
    final offer = state.offer;
    final allowed = isDonorView || offer.isClaimedBy(orgId);
    if (!allowed) {
      emit(
        state.copyWith(
          clearContact: true,
          contactStatus: InKindContactStatus.hidden,
        ),
      );
      return;
    }
    emit(state.copyWith(contactStatus: InKindContactStatus.loading));
    try {
      final contact = await _repository.contactOf(offer);
      if (!isClosed) {
        emit(
          state.copyWith(
            contact: contact,
            contactStatus: InKindContactStatus.loaded,
          ),
        );
      }
    } on Failure {
      if (!isClosed) {
        emit(state.copyWith(contactStatus: InKindContactStatus.failed));
      }
    }
  }

  Future<void> claim(InKindClaimDetails details) =>
      _run((offer) => _repository.claim(offer, details), InKindAction.claimed);

  Future<void> release() => _run(_repository.release, InKindAction.released);

  Future<void> markReceived() =>
      _run(_repository.markReceived, InKindAction.received);

  Future<void> cancel() => _run(_repository.cancel, InKindAction.cancelled);

  Future<void> _run(
    Future<InKindOffer> Function(InKindOffer) action,
    InKindAction done,
  ) async {
    if (state.isBusy) return;
    emit(state.copyWith(isBusy: true));
    try {
      final updated = await action(state.offer);
      if (isClosed) return;
      emit(state.copyWith(offer: updated).withResult(done: done));
      await load();
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.withResult(errorCode: failure.code));
    }
  }
}
