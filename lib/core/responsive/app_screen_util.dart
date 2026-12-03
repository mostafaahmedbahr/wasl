import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Responsive baseline for the whole app, shared by `app.dart` and tests.
///
/// The 390 × 844 design canvas matches the former `ScreenUtils` baseline.
/// Font sizes follow the shortest-side scale clamped to 0.82–1.3 so phones
/// stay proportional, tablets never explode and small devices stay readable.
abstract final class AppScreenUtil {
  static const Size designSize = Size(390, 844);
  static const double _minFontScale = 0.82;
  static const double _maxFontScale = 1.3;

  static double fontSizeResolver(num fontSize, ScreenUtil instance) {
    final scale = math
        .min(instance.scaleWidth, instance.scaleHeight)
        .clamp(_minFontScale, _maxFontScale);
    return fontSize * scale;
  }

  /// Wraps [child] in a [ScreenUtilInit] configured with the app baseline.
  static Widget init({required Widget child}) {
    return ScreenUtilInit(
      designSize: designSize,
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: fontSizeResolver,
      child: child,
    );
  }
}
