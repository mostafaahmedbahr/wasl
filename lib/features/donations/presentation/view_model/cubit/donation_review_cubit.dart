import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';
import 'package:wasl/features/donations/presentation/view_model/states/donation_review_state.dart';

/// Loads a charity's donations tab by tab and confirms or rejects them by
/// hand (DONOR-3). A decided donation leaves the pending tab at once.
///
/// [newDonations] fires when donors upload new receipts (the live listener
/// of the notification center); the open tab then reloads quietly.
class DonationReviewCubit extends Cubit<DonationReviewState> {
  DonationReviewCubit(
    this._repository, {
    this.pageSize = 20,
    Stream<Object?>? newDonations,
  }) : super(const DonationReviewState()) {
    _newDonations = newDonations?.listen((_) {
      if (state.status == ListLoadStatus.loaded) refresh();
    });
  }

  final DonationsRepository _repository;
  final int pageSize;
  int _serial = 0;
  StreamSubscription<Object?>? _newDonations;

  @override
  Future<void> close() async {
    await _newDonations?.cancel();
    return super.close();
  }

  /// Reads the first page of the current tab and the pending count. [silent]
  /// keeps the list on screen while it loads.
  Future<void> load({bool silent = false}) async {
    final tab = state.tab;
    if (!silent || state.status != ListLoadStatus.loaded) {
      emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    }
    _countPending();
    try {
      final page = await _repository.organizationDonations(
        status: tab,
        limit: pageSize,
      );
      if (isClosed || state.tab != tab) return;
      emit(
        state.copyWith(
          status: ListLoadStatus.loaded,
          items: page.items,
          cursor: page.cursor,
          clearCursor: page.cursor == null,
          hasMore: page.hasMore,
          isLoadingMore: false,
          clearError: true,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed || state.tab != tab) return;
      emit(
        state.copyWith(status: ListLoadStatus.failure, errorCode: failure.code),
      );
    }
  }

  Future<void> refresh() => load(silent: true);

  void selectTab(DonationStatus tab) {
    if (tab == state.tab) return;
    emit(
      DonationReviewState(
        tab: tab,
        pendingCount: state.pendingCount,
        busyIds: state.busyIds,
        outcome: state.outcome,
      ),
    );
    load();
  }

  /// Appends the next page; a failure only stops the spinner.
  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != ListLoadStatus.loaded) {
      return;
    }
    final tab = state.tab;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final page = await _repository.organizationDonations(
        status: tab,
        after: state.cursor,
        limit: pageSize,
      );
      if (isClosed || state.tab != tab) return;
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

  Future<void> confirm(Donation donation) => _decide(
    donation,
    DonationStatus.confirmed,
    () => _repository.confirm(donation),
  );

  Future<void> reject(Donation donation, String reason) => _decide(
    donation,
    DonationStatus.rejected,
    () => _repository.reject(donation, reason),
    reason: reason.trim(),
  );

  Future<void> _decide(
    Donation donation,
    DonationStatus decision,
    Future<String> Function() write, {
    String? reason,
  }) async {
    if (!donation.isPending || state.isBusy(donation.id)) return;
    emit(state.copyWith(busyIds: {...state.busyIds, donation.id}));
    try {
      final reviewer = await write();
      if (isClosed) return;
      final decided = donation.reviewed(
        status: decision,
        reviewedByUid: reviewer,
        rejectReason: reason,
      );
      _finish(donation, outcome: _outcome(decided, decision: decision));
    } on Failure catch (failure) {
      if (isClosed) return;
      final gone =
          failure.code == 'already_reviewed' ||
          failure.code == 'donation_not_found';
      _finish(
        donation,
        removeFromList: gone,
        outcome: _outcome(donation, errorCode: failure.code),
      );
      // Someone else decided it: show the lists as they are now.
      if (gone) load(silent: true);
    }
  }

  void _finish(
    Donation donation, {
    required DonationReviewOutcome outcome,
    bool removeFromList = true,
  }) {
    final busy = {...state.busyIds}..remove(donation.id);
    final leavesPending =
        removeFromList && state.tab == DonationStatus.pendingReview;
    final pending = state.pendingCount;
    emit(
      state.copyWith(
        busyIds: busy,
        items: leavesPending
            ? [
                for (final item in state.items)
                  if (item.id != donation.id) item,
              ]
            : null,
        pendingCount: leavesPending && pending != null && pending > 0
            ? pending - 1
            : null,
        outcome: outcome,
      ),
    );
  }

  DonationReviewOutcome _outcome(
    Donation donation, {
    DonationStatus? decision,
    String? errorCode,
  }) => DonationReviewOutcome(
    serial: ++_serial,
    donation: donation,
    decision: decision,
    errorCode: errorCode,
  );

  Future<void> _countPending() async {
    try {
      final count = await _repository.pendingCount();
      if (!isClosed) emit(state.copyWith(pendingCount: count));
    } on Failure {
      // The badge is optional; the list shows its own error.
    }
  }
}
