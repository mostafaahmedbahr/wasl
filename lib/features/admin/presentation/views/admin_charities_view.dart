import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/admin_strings.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/admin/presentation/view_model/cubit/admin_charities_cubit.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_list_state.dart';
import 'package:wasl/core/widgets/app_card.dart';
import 'package:wasl/core/widgets/app_filter_chips.dart';
import 'package:wasl/core/widgets/app_list_page.dart';
import 'package:wasl/features/admin/presentation/widgets/admin_parts.dart';

/// App admin: review registered charities and approve or reject them.
class AdminCharitiesView extends StatelessWidget {
  const AdminCharitiesView({this.repository, super.key});

  /// Optional injection for tests; the app provides the Firestore adapter.
  final AdminRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AdminCharitiesCubit(repository ?? sl<AdminRepository>())..load(),
      child: const _AdminCharitiesScreen(),
    );
  }
}

class _AdminCharitiesScreen extends StatefulWidget {
  const _AdminCharitiesScreen();

  @override
  State<_AdminCharitiesScreen> createState() => _AdminCharitiesScreenState();
}

/// Stateful only for the selected filter tab.
class _AdminCharitiesScreenState extends State<_AdminCharitiesScreen> {
  CharityReviewStatus _filter = CharityReviewStatus.pending;

  Future<void> _reject(AppUser charity) async {
    final strings = context.stringsNow;
    final confirmed = await confirmAdminAction(
      context,
      title: strings.adminRejectConfirmTitle,
      body: strings.adminRejectConfirmBody(_nameOf(charity)),
      confirmLabel: strings.adminReject,
    );
    if (!confirmed || !mounted) return;
    await context.read<AdminCharitiesCubit>().setStatus(
      charity,
      CharityReviewStatus.rejected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocConsumer<AdminCharitiesCubit, AdminListState<AppUser>>(
      listenWhen: (previous, current) =>
          current.notice != null && previous.notice?.id != current.notice?.id,
      listener: (context, state) => showAdminNotice(context, state.notice!),
      builder: (context, state) {
        int countOf(CharityReviewStatus status) =>
            state.items.where((item) => _statusOf(item) == status).length;
        final visible = state.items
            .where((item) => _statusOf(item) == _filter)
            .toList(growable: false);
        final cubit = context.read<AdminCharitiesCubit>();

        return AppListPage(
          title: strings.adminCharitiesTitle,
          subtitle: strings.adminCharitiesSubtitle,
          icon: Icons.apartment_rounded,
          status: state.status,
          errorMessage: strings.adminError(state.errorCode),
          onRefresh: cubit.load,
          emptyMessage: strings.adminNoCharities,
          controls: [
            AppFilterChips<CharityReviewStatus>(
              options: CharityReviewStatus.values,
              selected: _filter,
              labelOf: (status) =>
                  '${_label(strings, status)} (${countOf(status)})',
              onSelected: (status) => setState(() => _filter = status),
            ),
          ],
          itemCount: visible.length,
          itemBuilder: (context, index) {
            final charity = visible[index];
            return _CharityTile(
              charity: charity,
              status: _statusOf(charity),
              busy: state.isBusy(charity.uid),
              onApprove: () =>
                  cubit.setStatus(charity, CharityReviewStatus.approved),
              onReject: () => _reject(charity),
            );
          },
        );
      },
    );
  }
}

CharityReviewStatus _statusOf(AppUser charity) =>
    CharityReviewStatus.fromBackend(charity.organizationStatus);

String _nameOf(AppUser charity) =>
    charity.organizationNameAr ?? charity.displayName;

String _label(AppStrings strings, CharityReviewStatus status) =>
    switch (status) {
      CharityReviewStatus.pending => strings.adminCharityPending,
      CharityReviewStatus.approved => strings.adminCharityApproved,
      CharityReviewStatus.rejected => strings.adminCharityRejected,
    };

class _CharityTile extends StatelessWidget {
  const _CharityTile({
    required this.charity,
    required this.status,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final AppUser charity;
  final CharityReviewStatus status;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final governorate = RegistrationCatalog.governorateLabel(
      charity.governorate,
      strings.isArabic,
    );
    final color = switch (status) {
      CharityReviewStatus.pending => AdminColors.pending,
      CharityReviewStatus.approved => AdminColors.approved,
      CharityReviewStatus.rejected => AdminColors.rejected,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20.r,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Icon(
                  Icons.apartment_rounded,
                  color: AppColors.primary,
                  size: 20.r,
                ),
              ),
              SizedBox(width: 10.r),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _nameOf(charity),
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if ((charity.organizationNameEn ?? '').isNotEmpty)
                      Text(
                        charity.organizationNameEn!,
                        style: appMetaTextStyle(),
                      ),
                    SizedBox(height: 4.r),
                    Text(charity.email, style: appMetaTextStyle()),
                    if (governorate.isNotEmpty)
                      Text(governorate, style: appMetaTextStyle()),
                    if ((charity.organizationAddress ?? '').isNotEmpty)
                      Text(
                        charity.organizationAddress!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: appMetaTextStyle(),
                      ),
                  ],
                ),
              ),
              AppBadge(label: _label(strings, status), color: color),
            ],
          ),
          SizedBox(height: 12.r),
          if (busy)
            const Center(
              child: SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            )
          else
            Row(
              children: [
                if (status != CharityReviewStatus.approved)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onApprove,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      icon: const Icon(Icons.verified_rounded),
                      label: Text(strings.adminApprove),
                    ),
                  ),
                if (status == CharityReviewStatus.pending)
                  SizedBox(width: 10.r),
                if (status != CharityReviewStatus.rejected)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: BorderSide(
                          color: AppColors.error.withValues(alpha: 0.5),
                        ),
                      ),
                      icon: const Icon(Icons.block_rounded),
                      label: Text(strings.adminReject),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
