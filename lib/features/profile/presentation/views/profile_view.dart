import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/features/profile/presentation/profile_strings.dart';
import 'package:wasl/features/profile/presentation/widgets/profile_details_card.dart';
import 'package:wasl/features/profile/presentation/widgets/profile_hero_card.dart';
import 'package:wasl/features/profile/presentation/widgets/profile_status_notice.dart';

/// Read-only account profile opened from the more tab.
class ProfileView extends StatelessWidget {
  const ProfileView({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.profileTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            screen.pagePadding,
            screen.scale(18),
            screen.pagePadding,
            screen.scale(28),
          ),
          children: [
            ProfileHeroCard(user: user),
            SizedBox(height: screen.scale(20)),
            ProfileDetailsCard(user: user),
            if (user.isCharity) ...[
              SizedBox(height: screen.scale(14)),
              ProfileStatusNotice(
                title: user.isCharityPending
                    ? strings.profilePendingTitle
                    : strings.profileApprovedTitle,
                body: user.isCharityPending
                    ? strings.profilePendingBody
                    : strings.profileApprovedBody,
                approved: !user.isCharityPending,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
