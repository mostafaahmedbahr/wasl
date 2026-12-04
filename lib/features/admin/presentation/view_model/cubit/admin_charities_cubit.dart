import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_list_state.dart';

/// Loads charity accounts and approves or rejects them.
class AdminCharitiesCubit extends Cubit<AdminListState<AppUser>> {
  AdminCharitiesCubit(this._repository) : super(const AdminListState());

  final AdminRepository _repository;
  int _noticeId = 0;

  Future<void> load() async {
    emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    try {
      final charities = await _repository.charities();
      if (isClosed) return;
      emit(state.copyWith(status: ListLoadStatus.loaded, items: charities));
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

  Future<void> setStatus(AppUser charity, CharityReviewStatus status) async {
    if (state.isBusy(charity.uid)) return;
    emit(state.copyWith(busyIds: {...state.busyIds, charity.uid}));
    final name = charity.organizationNameAr ?? charity.displayName;
    try {
      await _repository.setCharityStatus(charity.uid, status);
      if (isClosed) return;
      emit(
        state.copyWith(
          items: [
            for (final item in state.items)
              item.uid == charity.uid
                  ? item.copyWith(organizationStatus: status.backendValue)
                  : item,
          ],
          busyIds: {...state.busyIds}..remove(charity.uid),
          notice: AdminNotice(
            id: ++_noticeId,
            kind: status == CharityReviewStatus.rejected
                ? AdminNoticeKind.charityRejected
                : AdminNoticeKind.charityApproved,
            subject: name,
          ),
        ),
      );
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            busyIds: {...state.busyIds}..remove(charity.uid),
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
