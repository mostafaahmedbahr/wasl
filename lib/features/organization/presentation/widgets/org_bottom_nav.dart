import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/org_nav_cubit.dart';
import '../states/org_nav_state.dart';
import '../utils/org_section_meta.dart';
import 'org_more_sheet.dart';

/// Four-slot bottom bar for the organization workspace on phones.
class OrgBottomNav extends StatelessWidget {
  const OrgBottomNav({super.key});

  static const List<OrgSection> primarySections = [
    OrgSection.dashboard,
    OrgSection.households,
    OrgSection.cases,
  ];

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final section = context.watch<OrgNavCubit>().state.section;
    final index = primarySections.indexOf(section);
    final selectedIndex = index == -1 ? 3 : index;

    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: (selected) {
        if (selected == 3) {
          OrgMoreSheet.show(context: context);
          return;
        }
        context.read<OrgNavCubit>().open(primarySections[selected]);
      },
      type: BottomNavigationBarType.fixed,
      selectedItemColor: WaslColors.primary,
      unselectedItemColor: WaslColors.muted,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      items: [
        ...primarySections.map(
          (item) => BottomNavigationBarItem(
            icon: Icon(OrgSectionMeta.icon(item)),
            label: OrgSectionMeta.label(item, ui),
          ),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.grid_view_outlined),
          label: ui.navMore,
        ),
      ],
    );
  }
}
