import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/staff/data/models/new_staff_member.dart';
import 'package:wasl/features/staff/data/repos/staff_repository.dart';
import 'package:wasl/features/staff/presentation/view_model/states/add_staff_state.dart';

/// Opens one staff account with the role picked on the form.
class AddStaffCubit extends Cubit<AddStaffState> {
  AddStaffCubit(this._repository) : super(const AddStaffState());

  final StaffRepository _repository;

  void pickRole(OrgRole role) {
    if (!state.isSaving) emit(state.copyWith(role: role));
  }

  Future<void> submit({
    required String displayName,
    required String email,
    required String password,
  }) async {
    if (state.isSaving || state.status == AddStaffStatus.saved) return;
    final member = NewStaffMember(
      displayName: displayName,
      email: email,
      password: password,
      role: state.role,
    );
    if (!member.isValid) return;
    emit(state.copyWith(status: AddStaffStatus.saving));
    try {
      final created = await _repository.add(member);
      if (!isClosed) {
        emit(state.copyWith(status: AddStaffStatus.saved, created: created));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: AddStaffStatus.failure,
            errorCode: failure.code,
          ),
        );
      }
    }
  }
}
