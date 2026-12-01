import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/widgets/detail_sheet.dart';
import '../cubit/org_nav_cubit.dart';
import '../states/org_nav_state.dart';
import '../utils/org_section_meta.dart';

/// The fourth bottom-nav slot: opens every section that does not fit the bar.
class OrgMoreSheet extends StatelessWidget {
  const OrgMoreSheet({super.key});

  static const List<OrgSection> sections = [
    OrgSection.needs,
    OrgSection.aid,
    OrgSection.requests,
    OrgSection.reports,
    OrgSection.notifications,
    OrgSection.settings,
  ];

  static Future<void> show({required BuildContext context}) => DetailSheet.show(
        context: context,
        title: context.strings.isArabic ? 'المزيد' : 'More',
        child: const OrgMoreSheet(),
      );

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.5,
      children: sections
          .map(
            (section) => InkWell(
              onTap: () {
                context.read<OrgNavCubit>().open(section);
                Navigator.pop(context);
              },
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: WaslColors.background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: WaslColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      OrgSectionMeta.icon(section),
                      color: WaslColors.primary,
                      size: 22,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      OrgSectionMeta.label(section, ui),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: WaslColors.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
