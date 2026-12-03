import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/features/add_new_case/presentation/views/add_new_case_view.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';
import 'package:wasl/features/bottom_nav/presentation/widgets/bottom_nav_bar.dart';
import 'package:wasl/features/cases/presentation/views/cases_view.dart';
import 'package:wasl/features/dashboard/presentation/views/dashboard_view.dart';
import 'package:wasl/features/donations/presentation/views/donations_view.dart';
import 'package:wasl/features/home/presentation/views/home_view.dart';
import 'package:wasl/features/more/presentation/views/more_view.dart';
import 'package:wasl/features/reports/presentation/views/reports_view.dart';

import '../../../../core/auth/presentation/auth_strings.dart';

/// Authenticated shell hosting the account-type driven bottom navigation.
class BottomNavView extends StatefulWidget {
  const BottomNavView({
    required this.accountType,
    this.onSignOut,
    super.key,
  });

  final AccountType accountType;

  /// Optional sign-out hook rendered by the shell until the More tab ships
  /// its own account actions.
  final VoidCallback? onSignOut;

  @override
  State<BottomNavView> createState() => _BottomNavViewState();
}

class _BottomNavViewState extends State<BottomNavView> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final items = widget.accountType.navItems;

    final shell = IndexedStack(
      index: _selectedIndex,
      children: [for (final item in items) _screenFor(item)],
    );

    return Scaffold(
      body: widget.onSignOut == null
          ? shell
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: context.screen.sp(8)),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.screen.pagePadding,
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: TextButton.icon(
                        onPressed: widget.onSignOut,
                        icon: const Icon(Icons.logout_rounded),
                        label: Text(context.strings.authSignOut),
                      ),
                    ),
                  ),
                ),
                Expanded(child: shell),
              ],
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
    BottomNavItem.more => const MoreView(),
    BottomNavItem.dashboard => const DashboardView(),
    BottomNavItem.addNewCase => const AddNewCaseView(),
    BottomNavItem.reports => const ReportsView(),
  };

  void _onSelectDestination(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
}
