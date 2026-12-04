import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';

/// A lightweight, dependency-free toast that drops in from the top of the
/// screen and dismisses itself.
///
/// It is inserted into the root overlay so it stays visible across navigation
/// (for example while the login screen swaps to the signed-in shell).
abstract final class AppToast {
  static OverlayEntry? _current;

  /// Shows [message] at the top of the screen, replacing any visible toast.
  static void show(
    BuildContext context, {
    required String message,
    IconData icon = Icons.check_circle_rounded,
    Duration duration = const Duration(seconds: 3),
    bool isError = false,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _current?.remove();
    _current = null;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _AppToastCard(
        message: message,
        icon: icon,
        isError: isError,
        duration: duration,
        onDismissed: () {
          if (identical(_current, entry)) _current = null;
          if (entry.mounted) entry.remove();
        },
      ),
    );

    _current = entry;
    overlay.insert(entry);
  }

  /// Error variant of [show]: red accent, error icon, and a longer default
  /// duration so the message can be read.
  static void error(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 5),
  }) => show(
    context,
    message: message,
    icon: Icons.error_outline_rounded,
    duration: duration,
    isError: true,
  );

  /// Removes the visible toast, if any.
  static void hide() {
    _current?.remove();
    _current = null;
  }
}

class _AppToastCard extends StatefulWidget {
  const _AppToastCard({
    required this.message,
    required this.icon,
    required this.isError,
    required this.duration,
    required this.onDismissed,
  });

  final String message;
  final IconData icon;
  final bool isError;
  final Duration duration;
  final VoidCallback onDismissed;

  @override
  State<_AppToastCard> createState() => _AppToastCardState();
}

class _AppToastCardState extends State<_AppToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
  );
  late final Animation<Offset> _slide =
      Tween<Offset>(begin: const Offset(0, -1.4), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        ),
      );

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(widget.duration, _dismiss);
  }

  Future<void> _dismiss() async {
    _timer?.cancel();
    _timer = null;
    if (!mounted) return;

    await _controller.reverse();
    if (mounted) widget.onDismissed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final accent = widget.isError ? AppColors.error : AppColors.primary;

    return Positioned(
      top: topInset + 10.r,
      left: 16.r,
      right: 16.r,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _controller,
          child: Semantics(
            liveRegion: true,
            label: widget.message,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.r, vertical: 12.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: accent.withValues(alpha: 0.22)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 24.r,
                      offset: Offset(0, 10.r),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34.r,
                      height: 34.r,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(widget.icon, size: 20.r, color: accent),
                    ),
                    SizedBox(width: 10.r),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ),
                    SizedBox(width: 6.r),
                    GestureDetector(
                      onTap: _dismiss,
                      behavior: HitTestBehavior.opaque,
                      child: Icon(
                        Icons.close_rounded,
                        size: 17.r,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
