import 'dart:async';

import '../../../../common_imports.dart';
import '../widgets/splash_background.dart';
import '../widgets/splash_brand_mark.dart';
import '../widgets/splash_loading_indicator.dart';
import '../widgets/splash_wordmark.dart';
import '../widgets/splash_motion.dart';

/// Premium branded launch screen.
///
/// Owns the master animation/timer and composes the splash widgets. When
/// [nextBuilder] is supplied, the view replaces itself once the intro ends.
/// It has no auth/feature dependency: the host decides what comes next.
class SplashView extends StatefulWidget {
  const SplashView({
    this.nextBuilder,
    this.duration = const Duration(milliseconds: 2400),
    super.key,
  });

  /// Screen shown after the intro. Pass `null` to keep the splash on screen.
  final WidgetBuilder? nextBuilder;

  /// Total length of the intro animation and the dwell time.
  final Duration duration;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Timer? _navigationTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;

    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final duration = reduceMotion
        ? const Duration(milliseconds: 350)
        : widget.duration;

    _controller = AnimationController(vsync: this, duration: duration)
      ..forward();
    _navigationTimer = Timer(
      duration + const Duration(milliseconds: 140),
      _goNext,
    );
  }

  void _goNext() {
    final next = widget.nextBuilder;
    if (next == null || !mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: next));
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final scale = (MediaQuery.sizeOf(context).shortestSide / 390).clamp(
      0.82,
      1.18,
    );

    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller!,
        builder: (context, _) {
          final progress = _controller!.value;

          return Stack(
            children: [
              SplashBackground(progress: progress),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 28 * scale,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SplashBrandMark(progress: progress, scale: scale),
                        SizedBox(height: 26 * scale),
                        SplashWordmark(
                          progress: progress,
                          scale: scale,
                          name: strings.appName,
                          tagline: strings.tagline,
                          letterSpacing: strings.isArabic ? 0 : 5,
                        ),
                        SizedBox(height: 38 * scale),
                        SplashLoadingIndicator(
                          progress: progress,
                          label: strings.splashLoading,
                          scale: scale,
                        ),
                        SizedBox(height: 34 * scale),
                        Opacity(
                          opacity: splashWindow(progress, 0.7, 1),
                          child: Text(
                            '${AppConfig.appName}  ·  v1.0.0',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.34),
                              fontSize: 10 * scale,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
