import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/config/app_config.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/services/link_opener.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/section_card.dart';
import 'package:wasl/core/widgets/settings_tiles.dart';
import 'package:wasl/core/lang/more_strings.dart';
import 'package:wasl/features/more/presentation/widgets/more_info_sheet.dart';

/// App information, the hosted privacy policy and the build version.
class MoreAboutCard extends StatelessWidget {
  const MoreAboutCard({super.key});

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    final opened = await sl<LinkOpener>().open(
      Uri.parse(AppConfig.privacyPolicyUrl),
    );
    if (opened || !context.mounted) return;
    AppToast.error(context, message: context.stringsNow.morePrivacyOpenFailed);
  }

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
          trailing: Icon(
            Icons.open_in_new_rounded,
            size: 18.r,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          onTap: () => _openPrivacyPolicy(context),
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
