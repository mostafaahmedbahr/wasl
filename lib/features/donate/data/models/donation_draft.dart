import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/cases/data/models/public_case.dart';

/// What the donor sends for one published case (DONOR-12).
@immutable
class DonationDraft {
  const DonationDraft({
    required this.publicCase,
    required this.amount,
    required this.receipt,
    required this.receiptBytes,
    required this.donorName,
    this.note = '',
  });

  final PublicCase publicCase;
  final num amount;
  final XFile receipt;

  /// The image bytes, read once: hashed for the duplicate check and shown as
  /// the preview.
  final Uint8List receiptBytes;

  /// The donor's name, or empty when they hide it (REG-7).
  final String donorName;
  final String note;
}
