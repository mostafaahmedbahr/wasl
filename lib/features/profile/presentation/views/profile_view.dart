import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    final strings = context.strings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.profileTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            context.pagePadding,
            18.r,
            context.pagePadding,
            28.r,
          ),
          children: [
            ProfileHeroCard(user: user),
            SizedBox(height: 20.r),
            ProfileDetailsCard(user: user),
            if (user.isCharity) ...[
              SizedBox(height: 14.r),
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
