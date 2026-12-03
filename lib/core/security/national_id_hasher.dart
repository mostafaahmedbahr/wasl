import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:wasl/core/config/app_config.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/validators/egypt_validators.dart';

/// Turns a national ID into the only identity value we store: a keyed hash.
///
/// ⚠️ CLIENT-SIDE STOPGAP. The target design (docs/04-identity-matching.md)
/// computes `HMAC_SHA256(pepper, normalizedId)` inside a Cloud Function with
/// the pepper in Secret Manager. Here the pepper is compiled into the app via
/// `--dart-define=WASL_ID_PEPPER=...`, so anyone with the binary can extract
/// it and brute-force the ~10^10 possible IDs. This only keeps raw IDs out of
/// Firestore until `searchIdentity` / `createHousehold` functions exist; move
/// hashing server-side (and rotate to a new [keyVersion]) before production.
class NationalIdHasher {
  NationalIdHasher({String? pepper})
    : _pepper = pepper ?? AppConfig.nationalIdPepper;

  /// Stored next to every hash so a future server-side key can coexist.
  static const String keyVersion = 'client-v1';

  final String _pepper;

  bool get isConfigured => _pepper.isNotEmpty;

  /// Hex HMAC-SHA256 of the normalized 14-digit ID.
  ///
  /// Throws [CaseFailure] `id_pepper_not_configured` without a pepper and
  /// `invalid_national_id` when the input is not 14 digits after
  /// normalization (Arabic-Indic digits, spaces and dashes are accepted).
  String hash(String nationalId) {
    if (!isConfigured) {
      throw const CaseFailure('id_pepper_not_configured');
    }
    final digits = normalizeNationalId(nationalId);
    if (digits.length != 14) throw const CaseFailure('invalid_national_id');

    final hmac = Hmac(sha256, utf8.encode(_pepper));
    return hmac.convert(utf8.encode(digits)).toString();
  }
}
