import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/features/add_new_case/presentation/view_model/states/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/add_case_form_state.dart';

/// Owns the add-case form data and notifies the wizard about every change.
///
/// The form keeps its text controllers (which must stay mutable for
/// `TextField`s); this cubit is the single place that mutates the rest and
/// emits a new [AddCaseFormState] so widgets rebuild without `setState`.
class AddCaseFormCubit extends Cubit<AddCaseFormState> {
  AddCaseFormCubit({String employeeName = ''})
    : form = AddCaseFormData(employeeName: employeeName),
      super(const AddCaseFormState());

  final AddCaseFormData form;

  /// Call after any direct change to [form] (dropdowns, switches, lists).
  void changed() => emit(state.copyWith(revision: state.revision + 1));

  void updateNationalId(String value) {
    form.updateNationalId(value);
    changed();
  }

  void setDateOfBirth(DateTime? value) {
    form.setDateOfBirth(value);
    changed();
  }

  void setImage(CaseImageSlot slot, XFile? file) {
    form.setImage(slot, file);
    changed();
  }

  /// Returns false when a picker is already open.
  bool startPickingImage() {
    if (state.isPickingImage) return false;
    emit(state.copyWith(isPickingImage: true));
    return true;
  }

  void finishPickingImage() {
    if (isClosed) return;
    emit(state.copyWith(isPickingImage: false));
  }

  void reset() {
    form.reset();
    emit(
      AddCaseFormState(
        revision: state.revision + 1,
        generation: state.generation + 1,
      ),
    );
  }

  @override
  Future<void> close() {
    form.dispose();
    return super.close();
  }
}
