import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/features/org_profile/data/models/org_profile.dart';

enum OrgProfileStep { loading, ready, saving, failure }

/// What just happened, shown once as a toast.
enum OrgProfileNotice { saved, saveFailed, logoFailed }

@immutable
class OrgProfileState {
  const OrgProfileState({
    this.step = OrgProfileStep.loading,
    this.profile,
    this.isUploadingLogo = false,
    this.errorCode,
    this.notice,
    this.noticeSerial = 0,
    this.savedUser,
  });

  final OrgProfileStep step;

  /// `null` until loaded. Holds the logo between uploads; the text fields
  /// live in the form.
  final OrgProfile? profile;
  final bool isUploadingLogo;
  final String? errorCode;
  final OrgProfileNotice? notice;

  /// Grows with every notice so the same notice still shows twice.
  final int noticeSerial;

  /// Set once a save succeeds, so the shell can adopt the new profile.
  final AppUser? savedUser;

  bool get isSaving => step == OrgProfileStep.saving;

  OrgProfileState copyWith({
    OrgProfileStep? step,
    OrgProfile? profile,
    bool? isUploadingLogo,
    String? errorCode,
    OrgProfileNotice? notice,
    int? noticeSerial,
    AppUser? savedUser,
  }) => OrgProfileState(
    step: step ?? this.step,
    profile: profile ?? this.profile,
    isUploadingLogo: isUploadingLogo ?? this.isUploadingLogo,
    errorCode: errorCode ?? this.errorCode,
    notice: notice ?? this.notice,
    noticeSerial: noticeSerial ?? this.noticeSerial,
    savedUser: savedUser ?? this.savedUser,
  );
}
