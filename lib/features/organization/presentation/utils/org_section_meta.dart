import 'package:flutter/material.dart';

import '../../../shared/presentation/lang/ui_strings.dart';
import '../states/org_nav_state.dart';

/// Single source of truth for section icons, titles and drawer grouping.
abstract final class OrgSectionMeta {
  static IconData icon(OrgSection section) => switch (section) {
        OrgSection.dashboard => Icons.dashboard_outlined,
        OrgSection.households => Icons.family_restroom_outlined,
        OrgSection.cases => Icons.folder_open_outlined,
        OrgSection.needs => Icons.inventory_2_outlined,
        OrgSection.aid => Icons.volunteer_activism_outlined,
        OrgSection.requests => Icons.edit_note_outlined,
        OrgSection.reports => Icons.bar_chart_outlined,
        OrgSection.notifications => Icons.notifications_none_outlined,
        OrgSection.settings => Icons.settings_outlined,
      };

  static String label(OrgSection section, UiStrings ui) => switch (section) {
        OrgSection.dashboard => ui.navDashboard,
        OrgSection.households => ui.navHouseholds,
        OrgSection.cases => ui.navCases,
        OrgSection.needs => ui.navNeeds,
        OrgSection.aid => ui.navAid,
        OrgSection.requests => ui.navRequests,
        OrgSection.reports => ui.navReports,
        OrgSection.notifications => ui.navNotifications,
        OrgSection.settings => ui.navSettings,
      };

  static String group(OrgSection section, UiStrings ui) => switch (section) {
        OrgSection.dashboard => ui.navGroupOverview,
        OrgSection.households || OrgSection.cases => ui.navGroupRegistry,
        OrgSection.needs || OrgSection.aid || OrgSection.requests => ui.navGroupOperations,
        _ => ui.navGroupInsights,
      };

  static List<OrgSection> get sections => OrgSection.values;
}
