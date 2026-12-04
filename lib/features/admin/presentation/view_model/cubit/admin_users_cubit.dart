import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_list_state.dart';

/// Loads every account and suspends or reactivates them.
class AdminUsersCubit extends Cubit<AdminListState<AppUser>> {
  AdminUsersCubit(this._repository) : super(const AdminListState());

  final AdminRepository _repository;
  int _noticeId = 0;

  Future<void> load() async {
    emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    try {
      final users = await _repository.users();
      if (isClosed) return;
      emit(state.copyWith(status: ListLoadStatus.loaded, items: users));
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

  Future<void> setStatus(AppUser user, AccountStatus status) async {
    if (state.isBusy(user.uid)) return;
    emit(state.copyWith(busyIds: {...state.busyIds, user.uid}));
    try {
      await _repository.setAccountStatus(user.uid, status);
      if (isClosed) return;
      emit(
        state.copyWith(
          items: [
            for (final item in state.items)
              item.uid == user.uid
                  ? item.copyWith(status: status.backendValue)
                  : item,
          ],
          busyIds: {...state.busyIds}..remove(user.uid),
          notice: AdminNotice(
            id: ++_noticeId,
            kind: status == AccountStatus.suspended
                ? AdminNoticeKind.userSuspended
                : AdminNoticeKind.userReactivated,
            subject: user.organizationNameAr ?? user.displayName,
          ),
        ),
      );
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            busyIds: {...state.busyIds}..remove(user.uid),
            notice: AdminNotice(
              id: ++_noticeId,
              kind: AdminNoticeKind.updateFailed,
              errorCode: failure.code,
            ),
          ),
        );
      }
    }
  }
}
