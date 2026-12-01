import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

/// Maps a category key to a consistent icon/tone across both surfaces.
abstract final class CategoryStyle {
  static IconData icon(String key) => switch (key) {
        'food' => Icons.restaurant_outlined,
        'shelter' => Icons.home_outlined,
        'medical' => Icons.medical_services_outlined,
        'education' => Icons.school_outlined,
        'cash' => Icons.account_balance_wallet_outlined,
        _ => Icons.apps_outlined,
      };

  static Color tone(String key) => switch (key) {
        'food' => const Color(0xFFB26A00),
        'shelter' => WaslColors.primary,
        'medical' => const Color(0xFF2A6F97),
        'education' => const Color(0xFF6A4C93),
        'cash' => WaslColors.accent,
        _ => WaslColors.primary,
      };
}
