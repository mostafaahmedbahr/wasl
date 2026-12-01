import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/lang/app_strings.dart';
import '../../../../core/widgets/logout_confirm_dialog.dart';
import '../../../../core/widgets/wasl_toast.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../login/data/models/app_user.dart';
import '../../../login/presentation/cubit/login_cubit.dart';
import '../../../login/presentation/states/login_state.dart';
import '../cubit/donor_more_cubit.dart';
import '../states/donor_more_state.dart';
import '../../data/repos_impl/in_memory_donor_more_repository.dart';

class DonorMoreView extends StatelessWidget {
  const DonorMoreView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DonorMoreCubit(InMemoryDonorMoreRepository())..load(),
      child: const _DonorMoreViewBody(),
    );
  }
}

class _DonorMoreViewBody extends StatelessWidget {
  const _DonorMoreViewBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DonorMoreCubit, DonorMoreState>(
      builder: (context, state) {
        if (state.status == DonorMoreStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return BlocBuilder<LoginCubit, LoginState>(
          builder: (context, loginState) {
            final user = loginState.user;
            final strings = context.strings;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ProfileCard(user: user, strings: strings),
                const SizedBox(height: 16),
                _MoreTile(
                  icon: Icons.logout_outlined,
                  label: strings.signOut,
                  color: WaslColors.error,
                  onTap: () async {
                    final confirmed = await showLogoutConfirmDialog(context);
                    if (confirmed && context.mounted) {
                      showWaslToast(context, context.stringsNow.signedOut);
                      context.read<LoginCubit>().signOut();
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user, required this.strings});

  final AppUser? user;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final name = user?.displayName?.trim();
    final email = user?.email ?? '';
    final display = (name != null && name.isNotEmpty) ? name : email;
    final u = user;
    final role = u == null ? '' : strings.roleLabel(u.roleBackendValue);
    final initial = display.isNotEmpty ? display.substring(0, 1).toUpperCase() : '?';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: WaslColors.primary.withValues(alpha: 0.12),
              child: Text(
                initial,
                style: const TextStyle(
                  color: WaslColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    display,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: WaslColors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: const TextStyle(color: WaslColors.muted, fontSize: 13),
                  ),
                  if (role.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      role,
                      style: const TextStyle(
                        color: WaslColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? WaslColors.text;
    return Card(
      child: ListTile(
        leading: Icon(icon, color: c),
        title: Text(label, style: TextStyle(color: c, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}