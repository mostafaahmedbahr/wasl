import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// The donate form's non-text state: the picked receipt and the submit.
@immutable
class DonateState {
  const DonateState({
    this.receipt,
    this.receiptBytes,
    this.isPicking = false,
    this.isSubmitting = false,
    this.submitAttempted = false,
    this.donationId,
    this.errorCode,
    this.serial = 0,
  });

  final XFile? receipt;
  final Uint8List? receiptBytes;
  final bool isPicking;
  final bool isSubmitting;

  /// Send was tapped once, so a missing receipt is now shown as an error.
  final bool submitAttempted;

  /// Set once the donation is sent; the view then closes.
  final String? donationId;
  final String? errorCode;

  /// Grows with every result so the same error still shows twice.
  final int serial;

  bool get hasReceipt => receipt != null && receiptBytes != null;

  bool get showReceiptError => submitAttempted && !hasReceipt;

  DonateState copyWith({
    XFile? receipt,
    Uint8List? receiptBytes,
    bool? isPicking,
    bool? isSubmitting,
    bool? submitAttempted,
    String? donationId,
    String? errorCode,
    bool clearError = false,
    int? serial,
  }) => DonateState(
    receipt: receipt ?? this.receipt,
    receiptBytes: receiptBytes ?? this.receiptBytes,
    isPicking: isPicking ?? this.isPicking,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    submitAttempted: submitAttempted ?? this.submitAttempted,
    donationId: donationId ?? this.donationId,
    errorCode: clearError ? null : errorCode ?? this.errorCode,
    serial: serial ?? this.serial,
  );
}
