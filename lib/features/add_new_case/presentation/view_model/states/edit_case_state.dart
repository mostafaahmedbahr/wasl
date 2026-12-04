import 'package:flutter/foundation.dart';

/// A one-off result of saving, shown as a toast.
enum EditCaseNotice { saved, failed }

/// The edit-case screen. The field values live in the cubit's form data;
/// [revision] grows after every change so the form rebuilds.
@immutable
class EditCaseState {
  const EditCaseState({
    this.revision = 0,
    this.isSaving = false,
    this.notice,
    this.noticeSerial = 0,
    this.errorCode,
  });

  final int revision;
  final bool isSaving;
  final EditCaseNotice? notice;
  final int noticeSerial;

  /// Why saving failed (see `caseManageError`).
  final String? errorCode;

  EditCaseState changed() => EditCaseState(
    revision: revision + 1,
    isSaving: isSaving,
    noticeSerial: noticeSerial,
  );

  EditCaseState saving() => EditCaseState(
    revision: revision,
    isSaving: true,
    noticeSerial: noticeSerial,
  );

  EditCaseState withNotice(EditCaseNotice value, {String? code}) =>
      EditCaseState(
        revision: revision,
        notice: value,
        noticeSerial: noticeSerial + 1,
        errorCode: code,
      );
}
