import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/core/lang/app_strings.dart';

/// "1500 ج.م" (no decimals for whole amounts); "-" sign kept.
String formatCaseAmount(
  double? value,
  AppStrings strings, {
  bool withCurrency = true,
}) {
  if (value == null) return strings.addCaseNotProvided;
  final formatted = value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
  return withCurrency ? '$formatted ${strings.addCaseCurrency}' : formatted;
}
