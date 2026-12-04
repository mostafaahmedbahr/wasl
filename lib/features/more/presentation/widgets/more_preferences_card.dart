import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/lang/more_strings.dart';
import 'package:wasl/core/widgets/section_card.dart';
import 'package:wasl/core/widgets/settings_tiles.dart';

/// Language switch (the app has one light theme).
class MorePreferencesCard extends StatelessWidget {
  const MorePreferencesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final lang = context.watch<LangCubit>().state;
    final colorScheme = Theme.of(context).colorScheme;

    return SectionCard(
      title: strings.morePreferencesSection,
      children: [
        SettingsActionTile(
          icon: Icons.language_rounded,
          title: strings.moreLanguage,
          subtitle: lang.isArabic ? 'العربية' : 'English',
          onTap: () => context.read<LangCubit>().toggle(),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.swap_horiz_rounded,
                size: 17.r,
                color: colorScheme.primary,
              ),
              SizedBox(width: 4.r),
              Text(
                strings.moreSwitchLanguage,
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
