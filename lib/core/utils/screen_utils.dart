import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Converts design-space measurements into the current viewport.
///
/// The scale comes from the shortest side against a 390 × 844 design canvas
/// and is clamped, so phones stay proportional, tablets never explode, and
/// small devices keep readable touch targets.
@immutable
class ScreenUtils {
  const ScreenUtils._({
    required this.size,
    required this.safePadding,
    required this.pixelRatio,
  });

  factory ScreenUtils.of(BuildContext context) {
    final media = MediaQuery.of(context);
    return ScreenUtils._(
      size: media.size,
      safePadding: media.padding,
      pixelRatio: media.devicePixelRatio,
    );
  }

  static const double designWidth = 390;
  static const double designHeight = 844;
  static const double _minScale = 0.82;
  static const double _maxScale = 1.3;

  final Size size;
  final EdgeInsets safePadding;
  final double pixelRatio;

  double get width => size.width;
  double get height => size.height;

  /// `1.0` on the design canvas.
  double get factor => math
      .min(width / designWidth, height / designHeight)
      .clamp(_minScale, _maxScale)
      .toDouble();

  bool get isCompact => width < 360;
  bool get isTablet => size.shortestSide >= 600;
  bool get isLandscape => width > height;

  /// Scales any design-space value: lengths, radii and spacings.
  double scale(num value) => (value * factor).toDouble();

  /// Horizontal measurement alias.
  double w(num value) => scale(value);

  /// Vertical measurement alias.
  double h(num value) => scale(value);

  /// Font-size alias. System text scaling is applied by Flutter on top.
  double sp(num value) => scale(value);

  /// Comfortable page gutter: wider on tablets for shorter line lengths.
  double get pagePadding => scale(isTablet ? 48 : 24);

  EdgeInsets get pageInsets =>
      EdgeInsets.symmetric(horizontal: pagePadding, vertical: scale(24));
}
