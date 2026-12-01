import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../lang/app_strings.dart';
import '../lang/cubit/lang_cubit.dart';

extension ContextX on BuildContext {
  AppStrings get strings => AppStrings(watch<LangCubit>().state.locale);

  /// For listeners/callbacks, which must not subscribe to providers while
  /// outside the build phase.
  AppStrings get stringsNow => AppStrings(read<LangCubit>().state.locale);

  TextDirection get direction => watch<LangCubit>().state.direction;
}
