import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../login/data/models/sign_up_request.dart';
import '../../../login/data/repos/auth_repository.dart';
import '../states/register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._repository, {OrganizationImageUploader? imageUploader})
    : _imageUploader = imageUploader ?? const CloudinaryService(),
      super(RegisterState.initial());

  final AuthRepository _repository;
  final OrganizationImageUploader _imageUploader;

  void accountTypeSelected(AccountType type) {
    emit(
      state.copyWith(
        accountType: type,
        clearError: true,
        status: RegisterStatus.initial,
        selectedInterests: const <String>[],
        showNameInDonations: true,
        termsAccepted: false,
        clearDateOfBirth: true,
        clearGender: true,
        clearOrganizationImage: true,
      ),
    );
  }

  void continueToDetails() {
    if (state.accountType == null) {
      emit(
        state.copyWith(
          status: RegisterStatus.failure,
          errorCode: 'account_type_required',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        step: RegisterStep.details,
        clearError: true,
        status: RegisterStatus.initial,
      ),
    );
  }

  void continueToCharityDetails(SignUpRequest request) {
    final error = request.commonValidationError();
    if (error != null) {
      emit(state.copyWith(status: RegisterStatus.failure, errorCode: error));
      return;
    }
    emit(
      state.copyWith(
        step: RegisterStep.charityDetails,
        clearError: true,
        status: RegisterStatus.initial,
      ),
    );
  }

  void continueToDonationDetails(SignUpRequest request) {
    final error = request.charityStepValidationError();
    if (error != null) {
      emit(state.copyWith(status: RegisterStatus.failure, errorCode: error));
      return;
    }
    emit(
      state.copyWith(
        step: RegisterStep.charityDonationDetails,
        clearError: true,
        status: RegisterStatus.initial,
      ),
    );
  }

  void backToAccountType() {
    emit(
      state.copyWith(
        step: RegisterStep.accountType,
        clearError: true,
        status: RegisterStatus.initial,
      ),
    );
  }

  void backToDetails() {
    emit(
      state.copyWith(
        step: RegisterStep.details,
        clearError: true,
        status: RegisterStatus.initial,
      ),
    );
  }

  void backToCharityDetails() {
    emit(
      state.copyWith(
        step: RegisterStep.charityDetails,
        clearError: true,
        status: RegisterStatus.initial,
      ),
    );
  }

  void passwordVisibilityToggled() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  void confirmPasswordVisibilityToggled() {
    emit(state.copyWith(obscureConfirmPassword: !state.obscureConfirmPassword));
  }

  void interestToggled(String interestId) {
    final interests = List<String>.from(state.selectedInterests);
    if (interests.contains(interestId)) {
      interests.remove(interestId);
    } else {
      interests.add(interestId);
    }
    emit(state.copyWith(selectedInterests: interests, clearError: true));
  }

  void showNameInDonationsChanged(bool value) {
    emit(state.copyWith(showNameInDonations: value));
  }

  void termsAcceptedChanged(bool value) {
    emit(state.copyWith(termsAccepted: value, clearError: true));
  }

  void dateOfBirthChanged(DateTime value) {
    emit(state.copyWith(dateOfBirth: value, clearError: true));
  }

  void genderChanged(Gender value) {
    emit(state.copyWith(gender: value, clearError: true));
  }

  Future<void> uploadOrganizationImage(XFile file) async {
    emit(
      state.copyWith(status: RegisterStatus.uploadingImage, clearError: true),
    );
    try {
      final upload = await _imageUploader.uploadImage(file);
      if (!isClosed) {
        emit(
          state.copyWith(
            status: RegisterStatus.initial,
            organizationImageUrl: upload.url,
            organizationImagePublicId: upload.publicId,
            clearError: true,
          ),
        );
      }
    } on Failure catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: RegisterStatus.failure,
            errorCode: error.message,
          ),
        );
      }
    }
  }

  Future<void> submit(SignUpRequest request) async {
    final validationError = request.validationError();
    if (validationError != null) {
      emit(
        state.copyWith(
          status: RegisterStatus.failure,
          errorCode: validationError,
        ),
      );
      return;
    }

    emit(state.copyWith(status: RegisterStatus.loading, clearError: true));
    try {
      await _repository.signUp(request);
      if (!isClosed) {
        emit(state.copyWith(status: RegisterStatus.success));
      }
    } on Failure catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: RegisterStatus.failure,
            errorCode: error.message,
          ),
        );
      }
    }
  }
}
