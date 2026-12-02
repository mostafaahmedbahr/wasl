import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../lang/app_strings.dart';
import '../lang/cubit/lang_cubit.dart';
import '../utils/screen_utils.dart';

extension AppContextX on BuildContext {
  /// Localized copy that rebuilds when the locale changes.
  AppStrings get strings => watch<LangCubit>().state.strings;

  /// Localized copy for callbacks, where `watch` is not allowed.
  AppStrings get stringsNow => read<LangCubit>().state.strings;

  TextDirection get direction => watch<LangCubit>().state.direction;

  ScreenUtils get screen => ScreenUtils.of(this);
}
