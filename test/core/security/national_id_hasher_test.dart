import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/security/national_id_hasher.dart';

void main() {
  const id = '29001011234567';

  test('produces a stable 64-char hex HMAC that hides the raw ID', () {
    final hasher = NationalIdHasher(pepper: 'test-pepper');
    final hash = hasher.hash(id);

    expect(hash, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(hash, isNot(contains(id)));
    expect(hasher.hash(id), hash);
  });

  test('normalizes separators and Arabic-Indic digits before hashing', () {
    final hasher = NationalIdHasher(pepper: 'test-pepper');
    expect(hasher.hash('2900-1011-2345-67'), hasher.hash(id));
    expect(hasher.hash('٢٩٠٠١٠١١٢٣٤٥٦٧'), hasher.hash(id));
  });

  test('different peppers give different hashes', () {
    expect(
      NationalIdHasher(pepper: 'a').hash(id),
      isNot(NationalIdHasher(pepper: 'b').hash(id)),
    );
  });

  test('refuses to hash without a pepper or with a malformed ID', () {
    expect(
      () => NationalIdHasher(pepper: '').hash(id),
      throwsA(
        isA<CaseFailure>().having(
          (f) => f.code,
          'code',
          'id_pepper_not_configured',
        ),
      ),
    );
    expect(
      () => NationalIdHasher(pepper: 'p').hash('123'),
      throwsA(
        isA<CaseFailure>().having((f) => f.code, 'code', 'invalid_national_id'),
      ),
    );
  });
}
