import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/lang/cubit/lang_cubit.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/wasl_logo.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../login/data/models/app_user.dart';
import '../../../login/presentation/cubit/login_cubit.dart';
import '../cubit/aid_cubit.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/households_cubit.dart';
import '../cubit/needs_cubit.dart';
import '../cubit/notifications_cubit.dart';
import '../cubit/org_cases_cubit.dart';
import '../cubit/org_nav_cubit.dart';
import '../cubit/reports_cubit.dart';
import '../cubit/requests_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../utils/org_section_meta.dart';
import '../widgets/org_bottom_nav.dart';
import '../widgets/org_rail.dart';
import 'aid_view.dart';
import 'dashboard_view.dart';
import 'households_view.dart';
import 'needs_view.dart';
import 'notifications_view.dart';
import 'org_cases_view.dart';
import 'reports_view.dart';
import 'requests_view.dart';
import 'settings_view.dart';

/// Organization layout: nine sections in a drawer on mobile, a rail on desktop.
class OrgShell extends StatelessWidget {
  const OrgShell({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => OrgNavCubit()),
        BlocProvider(create: (_) => DashboardCubit()),
        BlocProvider(create: (_) => HouseholdsCubit()),
        BlocProvider(create: (_) => OrgCasesCubit()),
        BlocProvider(create: (_) => NeedsCubit()),
        BlocProvider(create: (_) => AidCubit()),
        BlocProvider(create: (_) => RequestsCubit()),
        BlocProvider(create: (_) => ReportsCubit()),
        BlocProvider(create: (_) => NotificationsCubit()),
        BlocProvider(create: (_) => SettingsCubit()),
      ],
      child: OrgShellView(user: user),
    );
  }
}

class OrgShellView extends StatelessWidget {
  const OrgShellView({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1100;
        final section = context.watch<OrgNavCubit>().state.section;
        final ui = context.ui;
        final views = <Widget>[
          const DashboardView(),
          const HouseholdsView(),
          const OrgCasesView(),
          const NeedsView(),
          const AidView(),
          const RequestsView(),
          const ReportsView(),
          const NotificationsView(),
          SettingsView(user: user),
        ];

        return Scaffold(
          // Cooler, workman-like canvas vs. the donor's warm, calm one.
          backgroundColor: const Color(0xFFF1F4F0),
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: WaslColors.text,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 56,
            leading: const Padding(
              padding: EdgeInsetsDirectional.only(start: 12),
              child: WaslLogo(size: 32),
            ),
            title: Text(
              '${OrgSectionMeta.label(section, ui)} · ${ui.orgSpaceLabel}',
              style: const TextStyle(fontSize: 17),
            ),
            actions: [
              IconButton(
                tooltip: context.strings.switchLanguage,
                icon: const Icon(Icons.language_outlined),
                onPressed: () => context.read<LangCubit>().toggle(),
              ),
              IconButton(
                tooltip: context.strings.signOut,
                icon: const Icon(Icons.logout_outlined),
                onPressed: () => context.read<LoginCubit>().signOut(),
              ),
            ],
          ),
          body: Row(
            children: [
              if (wide)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: WaslColors.border),
                  ),
                  child: OrgRail(),
                ),
              Expanded(child: IndexedStack(index: section.index, children: views)),
            ],
          ),
          bottomNavigationBar: wide ? null : const OrgBottomNav(),
        );
      },
    );
  }
}
