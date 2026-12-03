import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/theme/cubit/theme_cubit.dart';
import 'package:wasl/core/widgets/section_card.dart';
import 'package:wasl/core/widgets/settings_tiles.dart';
import 'package:wasl/features/more/presentation/more_strings.dart';

/// Language and appearance controls.
class MorePreferencesCard extends StatelessWidget {
  const MorePreferencesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;
    final lang = context.watch<LangCubit>().state;
    final theme = context.watch<ThemeCubit>().state;
    final colorScheme = Theme.of(context).colorScheme;
    final systemIsDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final isDark =
        theme.mode == ThemeMode.dark ||
        (theme.mode == ThemeMode.system && systemIsDark);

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
                size: screen.scale(17),
                color: colorScheme.primary,
              ),
              SizedBox(width: screen.scale(4)),
              Text(
                strings.moreSwitchLanguage,
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: screen.sp(12.5),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        SettingsSwitchTile(
          icon: Icons.dark_mode_outlined,
          title: strings.moreTheme,
          subtitle: strings.moreThemeHint,
          value: isDark,
          onChanged: (value) => context.read<ThemeCubit>().setMode(
            value ? ThemeMode.dark : ThemeMode.light,
          ),
        ),
      ],
    );
  }
}
