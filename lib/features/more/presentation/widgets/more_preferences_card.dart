import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/lang/more_strings.dart';
import 'package:wasl/core/widgets/section_card.dart';
import 'package:wasl/core/widgets/settings_tiles.dart';
import 'package:wasl/features/more/presentation/widgets/more_language_sheet.dart';

/// Language picker (the app has one light theme).
class MorePreferencesCard extends StatelessWidget {
  const MorePreferencesCard({super.key});

  Future<void> _pickLanguage(BuildContext context) async {
    final cubit = context.read<LangCubit>();
    final chosen = await showMoreLanguageSheet(
      context,
      current: cubit.state.locale,
    );
    // Applied after the sheet closed: the app restarts from the splash.
    if (chosen != null) cubit.setLocale(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final lang = context.watch<LangCubit>().state;

    return SectionCard(
      title: strings.morePreferencesSection,
      children: [
        SettingsActionTile(
          icon: Icons.language_rounded,
          title: strings.moreLanguage,
          subtitle: lang.isArabic ? 'العربية' : 'English',
          onTap: () => _pickLanguage(context),
        ),
      ],
    );
  }
}
