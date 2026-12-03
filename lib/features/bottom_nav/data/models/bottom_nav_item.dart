import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/models/auth_enums.dart';

/// Destination tabs the authenticated shell can render.
enum BottomNavItem {
  home,
  cases,
  donations,
  more,
  dashboard,
  addNewCase,
  reports;

  /// Icon glyph shown for the tab on the Material 3 navigation bar.
  IconData get icon => switch (this) {
    BottomNavItem.home => Icons.home_rounded,
    BottomNavItem.cases => Icons.assignment_rounded,
    BottomNavItem.donations => Icons.volunteer_activism_rounded,
    BottomNavItem.more => Icons.expand_more_rounded,
    BottomNavItem.dashboard => Icons.dashboard_rounded,
    BottomNavItem.addNewCase => Icons.add,
    BottomNavItem.reports => Icons.bar_chart_rounded,
  };
}

extension AccountNavX on AccountType {
  /// Tabs exposed to the signed-in account type.
  ///
  /// Donors get the giving flow while charities get the operations flow. The
  /// order here is the order the bottom nav bar renders in.
  List<BottomNavItem> get navItems => switch (this) {
    AccountType.donor => const [
        BottomNavItem.home,
        BottomNavItem.cases,
        BottomNavItem.donations,
        BottomNavItem.more,
      ],
    AccountType.charityOrg => const [
        BottomNavItem.dashboard,
        BottomNavItem.cases,
        BottomNavItem.addNewCase,
        BottomNavItem.reports,
        BottomNavItem.more,
      ],
  };
}
