import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/features/register/data/models/registration_draft.dart';

RegistrationDraft _draft(AccountType type) {
  return RegistrationDraft(
    accountType: type,
    displayName: '  سارة أحمد  ',
    email: ' Sara@Example.com ',
    password: 'secret1',
    confirmPassword: 'secret1',
    phone: '+20 101 234 5678',
    governorate: 'cairo',
    area: 'nasr_city',
    termsAccepted: true,
    dateOfBirth: DateTime(1996, 4, 12),
    gender: Gender.female,
    donorInterests: const ['food'],
    organizationNameAr: ' جمعية الخير ',
    organizationAddress: 'شارع النيل',
    organizationLogoUrl: 'https://cdn.example.com/logo.png',
    organizationLogoPublicId: 'wasl/logo',
    organizationWebsiteUrl: 'https://alkhair.org',
    organizationBankId: 'national',
    organizationBankName: 'National Bank of Egypt',
    organizationBankAccountNumber: '12345678',
    organizationLatitude: 30.05,
    organizationLongitude: 31.23,
    organizationIsActive: false,
  );
}

void main() {
  final now = DateTime.utc(2026, 12, 3, 10, 30);

  test('donor document matches the restricted users create rule', () {
    final document = _draft(AccountType.donor).toUserDocument(now: now);

    expect(document['accountType'], 'DONOR');
    expect(document['status'], 'active');
    expect(document['email'], 'sara@example.com');
    expect(document['displayName'], 'سارة أحمد');
    expect(document['phoneMasked'], '•••••••5678');
    expect(document['phoneLast4'], '5678');
    expect(document['dob'], '1996-04-12');
    expect(document['gender'], 'FEMALE');
    expect(document['showNameInDonations'], isTrue);

    for (final forbidden in [
      'globalRole',
      'orgId',
      'orgRole',
      'orgMemberships',
      'scopes',
      'organizationApproved',
      'phone',
      'password',
    ]) {
      expect(document.containsKey(forbidden), isFalse, reason: forbidden);
    }
  });

  test('charity document stores a pending profile without donor fields', () {
    final document = _draft(AccountType.charityOrg).toUserDocument(now: now);
    final organization =
        document['organizationProfile'] as Map<String, dynamic>;

    expect(document['accountType'], 'CHARITY_ORG');
    expect(document.containsKey('dob'), isFalse);
    expect(document.containsKey('gender'), isFalse);
    expect(document.containsKey('donorInterests'), isFalse);
    expect(organization['status'], 'pending');
    expect(organization['nameAr'], 'جمعية الخير');
    expect(organization['addressDetails'], 'شارع النيل');
    expect(organization['logoUrl'], 'https://cdn.example.com/logo.png');
    expect(organization['logoPublicId'], 'wasl/logo');
    expect(organization['websiteUrl'], 'https://alkhair.org');
    expect(organization['bankId'], 'national');
    expect(organization['bankName'], 'National Bank of Egypt');
    expect(organization['bankAccountNumber'], '12345678');
    expect(organization['coordinates'], {'lat': 30.05, 'lng': 31.23});
    expect(organization['locationSource'], 'device');
    expect(organization['isActive'], isFalse);
  });
}
