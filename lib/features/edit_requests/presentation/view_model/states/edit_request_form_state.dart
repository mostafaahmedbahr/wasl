import 'package:flutter/foundation.dart';

enum EditRequestFormStatus { editing, sending, sent, failure }

@immutable
class EditRequestFormState {
  const EditRequestFormState({
    this.status = EditRequestFormStatus.editing,
    this.errorCode,
  });

  final EditRequestFormStatus status;
  final String? errorCode;

  bool get isSending => status == EditRequestFormStatus.sending;
}
