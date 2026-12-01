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
import '../cubit/donor_nav_cubit.dart';
import '../states/donor_nav_state.dart';
import '../../../donor_home/presentation/views/donor_home_view.dart';
import '../../../donor_cases/presentation/views/donor_cases_view.dart';
import '../../../donor_donations/presentation/views/donor_donations_view.dart';
import '../../../donor_more/presentation/views/donor_more_view.dart';

class DonorShell extends StatelessWidget {
  const DonorShell({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => DonorNavCubit()),
      ],
      child: DonorShellView(user: user),
    );
  }
}

class DonorShellView extends StatelessWidget {
  const DonorShellView({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final tab = context.watch<DonorNavCubit>().state.tab;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: WaslColors.primary,
        surfaceTintColor: Colors.transparent,
        leading: const Padding(
          padding: EdgeInsetsDirectional.only(start: 12),
          child: WaslLogo(size: 32),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.strings.appName,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            Text(
              ui.donorSpaceLabel,
              style: const TextStyle(fontSize: 10.5, color: WaslColors.muted),
            ),
          ],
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
        children: [
          DonorHomeView(),
          const DonorCasesView(),
          const DonorDonationsView(),
          const DonorMoreView(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab.index,
        onTap: (index) =>
            context.read<DonorNavCubit>().open(DonorTab.values[index]),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: WaslColors.primary,
        unselectedItemColor: WaslColors.muted,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined), label: ui.navHome),
          BottomNavigationBarItem(
              icon: const Icon(Icons.front_hand_outlined), label: ui.navCases),
          BottomNavigationBarItem(
              icon: const Icon(Icons.volunteer_activism_outlined),
              label: ui.navDonations),
          BottomNavigationBarItem(
              icon: const Icon(Icons.more_horiz), label: ui.navMore),
        ],
      ),
    );
  }
}
