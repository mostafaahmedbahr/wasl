import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/validators/input_validators.dart';

/// What the charity types to open a staff account (docs v1.9): the staff
/// member signs in with [email] and the temporary [password], then must
/// choose their own.
@immutable
class NewStaffMember {
  const NewStaffMember({
    required this.displayName,
    required this.email,
    required this.password,
    required this.role,
  });

  static const int nameMin = 2;
  static const int nameMax = 120;

  final String displayName;
  final String email;
  final String password;
  final OrgRole role;

  String get normalizedEmail => email.trim().toLowerCase();
  String get trimmedName => displayName.trim();

  bool get isValid =>
      trimmedName.length >= nameMin &&
      trimmedName.length <= nameMax &&
      looksLikeEmail(email) &&
      isStrongPassword(password);
}
