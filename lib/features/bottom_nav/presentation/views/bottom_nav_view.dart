import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/features/add_new_case/presentation/views/add_new_case_view.dart';
import 'package:wasl/features/admin/presentation/views/admin_cases_view.dart';
import 'package:wasl/features/admin/presentation/views/admin_charities_view.dart';
import 'package:wasl/features/admin/presentation/views/admin_users_view.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';
import 'package:wasl/features/bottom_nav/presentation/cubit/bottom_nav_cubit.dart';
import 'package:wasl/features/bottom_nav/presentation/states/bottom_nav_state.dart';
import 'package:wasl/features/bottom_nav/presentation/widgets/bottom_nav_bar.dart';
import 'package:wasl/features/cases/presentation/views/cases_view.dart';
import 'package:wasl/features/dashboard/presentation/views/dashboard_view.dart';
import 'package:wasl/features/donations/presentation/views/donations_view.dart';
import 'package:wasl/features/home/presentation/views/home_view.dart';
import 'package:wasl/features/more/presentation/views/more_view.dart';
import 'package:wasl/features/reports/presentation/views/reports_view.dart';

/// Authenticated shell hosting the account-type driven bottom navigation.
class BottomNavView extends StatelessWidget {
  const BottomNavView({
    required this.user,
    this.onSignOut,
    this.isSigningOut = false,
    this.signOutErrorCode,
    super.key,
  });

  final AppUser user;
  final VoidCallback? onSignOut;
  final bool isSigningOut;
  final String? signOutErrorCode;

  @override
  Widget build(BuildContext context) {
    final items = user.accountType.navItems;

    return BlocProvider(
      create: (_) => BottomNavCubit(tabCount: items.length),
      child: BlocBuilder<BottomNavCubit, BottomNavState>(
        builder: (context, state) => Scaffold(
          body: IndexedStack(
            index: state.selectedIndex,
            children: [
              for (final item in items) _screenFor(context, items, item),
            ],
          ),
          bottomNavigationBar: BottomNavBar(
            items: items,
            selectedIndex: state.selectedIndex,
            onDestinationSelected: context.read<BottomNavCubit>().select,
          ),
        ),
      ),
    );
  }

  void _select(
    BuildContext context,
    List<BottomNavItem> items,
    BottomNavItem target,
  ) {
    final index = items.indexOf(target);
    if (index >= 0) context.read<BottomNavCubit>().select(index);
  }

  Widget _screenFor(
    BuildContext context,
    List<BottomNavItem> items,
    BottomNavItem item,
  ) => switch (item) {
    BottomNavItem.home => HomeView(
      user: user,
      onNavigate: (target) => _select(context, items, target),
    ),
    BottomNavItem.cases => CasesView(user: user),
    BottomNavItem.donations => const DonationsView(),
    BottomNavItem.more => MoreView(
      user: user,
      onSignOut: onSignOut,
      isSigningOut: isSigningOut,
      signOutErrorCode: signOutErrorCode,
    ),
    BottomNavItem.dashboard => DashboardView(
      user: user,
      onNavigate: (target) => _select(context, items, target),
    ),
    BottomNavItem.addNewCase => AddNewCaseView(user: user),
    BottomNavItem.reports => const ReportsView(),
    BottomNavItem.adminCharities => const AdminCharitiesView(),
    BottomNavItem.adminCases => const AdminCasesView(),
    BottomNavItem.adminUsers => AdminUsersView(currentUid: user.uid),
  };
}
