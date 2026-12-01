import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/org_nav_cubit.dart';
import '../states/org_nav_state.dart';
import '../utils/org_section_meta.dart';

class OrgRail extends StatelessWidget {
  const OrgRail({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final current = context.watch<OrgNavCubit>().state.section;
    return NavigationRail(
      selectedIndex: current.index,
      onDestinationSelected: (index) =>
          context.read<OrgNavCubit>().open(OrgSection.values[index]),
      labelType: NavigationRailLabelType.all,
      selectedIconTheme: const IconThemeData(color: WaslColors.primary),
      selectedLabelTextStyle: const TextStyle(
        color: WaslColors.primary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: const TextStyle(fontSize: 11, color: WaslColors.muted),
      destinations: OrgSectionMeta.sections
          .map(
            (section) => NavigationRailDestination(
              icon: Icon(OrgSectionMeta.icon(section)),
              label: Text(OrgSectionMeta.label(section, ui)),
            ),
          )
          .toList(),
    );
  }
}
