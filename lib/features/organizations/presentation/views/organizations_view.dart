import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/lang/app_strings.dart';
import '../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../core/widgets/wasl_logo.dart';
import '../../../login/presentation/cubit/login_cubit.dart';
import '../cubit/organizations_cubit.dart';
import '../states/organizations_state.dart';
import '../widgets/membership_tile.dart';
import '../widgets/organization_card.dart';
import '../widgets/staff_form.dart';

class OrganizationsView extends StatelessWidget {
  const OrganizationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocListener<OrganizationsCubit, OrganizationsState>(
      listener: (context, state) {
        final code = state.message ?? state.error;
        if (code == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(_message(code, strings))));
      },
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            leading: const Padding(
              padding: EdgeInsetsDirectional.only(start: 12),
              child: WaslLogo(size: 32),
            ),
            title: Text(strings.organizationsTitle),
            actions: [
              IconButton(
                tooltip: strings.switchTheme,
                icon: const Icon(Icons.brightness_6_outlined),
                onPressed: () => context.read<ThemeCubit>().toggle(),
              ),
            ],
            bottom: TabBar(
              tabs: [
                Tab(text: strings.organizationsTitle),
                Tab(text: strings.staffTitle),
              ],
            ),
          ),
          body: BlocBuilder<OrganizationsCubit, OrganizationsState>(
            builder: (context, state) {
              return TabBarView(
                children: [
                  _organizationsTab(context, state),
                  _teamTab(context, state),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _organizationsTab(BuildContext context, OrganizationsState state) {
    final strings = context.strings;
    final cubit = context.read<OrganizationsCubit>();
    if (state.organizations.isEmpty) {
      return Center(child: Text(strings.emptyOrganizations));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.organizations.length,
      itemBuilder: (context, index) {
        final org = state.organizations[index];
        return OrganizationCard(
          organization: org,
          canApprove: cubit.canApprove,
          canSuspend: cubit.canSuspend,
          onApprove: () => cubit.approve(org.id),
          onSuspend: () => cubit.suspend(org.id, reason: 'admin_action'),
        );
      },
    );
  }

  Widget _teamTab(BuildContext context, OrganizationsState state) {
    final strings = context.strings;
    final cubit = context.read<OrganizationsCubit>();
    final orgId = context.watch<LoginCubit>().state.user?.orgId;
    if (orgId == null) {
      return Center(child: Text(strings.noPermission));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (cubit.canManageStaff)
          StaffForm(
            orgId: orgId,
            onAssign: ({
              required uid,
              required orgId,
              required role,
              required scopes,
            }) =>
                cubit.assignStaff(
              uid: uid,
              orgId: orgId,
              role: role,
              scopes: scopes,
            ),
          ),
        if (cubit.canManageStaff) const SizedBox(height: 12),
        if (state.memberships.isEmpty)
          Center(child: Text(strings.emptyTeam))
        else
          ...state.memberships.map(
            (membership) => MembershipTile(
              membership: membership,
              canRevoke: cubit.canManageStaff,
              onRevoke: () => cubit.revokeMembership(membership.id),
            ),
          ),
      ],
    );
  }

  String _message(String code, AppStrings strings) => switch (code) {
        'org_approved' => strings.orgApproved,
        'org_suspended' => strings.orgSuspended,
        'membership_changed' => strings.membershipChanged,
        'no_permission' => strings.noPermission,
        'backend_error' => strings.backendError,
        _ => code,
      };
}
