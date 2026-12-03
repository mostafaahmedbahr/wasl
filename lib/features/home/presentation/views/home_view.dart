import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';

import '../../../bottom_nav/presentation/bottom_nav_strings.dart';

/// Donor home screen of the bottom-nav layout phase.
///
/// Text-only placeholder until the personalized feed lands.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Center(
      child: Text(
        strings.bottomNavHome,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 24.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
