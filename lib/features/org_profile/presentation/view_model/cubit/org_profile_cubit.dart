import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/org_profile/data/models/org_profile.dart';
import 'package:wasl/features/org_profile/data/repos/org_profile_repository.dart';
import 'package:wasl/features/org_profile/presentation/view_model/states/org_profile_state.dart';

/// Loads, edits and saves the charity's own profile.
class OrgProfileCubit extends Cubit<OrgProfileState> {
  OrgProfileCubit(this._repository) : super(const OrgProfileState());

  final OrgProfileRepository _repository;

  Future<void> load() async {
    emit(const OrgProfileState());
    try {
      final profile = await _repository.load();
      if (!isClosed) {
        emit(state.copyWith(step: OrgProfileStep.ready, profile: profile));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(step: OrgProfileStep.failure, errorCode: failure.code),
        );
      }
    }
  }

  Future<void> uploadLogo(XFile file) async {
    final profile = state.profile;
    if (profile == null || state.isUploadingLogo) return;
    emit(state.copyWith(isUploadingLogo: true));
    try {
      final upload = await _repository.uploadLogo(file);
      if (isClosed) return;
      emit(
        state.copyWith(
          isUploadingLogo: false,
          profile: state.profile!.copyWith(
            logoUrl: upload.url,
            logoPublicId: upload.publicId,
          ),
        ),
      );
    } catch (error) {
      if (isClosed) return;
      _notify(
        OrgProfileNotice.logoFailed,
        code: error is Failure ? error.code : 'cloudinary_upload_failed',
        isUploadingLogo: false,
      );
    }
  }

  void logoPickFailed() =>
      _notify(OrgProfileNotice.logoFailed, code: 'image_pick_failed');

  void removeLogo() {
    final profile = state.profile;
    if (profile == null) return;
    emit(state.copyWith(profile: profile.copyWith(clearLogo: true)));
  }

  /// [edited] carries the form values; the logo comes from the state.
  Future<void> save(OrgProfile edited, {String? newPhone}) async {
    final current = state.profile;
    if (current == null || state.isSaving || state.isUploadingLogo) return;
    final profile = OrgProfile(
      displayName: edited.displayName,
      nameAr: edited.nameAr,
      nameEn: edited.nameEn,
      about: edited.about,
      contactEmail: edited.contactEmail,
      contactPhone: edited.contactPhone,
      websiteUrl: edited.websiteUrl,
      addressDetails: edited.addressDetails,
      governorate: edited.governorate,
      area: edited.area,
      latitude: edited.latitude,
      longitude: edited.longitude,
      logoUrl: current.logoUrl,
      logoPublicId: current.logoPublicId,
      bankId: edited.bankId,
      bankAccountNumber: edited.bankAccountNumber,
      phoneMasked: current.phoneMasked,
      status: current.status,
    );

    emit(state.copyWith(step: OrgProfileStep.saving));
    try {
      final user = await _repository.save(profile, newPhone: newPhone);
      if (isClosed) return;
      emit(
        state.copyWith(
          step: OrgProfileStep.ready,
          profile: profile,
          savedUser: user,
          notice: OrgProfileNotice.saved,
          noticeSerial: state.noticeSerial + 1,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(step: OrgProfileStep.ready));
      _notify(OrgProfileNotice.saveFailed, code: failure.code);
    }
  }

  void _notify(OrgProfileNotice notice, {String? code, bool? isUploadingLogo}) {
    emit(
      state.copyWith(
        notice: notice,
        errorCode: code,
        isUploadingLogo: isUploadingLogo,
        noticeSerial: state.noticeSerial + 1,
      ),
    );
  }
}
