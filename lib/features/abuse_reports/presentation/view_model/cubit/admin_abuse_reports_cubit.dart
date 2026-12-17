import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';
import 'package:wasl/features/abuse_reports/data/repos/abuse_reports_repository.dart';
import 'package:wasl/features/abuse_reports/presentation/view_model/states/admin_abuse_reports_state.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';

/// App admin: lists donor reports, decides them (REP-5), and suspends a
/// reported charity through the same write as the Users tab.
class AdminAbuseReportsCubit extends Cubit<AdminAbuseReportsState> {
  AdminAbuseReportsCubit(this._reports, this._admin)
    : super(const AdminAbuseReportsState());

  final AbuseReportsRepository _reports;
  final AdminRepository _admin;
  int _noticeId = 0;

  Future<void> load() async {
    emit(state.copyWith(status: ListLoadStatus.loading, clearError: true));
    try {
      final items = await _reports.latest();
      if (!isClosed) {
        emit(state.copyWith(status: ListLoadStatus.loaded, items: items));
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

  Future<void> decide(
    AbuseReport report,
    AbuseReportStatus decision,
    String note,
  ) async {
    if (state.isBusy(report.id) || decision.isOpen) return;
    _setBusy(report.id, true);
    try {
      await _reports.decide(report.id, decision, note);
      if (isClosed) return;
      emit(
        state.copyWith(
          items: [
            for (final item in state.items)
              item.id == report.id ? item.decided(decision, note.trim()) : item,
          ],
          notice: _notice(
            decision == AbuseReportStatus.resolved
                ? AbuseReportNoticeKind.resolved
                : AbuseReportNoticeKind.dismissed,
            subject: report.caseTitle,
          ),
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          notice: _notice(
            AbuseReportNoticeKind.failed,
            errorCode: failure.code,
          ),
        ),
      );
      // Decided elsewhere: show the real status.
      if (failure.code == 'already_decided') await load();
    } finally {
      if (!isClosed) _setBusy(report.id, false);
    }
  }

  Future<void> suspendCharity(AbuseReport report) async {
    if (state.isBusy(report.id)) return;
    _setBusy(report.id, true);
    try {
      await _admin.setAccountStatus(report.orgId, AccountStatus.suspended);
      if (isClosed) return;
      emit(
        state.copyWith(
          suspendedOrgIds: {...state.suspendedOrgIds, report.orgId},
          notice: _notice(
            AbuseReportNoticeKind.charitySuspended,
            subject: report.orgName,
          ),
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          notice: _notice(
            AbuseReportNoticeKind.failed,
            errorCode: failure.code,
          ),
        ),
      );
    } finally {
      if (!isClosed) _setBusy(report.id, false);
    }
  }

  void _setBusy(String id, bool busy) {
    final ids = {...state.busyIds};
    busy ? ids.add(id) : ids.remove(id);
    emit(state.copyWith(busyIds: ids));
  }

  AbuseReportNotice _notice(
    AbuseReportNoticeKind kind, {
    String subject = '',
    String? errorCode,
  }) => AbuseReportNotice(
    id: ++_noticeId,
    kind: kind,
    subject: subject,
    errorCode: errorCode,
  );
}
