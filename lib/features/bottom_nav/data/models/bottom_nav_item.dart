import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/models/role_permissions.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';

/// Destination tabs the authenticated shell can render.
enum BottomNavItem {
  home,
  cases,
  donations,
  more,
  dashboard,
  donationReview,
  reports,
  adminOverview,
  adminCharities,
  adminCases,
  adminUsers;

  /// Icon glyph shown for the tab on the Material 3 navigation bar.
  IconData get icon => switch (this) {
    BottomNavItem.home => Icons.home_rounded,
    BottomNavItem.cases => Icons.assignment_rounded,
    BottomNavItem.donations => Icons.volunteer_activism_rounded,
    BottomNavItem.more => Icons.grid_view_rounded,
    BottomNavItem.dashboard => Icons.dashboard_rounded,
    BottomNavItem.donationReview => Icons.volunteer_activism_rounded,
    BottomNavItem.reports => Icons.bar_chart_rounded,
    BottomNavItem.adminOverview => Icons.insights_rounded,
    BottomNavItem.adminCharities => Icons.apartment_rounded,
    BottomNavItem.adminCases => Icons.folder_shared_rounded,
    BottomNavItem.adminUsers => Icons.manage_accounts_rounded,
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
    AccountType.appAdmin => const [
      BottomNavItem.adminOverview,
      BottomNavItem.adminCharities,
      BottomNavItem.adminCases,
      BottomNavItem.adminUsers,
      BottomNavItem.more,
    ],
    // Adding a case is a button on the cases list (and the empty dashboard); the
    // donations inbox is a tab so its badge is always in sight.
    AccountType.charityOrg || AccountType.charityStaff => const [
      BottomNavItem.dashboard,
      BottomNavItem.cases,
      BottomNavItem.donationReview,
      BottomNavItem.reports,
      BottomNavItem.more,
    ],
  };
}

extension UserNavX on AppUser {
  /// Tabs for this account. Staff (docs v1.9) see the charity's tabs that
  /// their role can use.
  List<BottomNavItem> get navItems {
    if (!isStaff) return accountType.navItems;
    return [
      BottomNavItem.dashboard,
      BottomNavItem.cases,
      if (can(CasePermission.reviewDonations)) BottomNavItem.donationReview,
      if (can(CasePermission.viewReports)) BottomNavItem.reports,
      BottomNavItem.more,
    ];
  }
}
