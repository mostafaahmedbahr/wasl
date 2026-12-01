import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

abstract final class StatusStyle {
  static Color color(String key) => switch (key) {
        'verified' || 'approved' || 'published' || 'delivered' || 'fulfilled' =>
          WaslColors.primary,
        'new' => const Color(0xFF2A6F97),
        'review' || 'pending' || 'inProgress' => WaslColors.accent,
        'closed' || 'rejected' => WaslColors.muted,
        _ => WaslColors.primary,
      };
}
