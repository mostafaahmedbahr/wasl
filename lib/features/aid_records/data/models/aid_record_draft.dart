import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';

/// What the charity typed in the aid form (AID-7).
@immutable
class AidRecordDraft {
  const AidRecordDraft({
    required this.type,
    required this.date,
    required this.deliveryMethod,
    this.value,
    this.quantity,
    this.notes = '',
    this.proof,
    this.supersedes,
  });

  final NeedType type;
  final double? value;
  final double? quantity;
  final DateTime date;
  final DeliveryMethod deliveryMethod;
  final String notes;

  /// Optional photo of the delivery, uploaded to Cloudinary.
  final XFile? proof;

  /// The record this one corrects.
  final AidRecord? supersedes;
}

/// A case's aid records with the corrected ones marked.
@immutable
class AidHistory {
  AidHistory(List<AidRecord> records)
    : records = List.unmodifiable(
        [...records]..sort((a, b) {
          final byDate = b.date.compareTo(a.date);
          if (byDate != 0) return byDate;
          final aAt = a.createdAt ?? a.date;
          return (b.createdAt ?? b.date).compareTo(aAt);
        }),
      ),
      correctedIds = {
        for (final record in records)
          if (record.supersedes != null) record.supersedes!,
      };

  static final AidHistory empty = AidHistory(const []);

  /// Newest delivery first.
  final List<AidRecord> records;

  /// Ids a later record corrects; these no longer count.
  final Set<String> correctedIds;

  bool isCorrected(AidRecord record) => correctedIds.contains(record.id);

  /// Sum of the values of records that were not corrected.
  double get totalValue => records
      .where((r) => !isCorrected(r))
      .fold(0, (sum, r) => sum + (r.value ?? 0));

  bool get isEmpty => records.isEmpty;
}
