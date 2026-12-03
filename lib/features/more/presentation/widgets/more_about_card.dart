import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/widgets/section_card.dart';
import 'package:wasl/core/widgets/settings_tiles.dart';
import 'package:wasl/features/more/presentation/more_strings.dart';
import 'package:wasl/features/more/presentation/widgets/more_info_sheet.dart';

/// App information, privacy copy and the current build version.
class MoreAboutCard extends StatelessWidget {
  const MoreAboutCard({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return SectionCard(
      title: strings.moreAboutSection,
      children: [
        SettingsActionTile(
          icon: Icons.favorite_outline_rounded,
          title: strings.moreAboutApp,
          subtitle: strings.moreAboutHint,
          onTap: () => showMoreInfoSheet(
            context,
            title: strings.moreAboutApp,
            body: strings.moreAboutBody,
          ),
        ),
        SettingsActionTile(
          icon: Icons.shield_outlined,
          title: strings.morePrivacy,
          subtitle: strings.morePrivacyHint,
          onTap: () => showMoreInfoSheet(
            context,
            title: strings.morePrivacy,
            body: strings.morePrivacyBody,
          ),
        ),
        SettingsInfoRow(
          icon: Icons.info_outline_rounded,
          label: strings.moreVersion,
          value: strings.versionLabel,
          ltr: true,
        ),
      ],
    );
  }
}
