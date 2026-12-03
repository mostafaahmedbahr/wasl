import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/widgets/section_card.dart';
import 'package:wasl/core/widgets/settings_tiles.dart';
import 'package:wasl/features/more/presentation/more_strings.dart';
import 'package:wasl/features/profile/presentation/views/profile_view.dart';

/// Entry point to the profile feature from the more tab.
class MoreProfileLink extends StatelessWidget {
  const MoreProfileLink({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return SectionCard(
      title: strings.moreAccountSection,
      children: [
        SettingsActionTile(
          icon: Icons.person_outline_rounded,
          title: strings.moreProfileLinkTitle,
          subtitle: strings.moreProfileLinkHint,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => ProfileView(user: user)),
          ),
        ),
      ],
    );
  }
}
