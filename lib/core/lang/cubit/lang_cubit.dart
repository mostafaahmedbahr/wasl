import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../lang_store.dart';
import 'lang_state.dart';

/// Owns the active locale and saves each change through [store].
class LangCubit extends Cubit<LangState> {
  LangCubit({Locale initial = const Locale('ar'), this._store})
    : super(LangState(locale: initial));

  final LangStore? _store;

  void setLocale(Locale locale) {
    if (locale == state.locale) return;
    emit(LangState(locale: locale));
    _store?.save(locale);
  }

  void toggle() {
    setLocale(state.isArabic ? const Locale('en') : const Locale('ar'));
  }
}
