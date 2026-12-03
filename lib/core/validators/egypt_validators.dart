/// Egypt-specific identifiers: mobile numbers and national IDs.
library;

import 'package:wasl/core/catalog/egypt_locations.dart';
import 'package:wasl/core/validators/input_validators.dart';

/// Normalizes local and international Egyptian mobile formats to `01XXXXXXXXX`.
///
/// Accepts `01012345678`, `+20 101 234 5678`, `0020 101 234 5678` and the
/// bare national form `1012345678`.
String normalizeEgyptianPhone(String value) {
  var digits = digitsOnly(value);

  if (digits.startsWith('00')) digits = digits.substring(2);
  if (digits.startsWith('20') && digits.length > 10) {
    digits = digits.substring(2);
  }
  if (digits.length == 10 && digits.startsWith('1')) {
    digits = '0$digits';
  }
  return digits;
}

/// Egyptian mobile numbers: 11 digits starting with 010/011/012/015.
bool isEgyptianMobile(String value) {
  return RegExp(r'^01[0-25]\d{8}$').hasMatch(normalizeEgyptianPhone(value));
}

/// Converts Arabic-Indic / Persian digits to ASCII and drops separators, so
/// `٢٩٠٠١٠١...` and `2900-101...` normalize to the same 14 digits.
String normalizeNationalId(String value) {
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(rune - 0x0660 + 0x30);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(rune - 0x06F0 + 0x30);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return digitsOnly(buffer.toString());
}

/// Extracts the date of birth encoded in an Egyptian national ID.
///
/// The first digit is the century (`2` → 1900s, `3` → 2000s) followed by
/// `YYMMDD`. Returns `null` when the value is not a valid 14-digit ID or the
/// encoded date is not a real past date.
DateTime? dateOfBirthFromNationalId(String value) {
  final digits = normalizeNationalId(value);
  if (digits.length != 14) return null;

  final century = switch (digits[0]) {
    '2' => 1900,
    '3' => 2000,
    _ => null,
  };
  if (century == null) return null;

  final year = century + int.parse(digits.substring(1, 3));
  final month = int.parse(digits.substring(3, 5));
  final day = int.parse(digits.substring(5, 7));

  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  if (date.isAfter(DateTime.now())) return null;

  return date;
}

/// Egyptian national IDs are 14 digits with a valid century, birth date and
/// governorate code. The final check digit is not verified locally.
bool isValidEgyptianNationalId(String value) {
  final digits = normalizeNationalId(value);
  if (digits.length != 14) return false;
  if (dateOfBirthFromNationalId(digits) == null) return false;

  final code = digits.substring(7, 9);
  return code == EgyptLocations.bornAbroadCode ||
      EgyptLocations.byNationalIdCode(code) != null;
}

/// The last four digits are the only part safe to display in lists.
String nationalIdLast4(String value) {
  final digits = normalizeNationalId(value);
  return digits.length >= 4 ? digits.substring(digits.length - 4) : '';
}

/// Masks all but the last four digits.
String maskedNationalId(String value) {
  final last4 = nationalIdLast4(value);
  return last4.isEmpty ? '' : '••••••••••$last4';
}

/// The 13th digit (index 12) is odd for males and even for females.
bool? isMaleFromNationalId(String value) {
  final digits = normalizeNationalId(value);
  if (digits.length != 14) return null;
  return int.parse(digits[12]).isOdd;
}
