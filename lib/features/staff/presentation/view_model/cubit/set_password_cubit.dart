import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/features/staff/data/repos/staff_password_repository.dart';
import 'package:wasl/features/staff/presentation/view_model/states/set_password_state.dart';

/// Replaces the temporary password the charity gave a staff member.
class SetPasswordCubit extends Cubit<SetPasswordState> {
  SetPasswordCubit(this._repository) : super(const SetPasswordState());

  final StaffPasswordRepository _repository;

  Future<void> save(String password) async {
    if (state.isSaving || state.status == SetPasswordStatus.saved) return;
    if (!isStrongPassword(password)) return;
    emit(const SetPasswordState(status: SetPasswordStatus.saving));
    try {
      await _repository.setOwnPassword(password);
      if (!isClosed) {
        emit(const SetPasswordState(status: SetPasswordStatus.saved));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          SetPasswordState(
            status: SetPasswordStatus.failure,
            errorCode: failure.code,
          ),
        );
      }
    }
  }
}
