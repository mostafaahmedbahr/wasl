import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../lang/app_strings.dart';
import '../lang/cubit/lang_cubit.dart';

extension AppContextX on BuildContext {
  /// Localized copy that rebuilds when the locale changes.
  AppStrings get strings => watch<LangCubit>().state.strings;

  /// Localized copy for callbacks, where `watch` is not allowed.
  AppStrings get stringsNow => read<LangCubit>().state.strings;

  TextDirection get direction => watch<LangCubit>().state.direction;

  /// True on tablets and large windows (shortest side ≥ 600 logical px).
  bool get isTablet => MediaQuery.sizeOf(this).shortestSide >= 600;

  /// Comfortable page gutter: wider on tablets for shorter line lengths.
  double get pagePadding => (isTablet ? 48 : 24).r;

  EdgeInsets get pageInsets =>
      EdgeInsets.symmetric(horizontal: pagePadding, vertical: 24.r);
}
