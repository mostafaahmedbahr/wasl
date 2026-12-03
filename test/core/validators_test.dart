import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/validators/egypt_validators.dart';
import 'package:wasl/core/validators/input_validators.dart';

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

  test('validates Egyptian national IDs and extracts their data', () {
    const id = '29001011234567';
    expect(isValidEgyptianNationalId(id), isTrue);
    expect(dateOfBirthFromNationalId(id), DateTime(1990, 1, 1));
    expect(nationalIdLast4(id), '4567');
    expect(maskedNationalId(id), endsWith('4567'));
    expect(isMaleFromNationalId(id), isFalse);
    // Unknown governorate code 05.
    expect(isValidEgyptianNationalId('29001010534567'), isFalse);
    // Arabic-Indic digits normalize to the same value.
    expect(normalizeNationalId('٢٩٠٠١٠١١٢٣٤٥٦٧'), id);
  });

  test('parses counts and amounts', () {
    expect(parseCount(' 3 '), 3);
    expect(parseCount(''), isNull);
    expect(parseAmount('12.5'), 12.5);
    expect(digitsOnly('a1-2 3'), '123');
  });
}
