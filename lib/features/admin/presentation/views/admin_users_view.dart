import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/admin_strings.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/admin/presentation/view_model/cubit/admin_users_cubit.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_list_state.dart';
import 'package:wasl/core/widgets/app_card.dart';
import 'package:wasl/core/widgets/app_filter_chips.dart';
import 'package:wasl/core/widgets/app_list_page.dart';
import 'package:wasl/features/admin/presentation/widgets/admin_parts.dart';

enum AdminUserFilter { all, donors, charities, suspended }

/// App admin: every account, with suspend and reactivate.
class AdminUsersView extends StatelessWidget {
  const AdminUsersView({required this.currentUid, this.repository, super.key});

  /// The signed-in admin; their own row has no actions.
  final String currentUid;

  /// Optional injection for tests; the app provides the Firestore adapter.
  final AdminRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AdminUsersCubit(repository ?? sl<AdminRepository>())..load(),
      child: _AdminUsersScreen(currentUid: currentUid),
    );
  }
}

class _AdminUsersScreen extends StatefulWidget {
  const _AdminUsersScreen({required this.currentUid});

  final String currentUid;

  @override
  State<_AdminUsersScreen> createState() => _AdminUsersScreenState();
}

/// Stateful only for the filter tab and the search controller.
class _AdminUsersScreenState extends State<_AdminUsersScreen> {
  final TextEditingController _search = TextEditingController();
  AdminUserFilter _filter = AdminUserFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _inFilter(AppUser user, AdminUserFilter filter) => switch (filter) {
    AdminUserFilter.all => true,
    AdminUserFilter.donors => user.isDonor,
    AdminUserFilter.charities => user.isCharity,
    AdminUserFilter.suspended => user.isSuspended,
  };

  bool _matches(AppUser user, String query) {
    if (query.isEmpty) return true;
    return [
      user.displayName,
      user.email,
      user.organizationNameAr ?? '',
    ].any((text) => text.toLowerCase().contains(query));
  }

  Future<void> _toggle(AppUser user) async {
    final cubit = context.read<AdminUsersCubit>();
    if (user.isSuspended) {
      await cubit.setStatus(user, AccountStatus.active);
      return;
    }
    final strings = context.stringsNow;
    final confirmed = await confirmAdminAction(
      context,
      title: strings.adminSuspendConfirmTitle,
      body: strings.adminSuspendConfirmBody(_nameOf(user)),
      confirmLabel: strings.adminSuspend,
    );
    if (confirmed && mounted) {
      await cubit.setStatus(user, AccountStatus.suspended);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocConsumer<AdminUsersCubit, AdminListState<AppUser>>(
      listenWhen: (previous, current) =>
          current.notice != null && previous.notice?.id != current.notice?.id,
      listener: (context, state) => showAdminNotice(context, state.notice!),
      builder: (context, state) {
        final query = _search.text.trim().toLowerCase();
        final visible = state.items
            .where((user) => _inFilter(user, _filter) && _matches(user, query))
            .toList(growable: false);

        return AppListPage(
          title: strings.adminUsersTitle,
          subtitle: strings.adminUsersSubtitle,
          icon: Icons.manage_accounts_rounded,
          status: state.status,
          errorMessage: strings.adminError(state.errorCode),
          onRefresh: context.read<AdminUsersCubit>().load,
          emptyMessage: query.isEmpty
              ? strings.adminNoUsers
              : strings.adminNoResults,
          controls: [
            AppTextField(
              tone: AppInputTone.light,
              controller: _search,
              label: strings.adminSearchHint,
              prefixIcon: Icons.search_rounded,
              onChanged: (_) => setState(() {}),
            ),
            AppFilterChips<AdminUserFilter>(
              options: AdminUserFilter.values,
              selected: _filter,
              labelOf: (filter) {
                final count = state.items
                    .where((user) => _inFilter(user, filter))
                    .length;
                return '${_filterLabel(strings, filter)} ($count)';
              },
              onSelected: (filter) => setState(() => _filter = filter),
            ),
          ],
          itemCount: visible.length,
          itemBuilder: (context, index) {
            final user = visible[index];
            return _UserTile(
              user: user,
              isSelf: user.uid == widget.currentUid,
              busy: state.isBusy(user.uid),
              onToggle: () => _toggle(user),
            );
          },
        );
      },
    );
  }
}

String _nameOf(AppUser user) => user.organizationNameAr ?? user.displayName;

String _filterLabel(AppStrings strings, AdminUserFilter filter) =>
    switch (filter) {
      AdminUserFilter.all => strings.adminFilterAll,
      AdminUserFilter.donors => strings.adminFilterDonors,
      AdminUserFilter.charities => strings.adminFilterCharities,
      AdminUserFilter.suspended => strings.adminFilterSuspended,
    };

class _UserTile extends StatelessWidget {
  const _UserTile({
    required this.user,
    required this.isSelf,
    required this.busy,
    required this.onToggle,
  });

  final AppUser user;
  final bool isSelf;
  final bool busy;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final (typeLabel, typeIcon) = switch (user.accountType) {
      AccountType.donor => (strings.adminTypeDonor, Icons.favorite_rounded),
      AccountType.charityOrg => (
        strings.adminTypeCharity,
        Icons.apartment_rounded,
      ),
      AccountType.appAdmin => (
        strings.adminTypeAdmin,
        Icons.admin_panel_settings_rounded,
      ),
      AccountType.charityStaff => (
        strings.adminTypeStaff,
        Icons.badge_outlined,
      ),
    };
    // The rules never let the app edit an admin account or oneself.
    final editable = !isSelf && !user.isAppAdmin;

    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 20.r,
            backgroundColor:
                (user.isSuspended ? AppColors.error : AppColors.primary)
                    .withValues(alpha: 0.1),
            child: Icon(
              typeIcon,
              size: 19.r,
              color: user.isSuspended ? AppColors.error : AppColors.primary,
            ),
          ),
          SizedBox(width: 10.r),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSelf
                      ? '${_nameOf(user)} (${strings.adminYou})'
                      : _nameOf(user),
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(user.email, style: appMetaTextStyle()),
                SizedBox(height: 5.r),
                Wrap(
                  spacing: 6.r,
                  runSpacing: 4.r,
                  children: [
                    AppBadge(label: typeLabel, color: AdminColors.neutral),
                    AppBadge(
                      label: user.isSuspended
                          ? strings.adminStatusSuspended
                          : strings.adminStatusActive,
                      color: user.isSuspended
                          ? AdminColors.rejected
                          : AdminColors.approved,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (editable) ...[
            SizedBox(width: 8.r),
            if (busy)
              const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            else if (user.isSuspended)
              FilledButton(
                onPressed: onToggle,
                // The theme makes filled buttons full width; in a Row that
                // is an unbounded width.
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                  minimumSize: const Size(0, 40),
                ),
                child: Text(strings.adminReactivate),
              )
            else
              OutlinedButton(
                onPressed: onToggle,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  visualDensity: VisualDensity.compact,
                  side: BorderSide(
                    color: AppColors.error.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(strings.adminSuspend),
              ),
          ],
        ],
      ),
    );
  }
}
