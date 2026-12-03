import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Displays a collapsible list of all Egyptian governorates with their cities.
/// Each governorate expands to show its cities (and an "Other" option).
class GovernoratesList extends StatelessWidget {
  const GovernoratesList({super.key});

  // Arabic labels for the requirement keys (reused from password widget logic)
  static String _arabicRequirement(String key) {
    switch (key) {
      case 'req_min_length':
        return '8 أحرف على الأقل';
      case 'req_uppercase':
        return 'حرف كبير';
      case 'req_lowercase':
        return 'حرف صغير';
      case 'req_number':
        return 'رقم';
      case 'req_special':
        return 'رمز خاص';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: RegistrationCatalog.governorates.map((governorate) {
        final cities = RegistrationCatalog.areasFor(governorate.id);
        final governorateLabel = governorate.label(isArabic);

        return ExpansionTile(
          title: Text(
            governorateLabel,
            style: TextStyle(
              fontSize: context.screen.sp(14),
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
            ),
          ),
          initiallyExpanded: false,
          children: [
            // Cities for this governorate
            ...cities.map((city) {
              final cityLabel = city.label(isArabic);
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    // Circle indicator
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.onSplashMuted.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        cityLabel,
                        style: TextStyle(
                          fontSize: context.screen.sp(12),
                          color: AppColors.onSplash,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            // "Other" option
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.onSplashMuted.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      isArabic ? 'أخرى' : 'Other',
                      style: TextStyle(
                        fontSize: context.screen.sp(12),
                        color: AppColors.onSplashMuted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}