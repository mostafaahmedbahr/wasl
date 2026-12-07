import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/lang/case_manage_strings.dart';
import 'package:wasl/core/notifications/data/services/case_completion_push.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';
import 'package:wasl/features/case_details/presentation/view_model/cubit/case_details_cubit.dart';
import 'package:wasl/features/case_details/presentation/view_model/states/case_details_state.dart';
import 'package:wasl/features/case_details/presentation/widgets/case_details_header.dart';
import 'package:wasl/features/case_details/presentation/views/case_document_view.dart';
import 'package:wasl/features/case_details/presentation/widgets/case_details_sections.dart';
import 'package:wasl/features/case_details/presentation/widgets/case_manage_actions.dart';
import 'package:wasl/features/case_details/presentation/widgets/case_status_sheet.dart';
import 'package:wasl/features/add_new_case/presentation/views/edit_case_view.dart';
import 'package:wasl/features/aid_records/presentation/widgets/aid_records_section.dart';
import 'package:wasl/features/publish_case/presentation/views/publish_case_view.dart';

/// One household case. The owning charity ([canManage]) also edits it,
/// moves its status, publishes it and records the aid delivered (docs v1.6);
/// the app admin only reads it.
class CaseDetailsView extends StatelessWidget {
  const CaseDetailsView({
    required this.caseId,
    this.initial,
    this.repository,
    this.canManage = false,
    super.key,
  });

  final String caseId;

  /// Shown at once while the case is read again (the list already has it).
  final HouseholdCase? initial;

  /// Optional injection for tests; the app provides the Firestore adapter.
  final CaseDetailsRepository? repository;

  /// Shows the owner's actions: edit, status, publish and the aid record.
  /// The charity that owns the case only (the app admin cannot).
  final bool canManage;

  static Route<void> route({
    required String caseId,
    HouseholdCase? initial,
    CaseDetailsRepository? repository,
    bool canManage = false,
  }) {
    return MaterialPageRoute<void>(
      builder: (_) => CaseDetailsView(
        caseId: caseId,
        initial: initial,
        repository: repository,
        canManage: canManage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CaseDetailsCubit(
        repository ?? sl<CaseDetailsRepository>(),
        caseId,
        initial: initial,
        withSummary: canManage,
        completionPush: canManage ? sl<CaseCompletionPush>() : null,
      )..load(),
      child: _CaseDetailsScreen(canManage: canManage),
    );
  }
}

class _CaseDetailsScreen extends StatelessWidget {
  const _CaseDetailsScreen({required this.canManage});

  final bool canManage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocListener<CaseDetailsCubit, CaseDetailsState>(
        listenWhen: (previous, current) =>
            current.notice != null &&
            previous.noticeSerial != current.noticeSerial,
        listener: _onNotice,
        child: BlocConsumer<CaseDetailsCubit, CaseDetailsState>(
          // A failed refresh over a case already on screen is only a toast.
          listenWhen: (previous, current) =>
              current.errorCode != null &&
              current.hasCase &&
              previous.errorCode != current.errorCode,
          listener: (context, state) => AppToast.error(
            context,
            message: context.stringsNow.casesError(state.errorCode),
          ),
          builder: (context, state) {
            final cubit = context.read<CaseDetailsCubit>();
            final item = state.householdCase;
            if (item == null) {
              return Column(
                children: [
                  CaseDetailsHeader(
                    householdCase: null,
                    onRefresh: state.isLoading ? null : cubit.load,
                  ),
                  Expanded(
                    child: state.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          )
                        : _LoadError(
                            message: context.strings.casesError(
                              state.errorCode,
                            ),
                            onRetry: cubit.load,
                          ),
                  ),
                ],
              );
            }

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: cubit.load,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: CaseDetailsHeader(
                      householdCase: item,
                      onRefresh: state.isLoading ? null : cubit.load,
                      isRefreshing: state.isLoading,
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(14.r, 14.r, 14.r, 28.r),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (canManage) ...[
                            CaseManageActions(
                              householdCase: item,
                              summary: state.summary,
                              isSaving: state.isSaving,
                              onEdit: () => _edit(context, item),
                              onChangeStatus: () =>
                                  _changeStatus(context, item),
                              onPublish: () => _publish(context, item),
                              onMarkDelivered: () => _markDelivered(context),
                            ),
                            SizedBox(height: 14.r),
                          ],
                          CaseDetailsSections(householdCase: item),
                          if (canManage) ...[
                            SizedBox(height: 14.r),
                            AidRecordsSection(
                              key: ValueKey(
                                'aid-${item.id}-${item.status.name}',
                              ),
                              householdCase: item,
                              onOpenProof: (title, url) =>
                                  Navigator.of(context).push(
                                    CaseDocumentView.route(
                                      title: title,
                                      url: url,
                                    ),
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

void _onNotice(BuildContext context, CaseDetailsState state) {
  final strings = context.stringsNow;
  switch (state.notice!) {
    case CaseDetailsNotice.statusChanged:
      AppToast.show(
        context,
        message: strings.caseStatusChangedToast(
          state.changedTo!.label(strings.isArabic),
        ),
      );
    case CaseDetailsNotice.actionFailed:
      AppToast.error(
        context,
        message: strings.caseManageError(state.noticeCode),
      );
  }
}

Future<void> _edit(BuildContext context, HouseholdCase item) async {
  final cubit = context.read<CaseDetailsCubit>();
  final saved = await Navigator.of(context).push(EditCaseView.route(item));
  if (saved ?? false) await cubit.load();
}

Future<void> _changeStatus(BuildContext context, HouseholdCase item) async {
  final cubit = context.read<CaseDetailsCubit>();
  final choice = await askCaseStatus(context, item.status);
  if (choice == null) return;
  await cubit.changeStatus(choice.status, reason: choice.reason);
}

Future<void> _markDelivered(BuildContext context) async {
  final cubit = context.read<CaseDetailsCubit>();
  final choice = await confirmCaseStatus(context, CaseStatus.completed);
  if (choice == null) return;
  await cubit.changeStatus(choice.status, reason: choice.reason);
}

Future<void> _publish(BuildContext context, HouseholdCase item) async {
  final cubit = context.read<CaseDetailsCubit>();
  await Navigator.of(context).push(PublishCaseView.route(item));
  await cubit.load();
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 44.r,
              color: AppColors.muted,
            ),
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
            SizedBox(height: 14.r),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.strings.retry),
            ),
          ],
        ),
      ),
    );
  }
}
