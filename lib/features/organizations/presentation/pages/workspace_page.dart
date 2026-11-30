import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../access/domain/entities/permissions.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/organization.dart';
import '../cubit/organizations_cubit.dart';
import '../cubit/organizations_state.dart';

class WorkspacePage extends StatefulWidget {
  const WorkspacePage({required this.user, super.key});

  final AppUser user;

  @override
  State<WorkspacePage> createState() => _WorkspacePageState();
}

class _WorkspacePageState extends State<WorkspacePage> {
  final _uidController = TextEditingController();
  OrgRole _role = OrgRole.orgStaff;
  final Set<AppScope> _scopes = {AppScope.registryViewer};

  static const _allScopes = [
    AppScope.registryViewer,
    AppScope.registryWriter,
    AppScope.identitySearch,
    AppScope.aidWriter,
    AppScope.needsManager,
    AppScope.editRequester,
    AppScope.approvalDecider,
  ];

  @override
  void dispose() {
    _uidController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(Localizations.localeOf(context));
    final cubit = context.read<OrganizationsCubit>();

    return BlocListener<OrganizationsCubit, OrganizationsState>(
      listener: (context, state) {
        final message = state.message == null
            ? null
            : _message(state.message!, strings);
        final error = state.error == null
            ? null
            : _message(state.error!, strings);
        if (message != null || error != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message ?? error!)));
        }
      },
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(AppStrings(Localizations.localeOf(context)).organizationsTitle),
            actions: [
              IconButton(
                tooltip: strings.signOut,
                icon: const Icon(Icons.logout),
                onPressed: () => context.read<AuthCubit>().signOut(),
              ),
            ],
            bottom: TabBar(
              tabs: [
                Tab(text: strings.organizationsTitle),
                Tab(text: strings.staffTitle),
                Tab(text: strings.auditTitle),
              ],
            ),
          ),
          body: BlocBuilder<OrganizationsCubit, OrganizationsState>(
            builder: (context, state) {
              if (state.organizations.isEmpty && state.status == OrganizationsStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              return TabBarView(
                children: [
                  _organizationsView(state, cubit, strings),
                  _staffView(state, cubit, strings),
                  _auditView(state, strings),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _organizationsView(
    OrganizationsState state,
    OrganizationsCubit cubit,
    AppStrings strings,
  ) {
    if (state.organizations.isEmpty) {
      return Center(child: Text(strings.emptyOrganizations));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.organizations.length,
      itemBuilder: (context, index) {
        final org = state.organizations[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: WaslColors.secondary,
              child: Icon(Icons.apartment, color: WaslColors.text),
            ),
            title: Text(org.nameAr),
            subtitle: Text('${org.governorate} · ${org.area}'),
            trailing: org.status == OrganizationStatus.pending &&
                    cubit.canSeeApprovalButton()
                ? FilledButton.tonal(
                    onPressed: () => cubit.approve(org.id),
                    child: Text(strings.approve),
                  )
                : _statusChip(org.status, strings),
          ),
        );
      },
    );
  }

  Widget _staffView(
    OrganizationsState state,
    OrganizationsCubit cubit,
    AppStrings strings,
  ) {
    final orgId = widget.user.orgId;
    if (orgId == null) {
      return const Center(child: Text('—'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (cubit.canManageStaff()) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _uidController,
                    decoration: const InputDecoration(labelText: 'UID'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<OrgRole>(
                    initialValue: _role,
                    items: OrgRole.values
                        .map((role) => DropdownMenuItem(
                              value: role,
                              child: Text(role.backendValue),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _role = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    children: _allScopes.map((scope) {
                      return FilterChip(
                        label: Text(scope.backendValue),
                        selected: _scopes.contains(scope),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _scopes.add(scope);
                          } else {
                            _scopes.remove(scope);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      final uid = _uidController.text.trim();
                      if (uid.isEmpty) return;
                      cubit.assignStaff(
                        uid: uid,
                        orgId: orgId,
                        role: _role,
                        scopes: Set<AppScope>.from(_scopes),
                      );
                      _uidController.clear();
                    },
                    child: const Text('Assign'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        ...state.memberships.map(
          (membership) => Card(
            child: ListTile(
              title: Text(membership.uid),
              subtitle: Text(
                '${membership.role.backendValue} · ${membership.scopes.length} scopes',
              ),
              trailing: cubit.canManageStaff() && membership.active
                  ? IconButton(
                      icon: const Icon(Icons.person_remove_outlined),
                      onPressed: () => cubit.revokeMembership(membership.id),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _auditView(OrganizationsState state, AppStrings strings) {
    if (state.audit.isEmpty) {
      return Center(child: Text(strings.auditTitle));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.audit.length,
      itemBuilder: (context, index) {
        final event = state.audit[index];
        return ListTile(
          leading: const Icon(Icons.history, color: WaslColors.primary),
          title: Text(event.event),
          subtitle: Text(
            '${event.actorUid} · ${event.targetType ?? ''} · ${event.timestamp.toLocal()}',
          ),
        );
      },
    );
  }

  Widget _statusChip(OrganizationStatus status, AppStrings strings) {
    final label = switch (status) {
      OrganizationStatus.approved => strings.approved,
      OrganizationStatus.pending => strings.pending,
      OrganizationStatus.suspended => strings.suspended,
    };
    final color = switch (status) {
      OrganizationStatus.approved => WaslColors.primary,
      OrganizationStatus.pending => WaslColors.accent,
      OrganizationStatus.suspended => WaslColors.error,
    };
    return Chip(
      label: Text(label, style: TextStyle(color: color, fontSize: 12)),
      backgroundColor: color.withValues(alpha: 0.08),
    );
  }

  String _message(String code, AppStrings strings) => switch (code) {
        'org_approved' => strings.approvedMessage,
        'membership_changed' => strings.membershipChanged,
        'no_permission' => strings.noPermission,
        'backend_error' => strings.backendError,
        _ => code,
      };
}
