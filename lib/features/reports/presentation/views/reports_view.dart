import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/services/org_cases_store.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/lang/reports_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/reports/data/repos/report_export_repository.dart';
import 'package:wasl/features/reports/presentation/view_model/cubit/reports_cubit.dart';
import 'package:wasl/features/reports/presentation/view_model/states/reports_state.dart';
import 'package:wasl/features/reports/presentation/widgets/report_header.dart';
import 'package:wasl/features/reports/presentation/widgets/report_sections.dart';

/// Charity reports tab: aggregated figures over the charity's own cases
/// for a chosen period. Nothing on it identifies a family.
class ReportsView extends StatelessWidget {
  const ReportsView({this.store, this.exporter, this.clock, super.key});

  /// Optional injections for tests; the app resolves from `sl`.
  final OrgCasesStore? store;
  final ReportExportRepository? exporter;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReportsCubit(
        store ?? sl<OrgCasesStore>(),
        exporter: exporter ?? sl<ReportExportRepository>(),
        clock: clock,
      )..load(),
      child: const _ReportsScreen(),
    );
  }
}

class _ReportsScreen extends StatelessWidget {
  const _ReportsScreen();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReportsCubit, ReportsState>(
      listenWhen: (previous, current) =>
          current.exportSerial != previous.exportSerial,
      listener: (context, state) {
        final strings = context.stringsNow;
        if (state.exportNotice == ReportsExportNotice.failed) {
          AppToast.error(context, message: strings.reportsExportFailed);
        }
      },
      builder: (context, state) {
        final cubit = context.read<ReportsCubit>();
        final strings = context.strings;
        final report = state.report;

        final Widget body;
        if (state.status == ListLoadStatus.loading && report == null) {
          body = const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        } else if (state.status == ListLoadStatus.failure) {
          body = SliverFillRemaining(
            hasScrollBody: false,
            child: _Message(
              icon: Icons.cloud_off_rounded,
              message: strings.casesError(state.errorCode),
              action: FilledButton.icon(
                onPressed: cubit.load,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(strings.retry),
              ),
            ),
          );
        } else if (state.cases.isEmpty) {
          body = SliverFillRemaining(
            hasScrollBody: false,
            child: _Message(
              icon: Icons.insights_rounded,
              message: strings.reportsNoCasesYet,
            ),
          );
        } else {
          body = SliverPadding(
            padding: EdgeInsets.fromLTRB(14.r, 14.r, 14.r, 28.r),
            sliver: SliverList.list(
              children: [
                if (state.truncated) ...[
                  _Note(text: strings.reportsTruncated(state.cases.length)),
                  SizedBox(height: 12.r),
                ],
                ReportSections(report: report!),
              ],
            ),
          );
        }

        return ColoredBox(
          color: AppColors.background,
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: cubit.refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: ReportHeader(
                    period: state.period,
                    onPeriodChanged: cubit.selectPeriod,
                    onRefresh: state.status == ListLoadStatus.loading
                        ? null
                        : cubit.refresh,
                    onExport: report == null || state.cases.isEmpty
                        ? null
                        : () => cubit.export(context.stringsNow),
                    isExporting: state.isExporting,
                    report: state.cases.isEmpty ? null : report,
                  ),
                ),
                body,
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.warning,
            size: 18.r,
          ),
          SizedBox(width: 8.r),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.text, fontSize: 12.sp),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44.r, color: AppColors.muted),
            SizedBox(height: 10.r),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 13.sp,
                height: 1.5,
              ),
            ),
            if (action != null) ...[SizedBox(height: 14.r), action!],
          ],
        ),
      ),
    );
  }
}
