import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/core/services/permissions.dart';
import 'package:wasl/features/login/data/models/sign_up_request.dart';
import 'package:wasl/features/login/data/repos_impl/in_memory_auth_repository.dart';
import 'package:wasl/features/register/presentation/cubit/register_cubit.dart';
import 'package:wasl/features/register/presentation/states/register_state.dart';

SignUpRequest signUpRequest({
  AccountType type = AccountType.donor,
  String email = 'new@wasl.eg',
  String phone = '+20 010 1234 5678',
  DateTime? dateOfBirth,
  Gender? gender,
  bool omitDateOfBirth = false,
  bool omitGender = false,
  bool showNameInDonations = true,
  String? publicationNumber,
  bool omitPublicationNumber = false,
  String? organizationImageUrl,
  String? detailedAddress,
  bool omitAddress = false,
  String? bankAccountNumber,
  bool omitBankAccount = false,
  String? bankId,
  String? organizationNameAr,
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
    phone: phone,
    termsAccepted: true,
    donorInterests: donor ? const ['food'] : const [],
    showNameInDonations: showNameInDonations,
    dateOfBirth: omitDateOfBirth
        ? null
        : (donor ? (dateOfBirth ?? DateTime(1995, 5, 10)) : dateOfBirth),
    gender: omitGender ? null : (donor ? (gender ?? Gender.male) : gender),
    organizationNameAr: organizationNameAr ?? (donor ? null : 'جمعية الأمل'),
    publicationNumber: omitPublicationNumber
        ? ''
        : (publicationNumber ?? (donor ? null : '1234')),
    organizationImageUrl: organizationImageUrl ??
        (donor ? null : 'https://res.cloudinary.com/demo/image/upload/logo.png'),
    organizationImagePublicId: donor ? null : 'wasl/logo',
    detailedAddress: omitAddress
        ? ''
        : (detailedAddress ?? (donor ? null : 'شارع النيل، مدينة نصر')),
    websiteUrl: donor ? null : 'https://example.org',
    bankAccountNumber: omitBankAccount
        ? ''
        : (bankAccountNumber ?? (donor ? null : '12345678901')),
    bankId: donor ? null : (bankId ?? 'misr'),
    bankName: donor ? null : 'بنك مصر',
  );
}

class FakeUploader implements OrganizationImageUploader {
  const FakeUploader();

  @override
  Future<CloudinaryUpload> uploadImage(XFile file) async =>
      const CloudinaryUpload(
        url: 'https://res.cloudinary.com/demo/image/upload/logo.png',
        publicId: 'wasl/logo',
      );
}

