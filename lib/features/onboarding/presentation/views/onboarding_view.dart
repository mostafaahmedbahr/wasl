import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/onboarding_cubit.dart';
import '../cubit/onboarding_state.dart';
import '../models/onboarding_page_data.dart';
import '../models/onboarding_pages.dart';
import '../widgets/onboarding_actions.dart';
import '../widgets/onboarding_background.dart';
import '../widgets/onboarding_done.dart';
import '../widgets/onboarding_header.dart';
import '../widgets/onboarding_indicator.dart';
import '../widgets/onboarding_slide.dart';

/// Three-slide first-run experience with swipe, skip and finish actions.
///
/// Leave [nextBuilder] null to end on the branded completion panel. Passing a
/// builder replaces the onboarding with that screen as soon as the user
/// finishes or skips.
class OnboardingView extends StatelessWidget {
  const OnboardingView({this.nextBuilder, this.onFinished, super.key});

  final WidgetBuilder? nextBuilder;

  /// Called once when the user finishes or skips (e.g. to remember that the
  /// intro was seen).
  final Future<void> Function()? onFinished;

  @override
  Widget build(BuildContext context) {
    final pages = buildOnboardingPages(context.strings);

    return BlocProvider(
      create: (_) => OnboardingCubit(pageCount: pages.length),
      child: _OnboardingScreen(
        pages: pages,
        nextBuilder: nextBuilder,
        onFinished: onFinished,
      ),
    );
  }
}

class _OnboardingScreen extends StatefulWidget {
  const _OnboardingScreen({
    required this.pages,
    required this.nextBuilder,
    required this.onFinished,
  });

  final List<OnboardingPageData> pages;
  final WidgetBuilder? nextBuilder;
  final Future<void> Function()? onFinished;

  @override
  State<_OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<_OnboardingScreen> {
  final PageController _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    // Fire and forget: storage must never hold the user on the intro.
    widget.onFinished?.call();
    final next = widget.nextBuilder;
    if (next == null) {
      context.read<OnboardingCubit>().complete();
      return;
    }

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: next));
  }

  void _replay() {
    context.read<OnboardingCubit>().replay();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.hasClients) _controller.jumpToPage(0);
    });
  }

  void _syncPage(OnboardingState state) {
    if (!_controller.hasClients) return;

    final currentPage = _controller.page?.round();
    if (currentPage == state.index) return;

    _controller.animateToPage(
      state.index,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listenWhen: (previous, current) => previous.index != current.index,
      listener: (context, state) => _syncPage(state),
      builder: (context, state) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: AppColors.splashBottom,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
          child: Scaffold(
            backgroundColor: AppColors.splashTop,
            body: Stack(
              fit: StackFit.expand,
              children: [
                const OnboardingBackground(),
                SafeArea(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: state.isComplete
                        ? OnboardingDone(
                            key: const ValueKey('onboarding-done'),
                            onReplay: _replay,
                          )
                        : _buildCarousel(context, state),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCarousel(BuildContext context, OnboardingState state) {
    return Column(
      key: const ValueKey('onboarding-carousel'),
      children: [
        OnboardingHeader(onSkip: _finish),
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.pages.length,
            onPageChanged: (index) =>
                context.read<OnboardingCubit>().goTo(index),
            itemBuilder: (context, index) => OnboardingSlide(
              page: widget.pages[index],
              step: index + 1,
              total: widget.pages.length,
            ),
          ),
        ),
        OnboardingIndicator(index: state.index, count: state.pageCount),
        OnboardingActions(
          canGoBack: !state.isFirst,
          isLast: state.isLast,
          onBack: () => context.read<OnboardingCubit>().back(),
          onAdvance: () => context.read<OnboardingCubit>().next(),
          onFinish: _finish,
        ),
      ],
    );
  }
}
