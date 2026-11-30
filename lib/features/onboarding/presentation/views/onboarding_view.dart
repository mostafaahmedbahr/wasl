import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/lang/app_strings.dart';
import '../../../../core/lang/cubit/lang_cubit.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/wasl_background.dart';
import '../../data/repos/onboarding_repository.dart';
import '../cubit/onboarding_cubit.dart';
import '../states/onboarding_state.dart';
import '../widgets/onboarding_slide.dart';

/// Three-slide first-run experience with skip and finish actions.
class OnboardingView extends StatefulWidget {
  const OnboardingView({required this.nextBuilder, super.key});

  final WidgetBuilder nextBuilder;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final slides = _slides(strings);

    return BlocProvider<OnboardingCubit>(
      create: (_) => OnboardingCubit(context.read<OnboardingRepository>()),
      child: BlocConsumer<OnboardingCubit, OnboardingState>(
        listener: (context, state) {
          if (state.status != OnboardingStatus.done) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: widget.nextBuilder),
          );
        },
        builder: (context, state) {
          final cubit = context.read<OnboardingCubit>();
          final isLast = state.pageIndex == slides.length - 1;

          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: Text(strings.appName),
              actions: [
                TextButton(
                  onPressed: state.status == OnboardingStatus.active
                      ? cubit.complete
                      : null,
                  child: Text(strings.onboardingSkip),
                ),
                IconButton(
                  tooltip: strings.switchLanguage,
                  icon: const Icon(Icons.language_outlined),
                  onPressed: () => context.read<LangCubit>().toggle(),
                ),
              ],
            ),
            body: WaslBackground(
              child: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: PageView(
                        controller: _controller,
                        onPageChanged: cubit.showPage,
                        children: slides,
                      ),
                    ),
                    _pageIndicator(state.pageIndex, slides.length),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                      child: Row(
                        children: [
                          if (state.pageIndex > 0)
                            OutlinedButton(
                              onPressed: state.status == OnboardingStatus.active
                                  ? () => _moveTo(context, state.pageIndex - 1)
                                  : null,
                              child: Text(strings.back),
                            )
                          else
                            const SizedBox.shrink(),
                          const Spacer(),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(120, 54),
                            ),
                            onPressed: state.status == OnboardingStatus.active
                                ? () => _advance(context, isLast)
                                : null,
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
            ),
          );
        },
      ),
    );
  }

  List<OnboardingSlide> _slides(AppStrings strings) => [
    OnboardingSlide(
      icon: Icons.volunteer_activism_outlined,
      title: strings.onboardingTitle1,
      body: strings.onboardingBody1,
    ),
    OnboardingSlide(
      icon: Icons.privacy_tip_outlined,
      title: strings.onboardingTitle2,
      body: strings.onboardingBody2,
    ),
    OnboardingSlide(
      icon: Icons.favorite_outline,
      title: strings.onboardingTitle3,
      body: strings.onboardingBody3,
    ),
  ];

  Widget _pageIndicator(int index, int count) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: List.generate(count, (dotIndex) {
      final active = dotIndex == index;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(horizontal: 5),
        width: active ? 22 : 7,
        height: 7,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: active
              ? WaslColors.primary
              : WaslColors.primary.withValues(alpha: 0.22),
        ),
      );
    }),
  );

  void _moveTo(BuildContext context, int index) {
    context.read<OnboardingCubit>().showPage(index);
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _advance(BuildContext context, bool isLast) {
    final cubit = context.read<OnboardingCubit>();
    if (isLast) {
      cubit.complete();
      return;
    }
    _moveTo(context, cubit.state.pageIndex + 1);
  }
}
