import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/features/more/presentation/more_strings.dart';
import 'package:wasl/features/more/presentation/widgets/more_about_card.dart';
import 'package:wasl/features/more/presentation/widgets/more_preferences_card.dart';
import 'package:wasl/features/more/presentation/widgets/more_profile_link.dart';
import 'package:wasl/features/more/presentation/widgets/more_sign_out_button.dart';

/// Account navigation, preferences and session actions for the signed-in user.
class MoreView extends StatelessWidget {
  const MoreView({
    required this.user,
    this.onSignOut,
    this.isSigningOut = false,
    this.signOutErrorCode,
    super.key,
  });

  final AppUser user;
  final VoidCallback? onSignOut;
  final bool isSigningOut;
  final String? signOutErrorCode;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          screen.pagePadding,
          screen.scale(18),
          screen.pagePadding,
          screen.scale(28),
        ),
        children: [
          _MoreHeader(title: strings.moreTitle, subtitle: strings.moreSubtitle),
          SizedBox(height: screen.scale(18)),
          MoreProfileLink(user: user),
          SizedBox(height: screen.scale(22)),
          const MorePreferencesCard(),
          SizedBox(height: screen.scale(22)),
          const MoreAboutCard(),
          SizedBox(height: screen.scale(24)),
          MoreSignOutButton(
            onSignOut: onSignOut,
            isSigningOut: isSigningOut,
            errorCode: signOutErrorCode,
          ),
        ],
      ),
    );
  }
}

class _MoreHeader extends StatelessWidget {
  const _MoreHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colorScheme.onSurface,
              fontSize: screen.sp(23),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(height: screen.scale(4)),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontSize: screen.sp(12.5),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
