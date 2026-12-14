import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/staff_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_list_page.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/staff/data/repos/staff_repository.dart';
import 'package:wasl/features/staff/presentation/view_model/cubit/staff_cubit.dart';
import 'package:wasl/features/staff/presentation/view_model/states/staff_state.dart';
import 'package:wasl/features/staff/presentation/views/add_staff_view.dart';
import 'package:wasl/features/staff/presentation/widgets/staff_member_card.dart';
import 'package:wasl/features/staff/presentation/widgets/staff_role_sheet.dart';

/// The charity's staff (docs v1.9), for the charity account and its
/// ORG_ADMIN: add accounts, change roles, turn access off or on.
class StaffView extends StatelessWidget {
  const StaffView({this.repository, super.key});

  final StaffRepository? repository;

  static Route<void> route({StaffRepository? repository}) =>
      MaterialPageRoute<void>(
        builder: (_) => StaffView(repository: repository),
      );

  @override
  Widget build(BuildContext context) {
    final repository = this.repository ?? sl<StaffRepository>();
    return BlocProvider(
      create: (_) => StaffCubit(repository)..load(),
      child: _StaffScreen(repository: repository),
    );
  }
}

class _StaffScreen extends StatelessWidget {
  const _StaffScreen({required this.repository});

  final StaffRepository repository;

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<StaffCubit>();
    final created = await Navigator.of(
      context,
    ).push(AddStaffView.route(repository: repository));
    if (created != null) cubit.added(created);
  }

  Future<void> _changeRole(BuildContext context, OrgMembership member) async {
    final cubit = context.read<StaffCubit>();
    final role = await askStaffRole(context, member.role);
    if (role != null) await cubit.changeRole(member, role);
  }

  Future<void> _toggle(BuildContext context, OrgMembership member) async {
    final cubit = context.read<StaffCubit>();
    if (member.isActive) {
      final strings = context.stringsNow;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          content: Text(strings.staffDeactivateConfirm(member.displayName)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(strings.staffCancel),
            ),
            FilledButton(
              key: const ValueKey('staff-deactivate-confirm'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(strings.staffConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    await cubit.setActive(member, active: !member.isActive);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocConsumer<StaffCubit, StaffState>(
      listenWhen: (previous, current) =>
          current.actionSerial != previous.actionSerial,
      listener: (context, state) {
        final code = state.actionErrorCode;
        if (code == null) {
          AppToast.show(context, message: strings.staffUpdated);
        } else {
          AppToast.error(context, message: strings.staffError(code));
        }
      },
      builder: (context, state) {
        final cubit = context.read<StaffCubit>();
        return Scaffold(
          backgroundColor: AppColors.background,
          body: AppListPage(
            leading: const BackButton(color: Colors.white),
            title: strings.staffTitle,
            subtitle: strings.staffMoreHint,
            icon: Icons.groups_rounded,
            status: state.status,
            errorMessage: strings.staffError(state.errorCode),
            onRefresh: cubit.load,
            emptyMessage: strings.staffEmpty,
            itemCount: state.members.length,
            itemBuilder: (context, index) {
              final member = state.members[index];
              return StaffMemberCard(
                key: ValueKey('staff-${member.uid}'),
                member: member,
                busy: state.isBusy(member.uid),
                onChangeRole: () => _changeRole(context, member),
                onToggleActive: () => _toggle(context, member),
              );
            },
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('staff-add'),
            heroTag: 'add-staff',
            onPressed: () => _add(context),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: Text(strings.staffAdd),
          ),
        );
      },
    );
  }
}
