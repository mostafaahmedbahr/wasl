import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/edit_case_state.dart';

/// Edits a stored case with the registration form's stages (HH-7). The form
/// starts filled from [original]; saving writes only the editable fields.
class EditCaseCubit extends Cubit<EditCaseState> {
  EditCaseCubit(this._repository, this.original)
    : form = AddCaseFormData()..fill(original),
      super(const EditCaseState());

  final AddNewCaseRepository _repository;
  final HouseholdCase original;
  final AddCaseFormData form;

  /// Call after any direct change to [form] (dropdowns, switches, lists).
  void changed() => emit(state.changed());

  Future<void> save() async {
    if (state.isSaving) return;
    emit(state.saving());
    try {
      await _repository.updateCase(
        original,
        form.toDraft(documents: original.documents),
      );
      if (!isClosed) emit(state.withNotice(EditCaseNotice.saved));
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(state.withNotice(EditCaseNotice.failed, code: failure.code));
      }
    }
  }

  @override
  Future<void> close() {
    form.dispose();
    return super.close();
  }
}
