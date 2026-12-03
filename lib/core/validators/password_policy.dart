import 'package:flutter/foundation.dart';

/// One rule a sign-up password must satisfy. The set below is the whole
/// policy: `isStrongPassword` and the live checklist both read it.
enum PasswordRule {
  minLength,
  uppercase,
  lowercase,
  digit,
  symbol;

  static const int minimumLength = 8;

  static final RegExp _upper = RegExp('[A-Z]');
  static final RegExp _lower = RegExp('[a-z]');
  static final RegExp _digit = RegExp('[0-9]');

  /// Anything that is not a letter, a digit or whitespace (so `_`, `-` and
  /// `@` all count, not only a hand-picked list).
  static final RegExp _symbol = RegExp(r'[^\p{L}\p{N}\s]', unicode: true);

  bool isMetBy(String password) => switch (this) {
    PasswordRule.minLength => password.length >= minimumLength,
    PasswordRule.uppercase => _upper.hasMatch(password),
    PasswordRule.lowercase => _lower.hasMatch(password),
    PasswordRule.digit => _digit.hasMatch(password),
    PasswordRule.symbol => _symbol.hasMatch(password),
  };
}

enum PasswordStrength { empty, weak, fair, good, strong }

/// Result of checking a password against every [PasswordRule].
@immutable
class PasswordCheck {
  factory PasswordCheck(String password) => PasswordCheck._(
    length: password.length,
    passed: {
      for (final rule in PasswordRule.values)
        if (rule.isMetBy(password)) rule,
    },
  );

  const PasswordCheck._({required this.length, required this.passed});

  static const int strongLength = 12;

  final int length;
  final Set<PasswordRule> passed;

  bool get isEmpty => length == 0;
  bool get isValid => passed.length == PasswordRule.values.length;
  bool isMet(PasswordRule rule) => passed.contains(rule);
  List<PasswordRule> get missing => [
    for (final rule in PasswordRule.values)
      if (!passed.contains(rule)) rule,
  ];

  /// Valid passwords are [PasswordStrength.good]; long valid ones are strong.
  PasswordStrength get strength {
    if (isEmpty) return PasswordStrength.empty;
    if (isValid) {
      return length >= strongLength
          ? PasswordStrength.strong
          : PasswordStrength.good;
    }
    return passed.length >= 3 ? PasswordStrength.fair : PasswordStrength.weak;
  }

  @override
  bool operator ==(Object other) =>
      other is PasswordCheck &&
      other.length == length &&
      setEquals(other.passed, passed);

  @override
  int get hashCode => Object.hash(length, Object.hashAllUnordered(passed));
}
