import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../lang/ui_strings.dart';

extension UiContextX on BuildContext {
  UiStrings get ui => UiStrings(strings.isArabic);

  /// For callbacks/event handlers, where watch is not allowed.
  UiStrings get uiNow => UiStrings(stringsNow.isArabic);
}