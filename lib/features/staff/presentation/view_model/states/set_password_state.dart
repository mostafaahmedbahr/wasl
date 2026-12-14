import 'package:flutter/foundation.dart';

enum SetPasswordStatus { editing, saving, saved, failure }

@immutable
class SetPasswordState {
  const SetPasswordState({
    this.status = SetPasswordStatus.editing,
    this.errorCode,
  });

  final SetPasswordStatus status;
  final String? errorCode;

  bool get isSaving => status == SetPasswordStatus.saving;
}
