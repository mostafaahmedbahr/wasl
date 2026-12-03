import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/features/add_new_case/presentation/views/add_new_case_view.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';
import 'package:wasl/features/bottom_nav/presentation/widgets/bottom_nav_bar.dart';
import 'package:wasl/features/cases/presentation/views/cases_view.dart';
import 'package:wasl/features/dashboard/presentation/views/dashboard_view.dart';
import 'package:wasl/features/donations/presentation/views/donations_view.dart';
import 'package:wasl/features/home/presentation/views/home_view.dart';
import 'package:wasl/features/more/presentation/views/more_view.dart';
import 'package:wasl/features/reports/presentation/views/reports_view.dart';

/// Authenticated shell hosting the account-type driven bottom navigation.
class BottomNavView extends StatefulWidget {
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
  State<BottomNavView> createState() => _BottomNavViewState();
}

class _BottomNavViewState extends State<BottomNavView> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final items = widget.user.accountType.navItems;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [for (final item in items) _screenFor(item)],
      ),
      bottomNavigationBar: BottomNavBar(
        items: items,
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onSelectDestination,
      ),
    );
  }

  Widget _screenFor(BottomNavItem item) => switch (item) {
    BottomNavItem.home => const HomeView(),
    BottomNavItem.cases => const CasesView(),
    BottomNavItem.donations => const DonationsView(),
    BottomNavItem.more => MoreView(
      user: widget.user,
      onSignOut: widget.onSignOut,
      isSigningOut: widget.isSigningOut,
      signOutErrorCode: widget.signOutErrorCode,
    ),
    BottomNavItem.dashboard => const DashboardView(),
    BottomNavItem.addNewCase => AddNewCaseView(user: widget.user),
    BottomNavItem.reports => const ReportsView(),
  };

  void _onSelectDestination(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
}
