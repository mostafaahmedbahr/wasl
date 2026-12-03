import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/auth_validators.dart';

void main() {
  test('normalizes local and international Egyptian mobiles', () {
    expect(normalizeEgyptianPhone('01012345678'), '01012345678');
    expect(normalizeEgyptianPhone('+20 101 234 5678'), '01012345678');
    expect(normalizeEgyptianPhone('0020 101 234 5678'), '01012345678');
    expect(normalizeEgyptianPhone('1012345678'), '01012345678');
  });

  test('rejects short or non-Egyptian numbers', () {
    expect(isEgyptianMobile('0101234'), isFalse);
    expect(isEgyptianMobile('02012345678'), isFalse);
  });

  test('accepts only absolute http/https links', () {
    expect(looksLikeHttpUrl('https://alkhair.org'), isTrue);
    expect(looksLikeHttpUrl('http://facebook.com/alkhair'), isTrue);
    expect(looksLikeHttpUrl('alkhair.org'), isFalse);
    expect(looksLikeHttpUrl('ftp://alkhair.org'), isFalse);
    expect(looksLikeHttpUrl('https://'), isFalse);
  });

  test('requires at least eight digits for bank accounts', () {
    expect(normalizeBankAccountNumber('1234-5678 90'), '1234567890');
    expect(isValidBankAccountNumber('1234-5678'), isTrue);
    expect(isValidBankAccountNumber('1234567'), isFalse);
    expect(isValidBankAccountNumber('abcd'), isFalse);
  });
}
