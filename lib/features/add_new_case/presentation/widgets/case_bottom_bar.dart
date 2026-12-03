import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';

/// Sticky previous/next action bar for the case wizard.
class CaseBottomBar extends StatelessWidget {
  const CaseBottomBar({
    required this.onBack,
    required this.onNext,
    required this.isReview,
    this.isSaving = false,
    this.backEnabled = true,
    super.key,
  });

  final VoidCallback onBack;
  final VoidCallback onNext;
  final bool isReview;
  final bool isSaving;
  final bool backEnabled;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final screen = context.screen;
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.fromLTRB(
        screen.scale(16),
        screen.scale(10),
        screen.scale(16),
        screen.scale(10),
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.zero,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isSaving || !backEnabled ? null : onBack,
                style: OutlinedButton.styleFrom(
                  minimumSize: Size.fromHeight(screen.scale(50)),
                  foregroundColor: AppColors.text,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screen.scale(15)),
                  ),
                  textStyle: TextStyle(
                    fontSize: screen.sp(13.5),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(strings.addCasePrevious),
              ),
            ),
            SizedBox(width: screen.scale(10)),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: isSaving ? null : onNext,
                style: FilledButton.styleFrom(
                  minimumSize: Size.fromHeight(screen.scale(50)),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primary.withValues(
                    alpha: 0.45,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screen.scale(15)),
                  ),
                  textStyle: TextStyle(
                    fontSize: screen.sp(13.5),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: isSaving
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: screen.scale(17),
                            height: screen.scale(17),
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: screen.scale(8)),
                          Text(strings.addCaseSaving),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isReview) ...[
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: screen.scale(18),
                            ),
                            SizedBox(width: screen.scale(7)),
                          ],
                          Text(
                            isReview ? strings.addCaseSave : strings.addCaseNext,
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
