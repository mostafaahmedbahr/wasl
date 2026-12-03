import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';

import '../../../bottom_nav/presentation/bottom_nav_strings.dart';

/// More screen of the bottom-nav layout phase.
///
/// Text-only placeholder until the more menu lands.
class MoreView extends StatelessWidget {
  const MoreView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final screen = context.screen;

    return Center(
      child: Text(
        strings.bottomNavMore,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: screen.sp(24),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
