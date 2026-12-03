import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/features/register/data/models/registration_draft.dart';
import 'package:wasl/features/register/data/repos/register_repository.dart';
import 'package:wasl/features/register/presentation/states/register_state.dart';

/// Owns the sign-up step machine, logo upload, submission and sign-out.
class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._repository, {OrganizationImageUploader? imageUploader})
    : _imageUploader = imageUploader ?? const CloudinaryService(),
      super(const RegisterState());

  final RegisterRepository _repository;
  final OrganizationImageUploader _imageUploader;

  void selectAccountType(AccountType type) {
    emit(
      state.copyWith(
        accountType: type,
        status: RegisterStatus.idle,
        clearError: true,
      ),
    );
  }

  void continueToAccount() {
    if (!state.canContinue) return;
    emit(
      state.copyWith(
        step: RegisterStep.account,
        status: RegisterStatus.idle,
        clearError: true,
      ),
    );
  }

  void continueToDetails() {
    if (state.step != RegisterStep.account) return;
    emit(
      state.copyWith(
        step: RegisterStep.details,
        status: RegisterStatus.idle,
        clearError: true,
      ),
    );
  }

  void continueToConfirmation() {
    if (state.step != RegisterStep.details) return;
    emit(
      state.copyWith(
        step: RegisterStep.confirmation,
        status: RegisterStatus.idle,
        clearError: true,
      ),
    );
  }

  void back() {
    final previous = switch (state.step) {
      RegisterStep.confirmation => RegisterStep.details,
      RegisterStep.details => RegisterStep.account,
      RegisterStep.account => RegisterStep.accountType,
      RegisterStep.accountType => RegisterStep.accountType,
    };
    emit(
      state.copyWith(
        step: previous,
        status: RegisterStatus.idle,
        clearError: true,
      ),
    );
  }

  void backToAccountType() {
    emit(
      state.copyWith(
        step: RegisterStep.accountType,
        status: RegisterStatus.idle,
        clearError: true,
      ),
    );
  }

  /// Uploads the organization logo and keeps the public URL in state.
  Future<void> uploadOrganizationLogo(XFile file) async {
    if (state.isUploadingImage) return;
    emit(state.copyWith(isUploadingImage: true, clearError: true));

    try {
      final upload = await _imageUploader.uploadImage(file);
      if (isClosed) return;
      emit(
        state.copyWith(
          organizationLogoUrl: upload.url,
          organizationLogoPublicId: upload.publicId,
          isUploadingImage: false,
          clearError: true,
        ),
      );
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isUploadingImage: false, errorCode: failure.code));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isUploadingImage: false,
            errorCode: 'cloudinary_upload_failed',
          ),
        );
      }
    }
  }

  Future<void> submit(RegistrationDraft draft) async {
    if (state.isSubmitting) return;
    emit(
      state.copyWith(
        step: RegisterStep.details,
        status: RegisterStatus.submitting,
        clearError: true,
      ),
    );

    try {
      final user = await _repository.register(draft);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RegisterStatus.authenticated,
          user: user,
          clearError: true,
        ),
      );
    } on AuthFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: RegisterStatus.failure,
            errorCode: failure.code,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(status: RegisterStatus.failure, errorCode: 'unknown'),
        );
      }
    }
  }

  Future<void> signOut() async {
    if (state.isSigningOut) return;
    emit(state.copyWith(isSigningOut: true, clearError: true));

    try {
      await _repository.signOut();
      if (!isClosed) emit(const RegisterState());
    } on AuthFailure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(isSigningOut: false, errorCode: failure.code));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(isSigningOut: false, errorCode: 'sign_out_failed'));
      }
    }
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
