import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/edit_requests/presentation/view_model/states/edit_request_form_state.dart';

/// Sends one edit request built from [draft] plus the typed note and reason.
class EditRequestFormCubit extends Cubit<EditRequestFormState> {
  EditRequestFormCubit(this._repository, this.draft)
    : super(const EditRequestFormState());

  final EditRequestsRepository _repository;
  final EditRequestDraft draft;

  Future<void> submit({required String note, required String reason}) async {
    if (state.isSending || state.status == EditRequestFormStatus.sent) return;
    emit(const EditRequestFormState(status: EditRequestFormStatus.sending));
    try {
      await _repository.submit(draft.withText(note: note, reason: reason));
      if (!isClosed) {
        emit(const EditRequestFormState(status: EditRequestFormStatus.sent));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          EditRequestFormState(
            status: EditRequestFormStatus.failure,
            errorCode: failure.code,
          ),
        );
      }
    }
  }
}
