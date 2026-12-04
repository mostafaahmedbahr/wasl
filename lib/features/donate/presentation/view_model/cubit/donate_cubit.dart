import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/donate/data/models/donation_draft.dart';
import 'package:wasl/features/donate/data/repos/donate_repository.dart';
import 'package:wasl/features/donate/presentation/view_model/states/donate_state.dart';

/// Picks the receipt and sends the donation for one published case.
class DonateCubit extends Cubit<DonateState> {
  DonateCubit(this._repository, {required this.publicCase, required this.user})
    : super(const DonateState());

  final DonateRepository _repository;
  final PublicCase publicCase;
  final AppUser user;

  /// The name the charity will see (REG-7: empty means «متبرع»).
  String get donorName => user.showNameInDonations ? user.displayName : '';

  /// Returns false when a pick is already running.
  bool startPicking() {
    if (state.isPicking || state.isSubmitting) return false;
    emit(state.copyWith(isPicking: true));
    return true;
  }

  Future<void> setReceipt(XFile? file) async {
    if (file == null) {
      emit(state.copyWith(isPicking: false));
      return;
    }
    try {
      final bytes = await file.readAsBytes();
      if (!isClosed) {
        emit(
          state.copyWith(receipt: file, receiptBytes: bytes, isPicking: false),
        );
      }
    } catch (_) {
      pickFailed();
    }
  }

  void pickFailed() {
    if (isClosed) return;
    emit(
      state.copyWith(
        isPicking: false,
        errorCode: 'image_pick_failed',
        serial: state.serial + 1,
      ),
    );
  }

  /// Records a send attempt; returns whether a receipt is picked.
  bool attemptSubmit() {
    if (!state.submitAttempted) emit(state.copyWith(submitAttempted: true));
    return state.hasReceipt;
  }

  Future<void> submit({required num amount, String note = ''}) async {
    if (state.isSubmitting || !state.hasReceipt) return;
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      final id = await _repository.submit(
        DonationDraft(
          publicCase: publicCase,
          amount: amount,
          receipt: state.receipt!,
          receiptBytes: state.receiptBytes!,
          donorName: donorName,
          note: note,
        ),
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            isSubmitting: false,
            donationId: id,
            serial: state.serial + 1,
          ),
        );
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isSubmitting: false,
            errorCode: failure.code,
            serial: state.serial + 1,
          ),
        );
      }
    }
  }
}
