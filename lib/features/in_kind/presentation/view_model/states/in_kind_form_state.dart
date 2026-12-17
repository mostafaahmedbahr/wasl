import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';

/// The offer form's picks (text fields live in the view's controllers).
@immutable
class InKindFormState {
  const InKindFormState({
    this.category = InKindCategory.clothes,
    this.condition = InKindCondition.good,
    this.handover = InKindHandover.pickup,
    this.governorate,
    this.area,
    this.photos = const <XFile>[],
    this.photoBytes = const <Uint8List>[],
    this.isPicking = false,
    this.isSaving = false,
    this.saved = false,
    this.errorCode,
    this.serial = 0,
    this.lastContact,
  });

  final InKindCategory category;
  final InKindCondition condition;
  final InKindHandover handover;
  final String? governorate;
  final String? area;
  final List<XFile> photos;

  /// [photos], read once for the previews (same order).
  final List<Uint8List> photoBytes;
  final bool isPicking;
  final bool isSaving;

  /// The offer was published; the screen closes.
  final bool saved;

  /// Why saving or picking failed (see `inKindError`).
  final String? errorCode;

  /// Grows with every result so the same one twice still shows.
  final int serial;

  /// Phone and address from the donor's previous offer, once loaded.
  final InKindContact? lastContact;

  bool get canAddPhoto => photos.length < InKindOffer.maxPhotos;

  InKindFormState copyWith({
    InKindCategory? category,
    InKindCondition? condition,
    InKindHandover? handover,
    String? governorate,
    String? area,
    bool clearArea = false,
    List<XFile>? photos,
    List<Uint8List>? photoBytes,
    bool? isPicking,
    bool? isSaving,
    InKindContact? lastContact,
  }) => InKindFormState(
    category: category ?? this.category,
    condition: condition ?? this.condition,
    handover: handover ?? this.handover,
    governorate: governorate ?? this.governorate,
    area: clearArea ? null : area ?? this.area,
    photos: photos ?? this.photos,
    photoBytes: photoBytes ?? this.photoBytes,
    isPicking: isPicking ?? this.isPicking,
    isSaving: isSaving ?? this.isSaving,
    saved: saved,
    errorCode: errorCode,
    serial: serial,
    lastContact: lastContact ?? this.lastContact,
  );

  InKindFormState withResult({bool saved = false, String? errorCode}) =>
      InKindFormState(
        category: category,
        condition: condition,
        handover: handover,
        governorate: governorate,
        area: area,
        photos: photos,
        photoBytes: photoBytes,
        saved: saved,
        errorCode: errorCode,
        serial: serial + 1,
        lastContact: lastContact,
      );
}
