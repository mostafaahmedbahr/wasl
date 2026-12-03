/// Pure input checks shared by the login and registration forms.
library;

bool looksLikeEmail(String value) {
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
}

/// Normalizes local and international Egyptian mobile formats to `01XXXXXXXXX`.
///
/// Accepts `01012345678`, `+20 101 234 5678`, `0020 101 234 5678` and the
/// bare national form `1012345678`.
String normalizeEgyptianPhone(String value) {
  var digits = value.replaceAll(RegExp(r'\D'), '');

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

/// Websites and social pages must be absolute `http`/`https` URLs.
bool looksLikeHttpUrl(String value) {
  final uri = Uri.tryParse(value.trim());
  return uri != null &&
      uri.hasScheme &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}

/// Bank account numbers are stored as digits and need at least 8 of them.
String normalizeBankAccountNumber(String value) =>
    value.replaceAll(RegExp(r'\D'), '');

bool isValidBankAccountNumber(String value) =>
    normalizeBankAccountNumber(value).length >= 8;

/***
  Strong password validation:
  - At least 8 characters
  - At least 1 uppercase letter
  - At least 1 lowercase letter
  - At least 1 number
  - At least 1 special character
*/
bool isStrongPassword(String value) {
  final password = value.trim();
  if (password.length < 8) return false;
  if (!RegExp(r'[A-Z]').hasMatch(password)) return false;
  if (!RegExp(r'[a-z]').hasMatch(password)) return false;
  if (!RegExp(r'[0-9]').hasMatch(password)) return false;
  if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) return false;
  return true;
}
