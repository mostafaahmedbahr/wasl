import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/logout_confirm_dialog.dart';
import '../../../../core/widgets/wasl_toast.dart';
import '../../../../core/lang/cubit/lang_cubit.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/wasl_logo.dart';
import '../../../login/data/models/app_user.dart';
import '../../../login/presentation/cubit/login_cubit.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/lang/ui_strings.dart';
import '../cubit/org_nav_cubit.dart';
import '../states/org_nav_state.dart';
import '../../../org_home/presentation/views/org_home_view.dart';
import '../../../org_cases/presentation/views/org_cases_view.dart';
import '../../../org_reports/presentation/views/org_reports_view.dart';
import '../../../org_more/presentation/views/org_more_view.dart';
import '../../../org_add_case/presentation/views/org_add_case_view.dart';

class OrgShell extends StatelessWidget {
  const OrgShell({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => OrgNavCubit()),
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
    final ui = context.ui;
    final tab = context.watch<OrgNavCubit>().state.tab;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: WaslColors.text,
        surfaceTintColor: Colors.transparent,
        leading: const Padding(
          padding: EdgeInsetsDirectional.only(start: 12),
          child: WaslLogo(size: 32),
        ),
        title: Text(
          '${ui.orgSpaceLabel} · ${_titleFor(tab, ui)}',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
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
            onPressed: () async {
              final confirmed = await showLogoutConfirmDialog(context);
              if (confirmed && context.mounted) {
                showWaslToast(context, context.stringsNow.signedOut);
                context.read<LoginCubit>().signOut();
              }
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: tab.index,
        children: const [
          OrgHomeView(),
          OrgCasesView(),
          OrgAddCaseView(),
          OrgReportsView(),
          OrgMoreView(),

        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab.index,
        onTap: (index) =>
            context.read<OrgNavCubit>().open(OrgTab.values[index]),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: WaslColors.primary,
        unselectedItemColor: WaslColors.muted,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined), label: ui.navHome),
          BottomNavigationBarItem(
              icon: const Icon(Icons.front_hand_outlined), label: ui.navCases),
          BottomNavigationBarItem(
              icon: const Icon(Icons.add_circle_outline), label: ui.navAddCase),
          BottomNavigationBarItem(
              icon: const Icon(Icons.bar_chart_outlined), label: ui.navReports),
          BottomNavigationBarItem(
              icon: const Icon(Icons.more_horiz), label: ui.navMore),

        ],
      ),
    );
  }

  String _titleFor(OrgTab tab, UiStrings ui) {
    switch (tab) {
      case OrgTab.home:
        return ui.orgHomeTitle;
      case OrgTab.cases:
        return ui.orgCasesTitle;
      case OrgTab.reports:
        return ui.orgReportsTitle;
      case OrgTab.more:
        return ui.orgMoreTitle;
      case OrgTab.addCase:
        return ui.orgAddCaseTitle;
    }
  }
}
