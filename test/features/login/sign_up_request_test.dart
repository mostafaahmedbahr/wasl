import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/features/login/data/models/sign_up_request.dart';

SignUpRequest _request({
  AccountType type = AccountType.donor,
  String email = '  Ahmed@Wasl.EG  ',
}) {
  final donor = type == AccountType.donor;
  return SignUpRequest(
    accountType: type,
    displayName: 'أحمد',
    email: email,
    password: 'Secret1!',
    confirmPassword: 'Secret1!',
    governorate: 'cairo',
    area: 'nasr_city',
    phone: '+20 010 1234 5678',
    termsAccepted: true,
    dateOfBirth: donor ? DateTime(1995, 5, 10) : null,
    gender: donor ? Gender.male : null,
    organizationNameAr: donor ? null : 'جمعية الأمل',
    organizationImageUrl: donor ? null : 'https://example.org/logo.png',
    detailedAddress: donor ? null : 'شارع النيل، مدينة نصر',
  );
}

void main() {
  final now = DateTime(2026, 1, 2, 3, 4);

  test('email is normalized to match the Firebase Auth token', () {
    expect(_request().normalizedEmail, 'ahmed@wasl.eg');
    expect(
      _request().toUserDocument(uid: 'uid-1', now: now)['email'],
      'ahmed@wasl.eg',
    );
  });

  test('donor registration writes a single profile document', () {
    final document = _request().toRegistrationDocument(uid: 'uid-1', now: now);

    expect(document['accountType'], 'DONOR');
    expect(document['status'], 'active');
    expect(document['email'], 'ahmed@wasl.eg');
    expect(document.containsKey('organizationProfile'), isFalse);
  });

  test('charity registration nests pending organization details', () {
    final document = _request(type: AccountType.charityOrg)
        .toRegistrationDocument(uid: 'uid-2', now: now);
    final organization = document['organizationProfile'] as Map<String, dynamic>;

    expect(document['accountType'], 'CHARITY_ORG');
    expect(organization['status'], 'pending');
    expect(organization['createdByUid'], 'uid-2');
    expect(organization['nameAr'], 'جمعية الأمل');
  });
}
