import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/catalog/egypt_locations.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/features/in_kind/data/models/in_kind_offer_draft.dart';
import 'package:wasl/features/in_kind/data/repos/in_kind_repository.dart';
import 'package:wasl/features/in_kind/presentation/view_model/states/in_kind_form_state.dart';

/// The donor's "new in-kind donation" form (INK-1, INK-2).
class InKindFormCubit extends Cubit<InKindFormState> {
  /// [governorate] and [area] start from the donor's profile when they are
  /// known catalog ids.
  InKindFormCubit(this._repository, {String? governorate, String? area})
    : super(
        InKindFormState(
          governorate: EgyptLocations.governorate(governorate)?.id,
          area: EgyptLocations.city(governorate, area)?.id,
        ),
      );

  final InKindRepository _repository;

  /// Fetches the contact of the donor's previous offer for the form.
  Future<void> loadLastContact() async {
    final contact = await _repository.lastContact();
    if (contact != null && !isClosed) {
      emit(state.copyWith(lastContact: contact));
    }
  }

  void setCategory(InKindCategory value) =>
      emit(state.copyWith(category: value));

  void setCondition(InKindCondition value) =>
      emit(state.copyWith(condition: value));

  void setHandover(InKindHandover value) =>
      emit(state.copyWith(handover: value));

  /// A new governorate clears the city, which belongs to the old one.
  void setGovernorate(String? value) {
    if (value == null || value == state.governorate) return;
    emit(state.copyWith(governorate: value, clearArea: true));
  }

  void setArea(String? value) =>
      emit(state.copyWith(area: value, clearArea: value == null));

  /// Returns false when a picker is already open or there is no room.
  bool startPicking() {
    if (state.isPicking || state.isSaving || !state.canAddPhoto) return false;
    emit(state.copyWith(isPicking: true));
    return true;
  }

  Future<void> addPhoto(XFile? file) async {
    if (file == null) {
      emit(state.copyWith(isPicking: false));
      return;
    }
    final bytes = await file.readAsBytes();
    if (isClosed) return;
    emit(
      state.copyWith(
        photos: [...state.photos, file],
        photoBytes: [...state.photoBytes, bytes],
        isPicking: false,
      ),
    );
  }

  void pickFailed() {
    if (isClosed) return;
    emit(
      state
          .copyWith(isPicking: false)
          .withResult(errorCode: 'image_pick_failed'),
    );
  }

  void removePhoto(int index) {
    if (state.isSaving || index < 0 || index >= state.photos.length) return;
    emit(
      state.copyWith(
        photos: [...state.photos]..removeAt(index),
        photoBytes: [...state.photoBytes]..removeAt(index),
      ),
    );
  }

  Future<void> publish({
    required String title,
    required String quantity,
    required String description,
    required String donorName,
    required String phone,
    required String addressDetails,
  }) async {
    final governorate = state.governorate;
    if (governorate == null || state.isSaving) return;
    emit(state.copyWith(isSaving: true));
    try {
      await _repository.create(
        InKindOfferDraft(
          category: state.category,
          condition: state.condition,
          title: title,
          quantity: quantity,
          description: description,
          governorate: governorate,
          area: state.area,
          handover: state.handover,
          donorName: donorName,
          phone: phone,
          addressDetails: addressDetails,
          photos: state.photos,
        ),
      );
      if (!isClosed) emit(state.withResult(saved: true));
    } on Failure catch (failure) {
      if (!isClosed) emit(state.withResult(errorCode: failure.code));
    }
  }
}
