import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/splash_cubit.dart';
import '../cubit/splash_state.dart';
import '../widgets/splash_background.dart';
import '../widgets/splash_brand_mark.dart';
import '../widgets/splash_error_notice.dart';
import '../widgets/splash_footer.dart';
import '../widgets/splash_loading_indicator.dart';
import '../widgets/splash_wordmark.dart';

/// Branded launch screen.
///
/// Leave [nextBuilder] null to keep the splash on screen. Passing a builder
/// lets the splash replace itself as soon as the boot state is ready.
class SplashView extends StatelessWidget {
  const SplashView({
    this.nextBuilder,
    this.duration = defaultDuration,
    this.bootstrap,
    super.key,
  });

  static const Duration defaultDuration = AppConfig.splashDuration;

  final WidgetBuilder? nextBuilder;
  final Duration duration;

  /// Work that runs while the splash plays; [nextBuilder] opens only after
  /// it finishes (and the minimum [duration] has passed).
  final Future<void> Function()? bootstrap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final effectiveDuration = reduceMotion
        ? const Duration(milliseconds: 500)
        : duration;

    return BlocProvider(
      create: (_) =>
          SplashCubit(minimumDuration: effectiveDuration, bootstrap: bootstrap)
            ..start(),
      child: _SplashScreen(
        nextBuilder: nextBuilder,
        duration: effectiveDuration,
      ),
    );
  }
}

class _SplashScreen extends StatefulWidget {
  const _SplashScreen({required this.nextBuilder, required this.duration});

  final WidgetBuilder? nextBuilder;
  final Duration duration;

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openNext(BuildContext context) {
    final next = widget.nextBuilder;
    if (next == null || !mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: next));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listenWhen: (previous, current) =>
          previous.status != current.status && current.isReady,
      listener: (context, _) => _openNext(context),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.splashBottom,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: AppColors.splashTop,
          body: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => _SplashBody(progress: _controller.value),
          ),
        ),
      ),
    );
  }
}

class _SplashBody extends StatelessWidget {
  const _SplashBody({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        SplashBackground(progress: progress),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: context.pageInsets,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SplashBrandMark(progress: progress),
                  SizedBox(height: 26.sp),
                  SplashWordmark(progress: progress),
                  SizedBox(height: 38.sp),
                  BlocBuilder<SplashCubit, SplashState>(
                    buildWhen: (previous, current) =>
                        previous.status != current.status,
                    builder: (context, state) => state.hasFailed
                        ? SplashErrorNotice(
                            onRetry: context.read<SplashCubit>().retry,
                          )
                        : SplashLoadingIndicator(progress: progress),
                  ),
                  SizedBox(height: 34.sp),
                  SplashFooter(progress: progress),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
