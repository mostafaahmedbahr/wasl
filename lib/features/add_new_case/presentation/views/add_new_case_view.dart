import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';

import '../../../bottom_nav/presentation/bottom_nav_strings.dart';

/// Add-new-case screen of the bottom-nav layout phase.
///
/// Text-only placeholder until the case creation flow lands.
class AddNewCaseView extends StatelessWidget {
  const AddNewCaseView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final screen = context.screen;

    return Center(
      child: Text(
        strings.bottomNavAddNewCase,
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
