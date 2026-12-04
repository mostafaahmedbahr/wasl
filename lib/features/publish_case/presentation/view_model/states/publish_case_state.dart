import 'package:flutter/foundation.dart';

import 'package:wasl/features/publish_case/data/models/publish_case_models.dart';

enum PublishCaseStep { loading, ready, saving, failure }

/// What just happened, shown once as a toast.
enum PublishCaseNotice { published, updated, paused, resumed, failed }

@immutable
class PublishCaseState {
  const PublishCaseState({
    this.step = PublishCaseStep.loading,
    this.context,
    this.errorCode,
    this.notice,
    this.noticeSerial = 0,
  });

  final PublishCaseStep step;

  /// `null` until loaded.
  final PublishCaseContext? context;
  final String? errorCode;
  final PublishCaseNotice? notice;

  /// Grows with every notice so the same notice still shows twice.
  final int noticeSerial;

  bool get isSaving => step == PublishCaseStep.saving;

  PublishCaseState copyWith({
    PublishCaseStep? step,
    PublishCaseContext? context,
    String? errorCode,
    PublishCaseNotice? notice,
    int? noticeSerial,
  }) => PublishCaseState(
    step: step ?? this.step,
    context: context ?? this.context,
    errorCode: errorCode ?? this.errorCode,
    notice: notice ?? this.notice,
    noticeSerial: noticeSerial ?? this.noticeSerial,
  );
}
