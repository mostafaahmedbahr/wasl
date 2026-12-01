import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../lang/ui_strings.dart';

extension UiContextX on BuildContext {
  UiStrings get ui => UiStrings(strings.isArabic);
}