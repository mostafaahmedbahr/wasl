import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/widgets/section_card.dart';
import 'package:wasl/core/widgets/settings_tiles.dart';
import 'package:wasl/features/profile/presentation/profile_strings.dart';

/// Read-only profile details for the signed-in account.
class ProfileDetailsCard extends StatelessWidget {
  const ProfileDetailsCard({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;

    final organizationName = isArabic
        ? user.organizationNameAr ?? user.organizationNameEn
        : user.organizationNameEn ?? user.organizationNameAr;
    final governorateLabel = RegistrationCatalog.governorateLabel(
      user.governorate,
      isArabic,
    );
    final areaLabel = RegistrationCatalog.areaLabel(
      user.governorate,
      user.area,
      isArabic,
    );

    final rows = <Widget>[
      if (user.phoneMasked != null)
        SettingsInfoRow(
          icon: Icons.phone_outlined,
          label: strings.profilePhone,
          value: user.phoneMasked!,
          ltr: true,
        ),
      if (governorateLabel.isNotEmpty)
        SettingsInfoRow(
          icon: Icons.map_outlined,
          label: strings.profileGovernorate,
          value: governorateLabel,
        ),
      if (areaLabel.isNotEmpty)
        SettingsInfoRow(
          icon: Icons.location_city_rounded,
          label: strings.profileArea,
          value: areaLabel,
        ),
      if (user.isDonor && user.dateOfBirth != null)
        SettingsInfoRow(
          icon: Icons.cake_outlined,
          label: strings.profileDateOfBirth,
          value: _formatDate(user.dateOfBirth!),
          ltr: true,
        ),
      if (user.isDonor && user.gender != null)
        SettingsInfoRow(
          icon: Icons.wc_rounded,
          label: strings.profileGender,
          value: user.gender == Gender.male
              ? strings.profileMale
              : strings.profileFemale,
        ),
      if (user.isDonor)
        SettingsInfoRow(
          icon: Icons.visibility_outlined,
          label: strings.profileDonationVisibility,
          value: user.showNameInDonations
              ? strings.profileNameShown
              : strings.profileNameHidden,
        ),
      if (user.isCharity && organizationName != null)
        SettingsInfoRow(
          icon: Icons.business_outlined,
          label: strings.profileOrganization,
          value: organizationName,
        ),
      if (user.isCharity && user.organizationContactEmail != null)
        SettingsInfoRow(
          icon: Icons.alternate_email_rounded,
          label: strings.profileOrganizationContact,
          value: user.organizationContactEmail!,
          ltr: true,
        ),
      if (user.isCharity && user.organizationAddress != null)
        SettingsInfoRow(
          icon: Icons.place_outlined,
          label: strings.profileOrganizationAddress,
          value: user.organizationAddress!,
        ),
    ];

    if (rows.isEmpty) {
      rows.add(
        SettingsInfoRow(
          icon: Icons.person_outline_rounded,
          label: strings.profileTitle,
          value: strings.profileNoDetails,
        ),
      );
    }

    return SectionCard(
      title: strings.profileTitle,
      children: [
        ...rows,
        if (user.isDonor)
          _InterestsRow(interests: user.donorInterests, isArabic: isArabic),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}

class _InterestsRow extends StatelessWidget {
  const _InterestsRow({required this.interests, required this.isArabic});

  final List<String> interests;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = context.strings;

    final labels = interests
        .map((id) => RegistrationCatalog.aidTypeLabel(id, isArabic))
        .where((label) => label.isNotEmpty)
        .toList(growable: false);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: screen.scale(14),
        vertical: screen.scale(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.profileInterests,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: screen.sp(12),
            ),
          ),
          SizedBox(height: screen.scale(8)),
          if (labels.isEmpty)
            Text(
              strings.profileNoInterests,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontSize: screen.sp(12.5),
              ),
            )
          else
            Wrap(
              spacing: screen.scale(7),
              runSpacing: screen.scale(7),
              children: [
                for (final label in labels)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: screen.scale(10),
                      vertical: screen.scale(5),
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(screen.scale(30)),
                      border: Border.all(
                        color: colorScheme.primary.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Text(
                      label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontSize: screen.sp(11.5),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
