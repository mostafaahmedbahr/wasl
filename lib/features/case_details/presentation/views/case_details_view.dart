import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/lang/public_cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';
import 'package:wasl/features/case_details/presentation/view_model/cubit/case_details_cubit.dart';
import 'package:wasl/features/case_details/presentation/view_model/states/case_details_state.dart';
import 'package:wasl/features/case_details/presentation/widgets/case_details_header.dart';
import 'package:wasl/features/case_details/presentation/widgets/case_details_sections.dart';
import 'package:wasl/features/publish_case/presentation/views/publish_case_view.dart';

/// Read-only view of one household case (editing is not allowed yet: the
/// rules refuse every update).
class CaseDetailsView extends StatelessWidget {
  const CaseDetailsView({
    required this.caseId,
    this.initial,
    this.repository,
    this.canPublish = false,
    super.key,
  });

  final String caseId;

  /// Shown at once while the case is read again (the list already has it).
  final HouseholdCase? initial;

  /// Optional injection for tests; the app provides the Firestore adapter.
  final CaseDetailsRepository? repository;

  /// Shows «النشر للمتبرعين»: the charity that owns the case only (the app
  /// admin cannot publish).
  final bool canPublish;

  static Route<void> route({
    required String caseId,
    HouseholdCase? initial,
    CaseDetailsRepository? repository,
    bool canPublish = false,
  }) {
    return MaterialPageRoute<void>(
      builder: (_) => CaseDetailsView(
        caseId: caseId,
        initial: initial,
        repository: repository,
        canPublish: canPublish,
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
      )..load(),
      child: _CaseDetailsScreen(canPublish: canPublish),
    );
  }
}

class _CaseDetailsScreen extends StatelessWidget {
  const _CaseDetailsScreen({required this.canPublish});

  final bool canPublish;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<CaseDetailsCubit, CaseDetailsState>(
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
                          message: context.strings.casesError(state.errorCode),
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
                        if (canPublish) ...[
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              foregroundColor: AppColors.onAccent,
                              padding: EdgeInsets.symmetric(vertical: 12.r),
                            ),
                            onPressed: () => Navigator.of(
                              context,
                            ).push(PublishCaseView.route(item)),
                            icon: const Icon(Icons.campaign_rounded),
                            label: Text(context.strings.publishAction),
                          ),
                          SizedBox(height: 14.r),
                        ],
                        CaseDetailsSections(householdCase: item),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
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
