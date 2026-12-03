import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/features/register/presentation/states/register_form_state.dart';

/// Owns every non-text selection of the sign-up form.
class RegisterFormCubit extends Cubit<RegisterFormState> {
  RegisterFormCubit() : super(const RegisterFormState());

  /// Changing the governorate invalidates the previously chosen area.
  void selectGovernorate(String? id) {
    if (id == null) return;
    emit(state.copyWith(governorate: id, clearArea: true));
  }

  void selectArea(String? id) => emit(
    id == null ? state.copyWith(clearArea: true) : state.copyWith(area: id),
  );

  void setDateOfBirth(DateTime date) => emit(state.copyWith(dateOfBirth: date));

  void selectGender(Gender gender) => emit(state.copyWith(gender: gender));

  void toggleInterest(String id, {required bool selected}) {
    final next = {...state.interests};
    selected ? next.add(id) : next.remove(id);
    emit(state.copyWith(interests: Set.unmodifiable(next)));
  }

  void setShowNameInDonations(bool value) =>
      emit(state.copyWith(showNameInDonations: value));

  void setTermsAccepted(bool value) =>
      emit(state.copyWith(termsAccepted: value));

  void selectBank(String? id) => emit(
    id == null ? state.copyWith(clearBank: true) : state.copyWith(bankId: id),
  );

  void setActive(bool value) => emit(state.copyWith(isActive: value));

  void setLocation({required double latitude, required double longitude}) =>
      emit(state.copyWith(latitude: latitude, longitude: longitude));

  void passwordChanged(String value) => emit(state.copyWith(password: value));

  /// Signed-out accounts must not leave another person's selections behind.
  void reset() => emit(const RegisterFormState());
}
