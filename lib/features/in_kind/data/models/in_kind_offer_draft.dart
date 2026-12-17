import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';

/// What the donor filled in to offer goods (INK-1, INK-2).
@immutable
class InKindOfferDraft {
  const InKindOfferDraft({
    required this.category,
    required this.condition,
    required this.title,
    required this.governorate,
    required this.handover,
    required this.donorName,
    required this.phone,
    this.quantity = '',
    this.description = '',
    this.area,
    this.addressDetails = '',
    this.photos = const <XFile>[],
  });

  final InKindCategory category;
  final InKindCondition condition;
  final String title;
  final String quantity;
  final String description;
  final String governorate;
  final String? area;
  final InKindHandover handover;

  /// Contact, stored apart from the offer.
  final String donorName;
  final String phone;
  final String addressDetails;

  /// Up to [InKindOffer.maxPhotos], uploaded to Cloudinary.
  final List<XFile> photos;

  /// The phone as the rules expect it: `01` + 9 digits, Arabic-Indic
  /// digits and spaces or dashes allowed while typing.
  static String normalizePhone(String raw) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (final rune in raw.runes) {
      final char = String.fromCharCode(rune);
      final index = arabic.indexOf(char);
      if (index >= 0) {
        buffer.write(index);
      } else if (RegExp(r'[0-9]').hasMatch(char)) {
        buffer.write(char);
      }
    }
    var digits = buffer.toString();
    if (digits.startsWith('20') && digits.length == 12) {
      digits = digits.substring(1);
    }
    return digits;
  }

  static bool isValidPhone(String raw) =>
      RegExp(r'^01[0-9]{9}$').hasMatch(normalizePhone(raw));
}
