/// Pure checks used by the add-case form.
library;

/// Keeps only digits from a user-entered value.
String digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

/// Extracts the date of birth encoded in an Egyptian national ID.
///
/// The first digit is the century (`2` → 1900s, `3` → 2000s) followed by
/// `YYMMDD`. Returns `null` when the value is not a valid 14-digit ID or the
/// encoded date is not a real past date.
DateTime? dateOfBirthFromNationalId(String value) {
  final digits = digitsOnly(value);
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
  final digits = digitsOnly(value);
  if (digits.length != 14) return false;
  if (dateOfBirthFromNationalId(digits) == null) return false;

  final governorate = int.parse(digits.substring(7, 9));
  return (governorate >= 1 && governorate <= 35) || governorate == 88;
}

/// The last four digits are the only part safe to display in lists.
String nationalIdLast4(String value) {
  final digits = digitsOnly(value);
  return digits.length >= 4 ? digits.substring(digits.length - 4) : '';
}

/// Masks all but the last four digits.
String maskedNationalId(String value) {
  final last4 = nationalIdLast4(value);
  return last4.isEmpty ? '' : '••••••••••$last4';
}

/// The 13th digit (index 12) is odd for males and even for females.
bool? isMaleFromNationalId(String value) {
  final digits = digitsOnly(value);
  if (digits.length != 14) return null;
  return int.parse(digits[12]).isOdd;
}

int? parseCount(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  return int.tryParse(text);
}

double? parseAmount(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  return double.tryParse(text);
}

/// `YYYY-MM-DD` for Firestore and stable display.
String formatDateOnly(DateTime? date) {
  if (date == null) return '';
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

/// `DD/MM/YYYY` for the Arabic-first UI.
String formatDisplayDate(DateTime? date) {
  if (date == null) return '';
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year.toString().padLeft(4, '0')}';
}
