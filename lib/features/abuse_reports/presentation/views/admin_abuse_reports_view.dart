import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/abuse_reports_strings.dart';
import 'package:wasl/core/lang/admin_strings.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_filter_chips.dart';
import 'package:wasl/core/widgets/app_list_page.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';
import 'package:wasl/features/abuse_reports/data/repos/abuse_reports_repository.dart';
import 'package:wasl/features/abuse_reports/presentation/view_model/cubit/admin_abuse_reports_cubit.dart';
import 'package:wasl/features/abuse_reports/presentation/view_model/states/admin_abuse_reports_state.dart';
import 'package:wasl/features/abuse_reports/presentation/widgets/abuse_report_card.dart';
import 'package:wasl/features/abuse_reports/presentation/widgets/abuse_report_decision_sheet.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/admin/presentation/widgets/admin_parts.dart';
import 'package:wasl/features/case_details/presentation/views/case_details_view.dart';

/// App admin: donor reports about cases and charities (docs v1.11).
class AdminAbuseReportsView extends StatelessWidget {
  const AdminAbuseReportsView({
    this.repository,
    this.adminRepository,
    super.key,
  });

  /// Optional injections for tests; the app resolves from `sl`.
  final AbuseReportsRepository? repository;
  final AdminRepository? adminRepository;

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const AdminAbuseReportsView());

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminAbuseReportsCubit(
        repository ?? sl<AbuseReportsRepository>(),
        adminRepository ?? sl<AdminRepository>(),
      )..load(),
      child: const _AdminAbuseReportsScreen(),
    );
  }
}

class _AdminAbuseReportsScreen extends StatefulWidget {
  const _AdminAbuseReportsScreen();

  @override
  State<_AdminAbuseReportsScreen> createState() =>
      _AdminAbuseReportsScreenState();
}

/// Stateful only for the selected status tab.
class _AdminAbuseReportsScreenState extends State<_AdminAbuseReportsScreen> {
  AbuseReportStatus _filter = AbuseReportStatus.open;

  Future<void> _decide(AbuseReport report, AbuseReportStatus decision) async {
    final note = await askAbuseReportNote(context, decision);
    if (note == null || !mounted) return;
    await context.read<AdminAbuseReportsCubit>().decide(report, decision, note);
  }

  Future<void> _suspend(AbuseReport report) async {
    final strings = context.stringsNow;
    final confirmed = await confirmAdminAction(
      context,
      title: strings.adminSuspendConfirmTitle,
      body: strings.reportSuspendBody(report.orgName),
      confirmLabel: strings.adminSuspend,
    );
    if (!confirmed || !mounted) return;
    await context.read<AdminAbuseReportsCubit>().suspendCharity(report);
  }

  void _showNotice(BuildContext context, AbuseReportNotice notice) {
    final strings = context.stringsNow;
    switch (notice.kind) {
      case AbuseReportNoticeKind.resolved:
        AppToast.show(
          context,
          message: strings.reportResolvedToast(notice.subject),
        );
      case AbuseReportNoticeKind.dismissed:
        AppToast.show(
          context,
          message: strings.reportDismissedToast(notice.subject),
        );
      case AbuseReportNoticeKind.charitySuspended:
        AppToast.show(
          context,
          message: strings.adminUserSuspendedToast(notice.subject),
        );
      case AbuseReportNoticeKind.failed:
        AppToast.error(context, message: _errorText(strings, notice.errorCode));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocConsumer<AdminAbuseReportsCubit, AdminAbuseReportsState>(
      listenWhen: (previous, current) =>
          current.notice != null && previous.notice?.id != current.notice?.id,
      listener: (context, state) => _showNotice(context, state.notice!),
      builder: (context, state) {
        final cubit = context.read<AdminAbuseReportsCubit>();
        final visible = state.items
            .where((report) => report.status == _filter)
            .toList(growable: false);

        return Scaffold(
          backgroundColor: AppColors.background,
          body: AppListPage(
            leading: const BackButton(color: Colors.white),
            title: strings.reportsAdminTitle,
            subtitle: strings.reportsAdminSubtitle,
            icon: Icons.flag_rounded,
            status: state.status,
            errorMessage: strings.reportError(state.errorCode),
            onRefresh: cubit.load,
            emptyMessage: strings.reportsEmpty,
            controls: [
              AppFilterChips<AbuseReportStatus>(
                options: AbuseReportStatus.values,
                selected: _filter,
                labelOf: (status) =>
                    '${strings.reportStatusLabel(status)} '
                    '(${state.countOf(status)})',
                onSelected: (status) => setState(() => _filter = status),
              ),
            ],
            itemCount: visible.length,
            itemBuilder: (context, index) {
              final report = visible[index];
              return AbuseReportCard(
                report: report,
                busy: state.isBusy(report.id),
                charitySuspended: state.suspendedOrgIds.contains(report.orgId),
                onOpenCase: () => Navigator.of(
                  context,
                ).push(CaseDetailsView.route(caseId: report.caseId)),
                onSuspendCharity: () => _suspend(report),
                onDecide: (decision) => _decide(report, decision),
              );
            },
          ),
        );
      },
    );
  }
}

/// Suspending goes through the admin repository, whose codes start with
/// `admin_`; everything else is a report code.
String _errorText(AppStrings strings, String? code) =>
    code != null && code.startsWith('admin_')
    ? strings.adminError(code)
    : strings.reportError(code);
