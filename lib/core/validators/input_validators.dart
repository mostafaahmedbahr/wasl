/// Pure, locale-independent input checks shared by every form.
library;

/// Keeps only ASCII digits from a user-entered value.
String digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

bool looksLikeEmail(String value) {
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
}

/// Websites and social pages must be absolute `http`/`https` URLs.
bool looksLikeHttpUrl(String value) {
  final uri = Uri.tryParse(value.trim());
  return uri != null &&
      uri.hasScheme &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}

/// Strong password: at least 8 characters with an uppercase letter, a
/// lowercase letter, a digit and a special character.
bool isStrongPassword(String value) {
  final password = value.trim();
  if (password.length < 8) return false;
  if (!RegExp(r'[A-Z]').hasMatch(password)) return false;
  if (!RegExp(r'[a-z]').hasMatch(password)) return false;
  if (!RegExp(r'[0-9]').hasMatch(password)) return false;
  if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) return false;
  return true;
}

/// Bank account numbers are stored as digits and need at least 8 of them.
String normalizeBankAccountNumber(String value) => digitsOnly(value);

bool isValidBankAccountNumber(String value) =>
    normalizeBankAccountNumber(value).length >= 8;

/// Whole-number fields (counts, ages). Empty input returns `null`.
int? parseCount(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  return int.tryParse(text);
}

/// Money and quantity fields. Empty input returns `null`.
double? parseAmount(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  return double.tryParse(text);
}
