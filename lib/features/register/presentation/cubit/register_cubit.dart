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
    _advanceFrom(RegisterStep.accountType);
  }

  void continueToDetails() => _advanceFrom(RegisterStep.account);

  /// Charity-only: donors have no confirmation step, so this is a no-op.
  void continueToConfirmation() => _advanceFrom(RegisterStep.details);

  /// Moves to the next step of the account type's path, only from [from].
  void _advanceFrom(RegisterStep from) {
    final next = state.nextStep;
    if (state.step != from || next == null) return;
    _goTo(next);
  }

  void back() => _goTo(state.previousStep ?? state.steps.first);

  void _goTo(RegisterStep step) {
    emit(
      state.copyWith(step: step, status: RegisterStatus.idle, clearError: true),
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

  /// Uploads the optional organization logo and keeps its URL in state.
  ///
  /// A failure only sets [RegisterState.logoErrorCode]; sign-up continues
  /// without a logo.
  Future<void> uploadOrganizationLogo(XFile file) async {
    if (state.isUploadingImage) return;
    emit(state.copyWith(isUploadingImage: true, clearLogoError: true));

    try {
      final upload = await _imageUploader.uploadImage(file);
      if (isClosed) return;
      emit(
        state.copyWith(
          organizationLogoUrl: upload.url,
          organizationLogoPublicId: upload.publicId,
          isUploadingImage: false,
          clearLogoError: true,
        ),
      );
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(isUploadingImage: false, logoErrorCode: failure.code),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isUploadingImage: false,
            logoErrorCode: 'cloudinary_upload_failed',
          ),
        );
      }
    }
  }

  /// The gallery could not be opened (permission denied, plugin error).
  void logoPickFailed() =>
      emit(state.copyWith(logoErrorCode: 'image_pick_failed'));

  void removeOrganizationLogo() =>
      emit(state.copyWith(clearLogo: true, clearLogoError: true));

  void dismissLogoError() => emit(state.copyWith(clearLogoError: true));

  Future<void> submit(RegistrationDraft draft) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(status: RegisterStatus.submitting, clearError: true));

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
