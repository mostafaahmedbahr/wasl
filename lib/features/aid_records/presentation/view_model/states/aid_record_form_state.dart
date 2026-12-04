import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';

/// The aid form's picks (text fields live in the view's controllers).
@immutable
class AidRecordFormState {
  const AidRecordFormState({
    required this.type,
    required this.deliveryMethod,
    this.date,
    this.proof,
    this.proofBytes,
    this.isPicking = false,
    this.isSaving = false,
    this.saved = false,
    this.errorCode,
    this.serial = 0,
  });

  final NeedType type;
  final DeliveryMethod deliveryMethod;
  final DateTime? date;
  final XFile? proof;

  /// The proof image, read once for the preview.
  final Uint8List? proofBytes;
  final bool isPicking;
  final bool isSaving;

  /// The record was written; the screen closes.
  final bool saved;

  /// Why saving or picking failed (see `caseManageError`).
  final String? errorCode;

  /// Grows with every result so the same one twice still shows.
  final int serial;

  AidRecordFormState copyWith({
    NeedType? type,
    DeliveryMethod? deliveryMethod,
    DateTime? date,
    bool clearDate = false,
    XFile? proof,
    Uint8List? proofBytes,
    bool clearProof = false,
    bool? isPicking,
    bool? isSaving,
  }) => AidRecordFormState(
    type: type ?? this.type,
    deliveryMethod: deliveryMethod ?? this.deliveryMethod,
    date: clearDate ? null : date ?? this.date,
    proof: clearProof ? null : proof ?? this.proof,
    proofBytes: clearProof ? null : proofBytes ?? this.proofBytes,
    isPicking: isPicking ?? this.isPicking,
    isSaving: isSaving ?? this.isSaving,
    saved: saved,
    errorCode: errorCode,
    serial: serial,
  );

  AidRecordFormState withResult({bool saved = false, String? errorCode}) =>
      AidRecordFormState(
        type: type,
        deliveryMethod: deliveryMethod,
        date: date,
        proof: proof,
        proofBytes: proofBytes,
        saved: saved,
        errorCode: errorCode,
        serial: serial + 1,
      );
}
