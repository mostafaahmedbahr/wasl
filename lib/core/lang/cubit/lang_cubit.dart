import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'lang_state.dart';

/// Owns the active locale. Persist the choice here when settings land.
class LangCubit extends Cubit<LangState> {
  LangCubit() : super(const LangState());

  void setLocale(Locale locale) {
    if (locale == state.locale) return;
    emit(LangState(locale: locale));
  }

  void toggle() {
    setLocale(state.isArabic ? const Locale('en') : const Locale('ar'));
  }
}