void main() {
  RegisterCubit readyCubit(
    InMemoryAuthRepository repository,
    AccountType type,
  ) {
    final cubit = RegisterCubit(repository, imageUploader: const FakeUploader());
    cubit.accountTypeSelected(type);
    cubit.continueToDetails();
    return cubit;
  }

  test('details step is gated behind an explicit account type', () {
    final cubit = RegisterCubit(InMemoryAuthRepository());
    addTearDown(cubit.close);

    cubit.continueToDetails();

    expect(cubit.state.step, RegisterStep.accountType);
    expect(cubit.state.errorCode, 'account_type_required');
  });

  test('donor sign-up keeps donor fields and masks the phone', () async {
    final repository = InMemoryAuthRepository();
    final cubit = readyCubit(repository, AccountType.donor);
    addTearDown(cubit.close);

    cubit.showNameInDonationsChanged(false);
    await cubit.submit(signUpRequest(showNameInDonations: false));

    expect(cubit.state.status, RegisterStatus.success);
    expect((await repository.currentUser())?.globalRole, GlobalRole.donor);

    final profile = repository.registeredProfiles['new@wasl.eg']!;
    final user = profile['user'] as Map<String, dynamic>;
    expect(user['accountType'], 'DONOR');
    expect(user['phoneMasked'], '•••••••5678');
    expect(user['phoneLast4'], '5678');
    expect(jsonEncode(user).contains('01012345678'), isFalse);
    expect(user['donorInterests'], ['food']);
    expect(user['showNameInDonations'], isFalse);
    expect(user['dob'], '1995-05-10');
    expect(user['gender'], 'MALE');
    expect(profile.containsKey('organization'), isFalse);
  });

  test('charity sign-up stores all charity fields without a reg number',
      () async {
    final repository = InMemoryAuthRepository();
    final cubit = readyCubit(repository, AccountType.charityOrg);
    addTearDown(cubit.close);

    await cubit.submit(signUpRequest(type: AccountType.charityOrg));

    expect(cubit.state.status, RegisterStatus.success);
    expect((await repository.currentUser())?.globalRole, GlobalRole.none);

    final profile = repository.registeredProfiles['new@wasl.eg']!;
    final organization = profile['organization'] as Map<String, dynamic>;
    expect(organization['nameAr'], 'جمعية الأمل');
    expect(organization['status'], 'pending');
    expect(organization['publicationNumber'], '1234');
    expect(organization['logoUrl'], contains('cloudinary.com'));
    expect(organization['addressDetails'], 'شارع النيل، مدينة نصر');
    expect(organization['websiteUrl'], 'https://example.org');
    expect(organization['bankAccountNumber'], '12345678901');
    expect(organization['bankId'], 'misr');
    expect(organization.containsKey('registrationNumber'), isFalse);

    final user = profile['user'] as Map<String, dynamic>;
    expect(user.containsKey('donorInterests'), isFalse);
    expect(user.containsKey('showNameInDonations'), isFalse);
  });

  test('invalid phone is rejected before the repository is called', () async {
    final repository = InMemoryAuthRepository();
    final cubit = readyCubit(repository, AccountType.donor);
    addTearDown(cubit.close);

    await cubit.submit(signUpRequest(phone: '12345'));

    expect(cubit.state.status, RegisterStatus.failure);
    expect(cubit.state.errorCode, 'invalid_phone');
    expect(repository.registeredProfiles, isEmpty);
  });

  test('a newly created account can sign in again', () async {
    final repository = InMemoryAuthRepository();
    final cubit = readyCubit(repository, AccountType.donor);
    addTearDown(cubit.close);

    await cubit.submit(signUpRequest());
    expect(cubit.state.status, RegisterStatus.success);
    expect(repository.registeredProfiles.containsKey('new@wasl.eg'), isTrue);

    await repository.signOut();
    final signedIn = await repository.signIn(
      email: 'new@wasl.eg',
      password: 'Secret1!',
    );
    expect(signedIn.email, 'new@wasl.eg');
    expect(signedIn.displayName, 'أحمد');
  });

  test('donor must choose date of birth and gender', () async {
    final repository = InMemoryAuthRepository();
    final cubit = readyCubit(repository, AccountType.donor);
    addTearDown(cubit.close);

    await cubit.submit(signUpRequest(omitDateOfBirth: true));
    expect(cubit.state.errorCode, 'required_date_of_birth');

    await cubit.submit(signUpRequest(omitGender: true));
    expect(cubit.state.errorCode, 'required_gender');
  });

  test('charity image and address remain mandatory', () async {
    final repository = InMemoryAuthRepository();
    final cubit = readyCubit(repository, AccountType.charityOrg);
    addTearDown(cubit.close);

    await cubit.submit(
      signUpRequest(type: AccountType.charityOrg, organizationImageUrl: ''),
    );
    expect(cubit.state.errorCode, 'required_organization_image');

    await cubit.submit(
      signUpRequest(type: AccountType.charityOrg, omitAddress: true),
    );
    expect(cubit.state.errorCode, 'required_address_or_location');
  });

  test('publication number, link and bank details are optional', () async {
    final repository = InMemoryAuthRepository();
    final cubit = readyCubit(repository, AccountType.charityOrg);
    addTearDown(cubit.close);

    await cubit.submit(
      signUpRequest(
        type: AccountType.charityOrg,
        omitPublicationNumber: true,
        omitBankAccount: true,
      ),
    );

    expect(cubit.state.status, RegisterStatus.success);
    final organization = repository
        .registeredProfiles['new@wasl.eg']!['organization'] as Map<String, dynamic>;
    expect(organization['publicationNumber'], '');
    expect(organization['bankAccountNumber'], '');
    expect(organization['bankId'], 'misr');
  });

  test('a supplied bank account must still be valid', () async {
    final cubit = readyCubit(InMemoryAuthRepository(), AccountType.charityOrg);
    addTearDown(cubit.close);

    await cubit.submit(
      signUpRequest(type: AccountType.charityOrg, bankAccountNumber: '123'),
    );
    expect(cubit.state.errorCode, 'invalid_bank_account');
  });

  test('donation details live on a separate step after charity details', () {
    final cubit = readyCubit(InMemoryAuthRepository(), AccountType.charityOrg);
    addTearDown(cubit.close);
    cubit.continueToCharityDetails(signUpRequest(type: AccountType.charityOrg));

    cubit.continueToDonationDetails(
      signUpRequest(type: AccountType.charityOrg, omitAddress: true),
    );
    expect(cubit.state.step, RegisterStep.charityDetails);
    expect(cubit.state.errorCode, 'required_address_or_location');

    cubit.continueToDonationDetails(signUpRequest(type: AccountType.charityOrg));
    expect(cubit.state.step, RegisterStep.charityDonationDetails);

    cubit.backToCharityDetails();
    expect(cubit.state.step, RegisterStep.charityDetails);
  });

  test('location can replace the written address', () async {
    final repository = InMemoryAuthRepository();
    final cubit = readyCubit(repository, AccountType.charityOrg);
    addTearDown(cubit.close);

    final request = signUpRequest(type: AccountType.charityOrg);
    // SignUpRequest has no coordinates in this fixture; verify the rule with a
    // copy carrying device coordinates instead of a written address.
    await cubit.submit(
      SignUpRequest(
        accountType: AccountType.charityOrg,
        displayName: request.displayName,
        email: request.email,
        password: request.password,
        confirmPassword: request.confirmPassword,
        governorate: request.governorate,
        area: request.area,
        phone: request.phone,
        termsAccepted: true,
        organizationNameAr: request.organizationNameAr,
        publicationNumber: request.publicationNumber,
        organizationImageUrl: request.organizationImageUrl,
        bankAccountNumber: request.bankAccountNumber,
        latitude: 30.0444,
        longitude: 31.2357,
      ),
    );
    expect(cubit.state.status, RegisterStatus.success);
  });

  test('image upload updates the cubit state', () async {
    final cubit = RegisterCubit(
      InMemoryAuthRepository(),
      imageUploader: const FakeUploader(),
    );
    addTearDown(cubit.close);

    await cubit.uploadOrganizationImage(XFile('logo.png'));

    expect(cubit.state.organizationImageUrl, contains('cloudinary.com'));
    expect(cubit.state.organizationImagePublicId, 'wasl/logo');
  });

  test('duplicate email is rejected', () async {
    final repository = InMemoryAuthRepository();
    final first = readyCubit(repository, AccountType.donor);
    addTearDown(first.close);
    await first.submit(signUpRequest());

    final second = readyCubit(repository, AccountType.donor);
    addTearDown(second.close);
    await second.submit(signUpRequest());

    expect(second.state.status, RegisterStatus.failure);
    expect(second.state.errorCode, 'email-already-in-use');
  });
}
