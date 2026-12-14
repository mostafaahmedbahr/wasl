import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/staff/data/repos/staff_repository.dart';
import 'package:wasl/features/staff/presentation/view_model/states/staff_state.dart';

/// The charity's staff list: load, change a role, turn access off or on.
class StaffCubit extends Cubit<StaffState> {
  StaffCubit(this._repository) : super(const StaffState());

  final StaffRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: ListLoadStatus.loading));
    try {
      final members = await _repository.members();
      if (!isClosed) {
        emit(state.copyWith(status: ListLoadStatus.loaded, members: members));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ListLoadStatus.failure,
            errorCode: failure.code,
          ),
        );
      }
    }
  }

  /// Puts a member just added at the top of the list.
  void added(OrgMembership member) {
    emit(
      state.copyWith(
        status: ListLoadStatus.loaded,
        members: [
          member,
          for (final item in state.members)
            if (item.uid != member.uid) item,
        ],
      ),
    );
  }

  Future<void> changeRole(OrgMembership member, OrgRole role) {
    if (role == member.role) return Future.value();
    return _change(member, () => _repository.changeRole(member, role));
  }

  Future<void> setActive(OrgMembership member, {required bool active}) =>
      _change(member, () => _repository.setActive(member, active: active));

  Future<void> _change(
    OrgMembership member,
    Future<OrgMembership> Function() action,
  ) async {
    if (state.isBusy(member.uid)) return;
    emit(state.copyWith(busyIds: {...state.busyIds, member.uid}));
    try {
      final updated = await action();
      if (isClosed) return;
      emit(
        state.copyWith(
          members: [
            for (final item in state.members)
              item.uid == updated.uid ? updated : item,
          ],
          busyIds: {...state.busyIds}..remove(member.uid),
          clearActionError: true,
          actionSerial: state.actionSerial + 1,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          busyIds: {...state.busyIds}..remove(member.uid),
          actionErrorCode: failure.code,
          actionSerial: state.actionSerial + 1,
        ),
      );
    }
  }
}
