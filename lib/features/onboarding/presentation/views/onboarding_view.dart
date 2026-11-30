import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../widgets/onboarding_background.dart';
import '../widgets/onboarding_indicator.dart';
import '../widgets/slide_giving.dart';
import '../widgets/slide_impact.dart';
import '../widgets/slide_privacy.dart';

/// Three-slide first-run experience with swipe, skip and finish actions.
class OnboardingView extends StatefulWidget {
  const OnboardingView({required this.nextBuilder, super.key});

  /// Screen shown after the user skips or finishes the onboarding.
  final WidgetBuilder nextBuilder;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _controller = PageController();
  int _pageIndex = 0;

  static const _slides = [SlideGiving(), SlidePrivacy(), SlideImpact()];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= _slides.length) return;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _finish() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: widget.nextBuilder));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isLast = _pageIndex == _slides.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          const OnboardingBackground(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Text(
                        'W A S L',
                        style: TextStyle(
                          color: WaslColors.accent.withValues(alpha: 0.75),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _finish,
                        child: Text(
                          strings.onboardingSkip,
                          style: const TextStyle(
                            color: Color(0xFFD7E3D6),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (index) =>
                        setState(() => _pageIndex = index),
                    children: _slides,
                  ),
                ),
                OnboardingIndicator(index: _pageIndex, count: _slides.length),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 26),
                  child: Row(
                    children: [
                      if (_pageIndex > 0)
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(96, 54),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.28),
                            ),
                            foregroundColor: const Color(0xFFFFF7E4),
                          ),
                          onPressed: () => _goTo(_pageIndex - 1),
                          child: Text(strings.back),
                        ),
                      const Spacer(),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(140, 54),
                          backgroundColor: WaslColors.accent,
                          foregroundColor: const Color(0xFF0A1C12),
                        ),
                        onPressed: () =>
                            isLast ? _finish() : _goTo(_pageIndex + 1),
                        child: Text(
                          isLast
                              ? strings.onboardingGetStarted
                              : strings.onboardingNext,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
