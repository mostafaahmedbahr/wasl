import 'package:flutter/material.dart';

import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../bottom_nav_strings.dart';

/// Material 3 bottom navigation bar for the WASL shell.
///
/// The bar renders one destination per [items] entry and reports the tapped
/// index back through [onDestinationSelected]. Selection state lives in the
/// shell so the body and the bar always agree on the visible screen.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final List<BottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      backgroundColor: Theme.of(context).colorScheme.surface,
      destinations: <Widget>[
        for (final item in items)
          NavigationDestination(
            icon: Icon(item.icon),
            label: _labelOf(strings, item),
          ),
      ],
    );
  }

  String _labelOf(AppStrings strings, BottomNavItem item) => switch (item) {
    BottomNavItem.home => strings.bottomNavHome,
    BottomNavItem.cases => strings.bottomNavCases,
    BottomNavItem.donations => strings.bottomNavDonations,
    BottomNavItem.more => strings.bottomNavMore,
    BottomNavItem.dashboard => strings.bottomNavDashboard,
    BottomNavItem.addNewCase => strings.bottomNavAddNewCase,
    BottomNavItem.reports => strings.bottomNavReports,
  };
}
