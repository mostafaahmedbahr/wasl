import 'package:flutter/material.dart';

import '../widgets/onboarding_actions.dart';
import '../widgets/onboarding_background.dart';
import '../widgets/onboarding_header.dart';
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
    final isLast = _pageIndex == _slides.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          const OnboardingBackground(),
          SafeArea(
            child: Column(
              children: [
                OnboardingHeader(onSkip: _finish),
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (index) =>
                        setState(() => _pageIndex = index),
                    children: _slides,
                  ),
                ),
                OnboardingIndicator(index: _pageIndex, count: _slides.length),
                OnboardingActions(
                  canGoBack: _pageIndex > 0,
                  isLast: isLast,
                  onBack: () => _goTo(_pageIndex - 1),
                  onAdvance: () => _goTo(_pageIndex + 1),
                  onFinish: _finish,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
