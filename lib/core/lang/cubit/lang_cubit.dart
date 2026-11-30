import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'lang_state.dart';

/// Shared language cubit driving locale and RTL/LTR direction.
class LangCubit extends Cubit<LangState> {
  LangCubit() : super(const LangState(Locale('ar')));

  void setLocale(Locale locale) => emit(LangState(locale));

  void toggle() => emit(LangState(state.isArabic ? const Locale('en') : const Locale('ar')));
}
