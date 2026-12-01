import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/lang/cubit/lang_cubit.dart';
import '../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/wasl_logo.dart';
import '../../../../features/login/data/models/app_user.dart';
import '../../../../features/login/presentation/cubit/login_cubit.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/widgets/section_header.dart';
import '../cubit/donor_profile_cubit.dart';

class DonorProfileView extends StatelessWidget {
  const DonorProfileView({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final strings = context.strings;
    final profile = context.watch<DonorProfileCubit>().state;
    final dark = context.watch<ThemeCubit>().state.isDark;
    final name = user.displayName ?? user.email;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: ui.profileTitle, subtitle: strings.tagline),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E5F27), WaslColors.primary],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: WaslColors.accent),
                  ),
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.white,
                    child: Text(
                      name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: WaslColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: const TextStyle(color: Color(0xCCFFF7E4), fontSize: 12),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${strings.roleLabel(user.roleBackendValue)} · ${ui.homeHeroBadge}',
                    style: const TextStyle(color: Color(0xFFFFF4D6), fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.translate_outlined, color: WaslColors.primary),
                  title: Text(ui.profileLanguage),
                  trailing: TextButton(
                    onPressed: () => context.read<LangCubit>().toggle(),
                    child: Text(ui.profileSwitchLanguage),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined, color: WaslColors.primary),
                  title: Text(ui.profileTheme),
                  subtitle: Text(dark ? ui.profileDarkTheme : ui.profileLightTheme),
                  value: dark,
                  onChanged: (_) => context.read<ThemeCubit>().toggle(),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined, color: WaslColors.primary),
                  title: Text(ui.profileNotifications),
                  value: profile.donationAlerts,
                  onChanged: (_) => context.read<DonorProfileCubit>().alertsToggled(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: WaslColors.primary),
                  title: Text(ui.profilePrivacy),
                  subtitle: Text(ui.profilePrivacyHint),
                  isThreeLine: true,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const WaslLogo(size: 26),
                  title: Text(ui.settingsAbout),
                  subtitle: Text(ui.settingsVersion),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => context.read<LoginCubit>().signOut(),
            icon: const Icon(Icons.logout_outlined),
            label: Text(ui.profileSignOut),
            style: OutlinedButton.styleFrom(foregroundColor: WaslColors.error),
          ),
        ],
      ),
    );
  }
}
