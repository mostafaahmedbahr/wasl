import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/lang/cubit/lang_cubit.dart';
import '../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/wasl_logo.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../login/data/models/app_user.dart';
import '../../../login/presentation/cubit/login_cubit.dart';
import '../widgets/org_page_header.dart';
import '../cubit/settings_cubit.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final strings = context.strings;
    final state = context.watch<SettingsCubit>().state;
    final cubit = context.read<SettingsCubit>();
    final dark = context.watch<ThemeCubit>().state.isDark;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 18, 18, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrgPageHeader(title: ui.navSettings, subtitle: ui.settingsSubtitle),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  const WaslLogo(size: 56),
                  const SizedBox(height: 12),
                  Text(
                    user.displayName ?? ui.settingsOrgName,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${ui.settingsOrgId}: ${user.orgId ?? '—'}',
                    style: const TextStyle(fontSize: 12, color: WaslColors.muted),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${ui.settingsMembers}: 8 · ${ui.settingsVersion}',
                    style: const TextStyle(fontSize: 11.5, color: WaslColors.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            ui.settingsPreferences,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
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
                  value: dark,
                  onChanged: (_) => context.read<ThemeCubit>().toggle(),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined, color: WaslColors.primary),
                  title: Text(ui.settingsAlerts),
                  subtitle: Text(ui.settingsAlertsHint),
                  isThreeLine: true,
                  value: state.caseAlerts,
                  onChanged: (_) => cubit.caseAlertsToggled(),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.privacy_tip_outlined, color: WaslColors.primary),
                  title: Text(ui.settingsPrivacy),
                  subtitle: Text(ui.settingsPrivacyHint),
                  isThreeLine: true,
                  value: state.privacyMask,
                  onChanged: (_) => cubit.privacyMaskToggled(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => context.read<LoginCubit>().signOut(),
            icon: const Icon(Icons.logout_outlined),
            label: Text(strings.signOut),
            style: OutlinedButton.styleFrom(foregroundColor: WaslColors.error),
          ),
        ],
      ),
    );
  }
}
