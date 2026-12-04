import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/features/register/data/models/registration_draft.dart';
import 'package:wasl/features/register/presentation/cubit/register_cubit.dart';
import 'package:wasl/features/register/presentation/states/register_state.dart';

import '../../support/auth_test_harness.dart';

class _FakeImageUploader implements OrganizationImageUploader {
  _FakeImageUploader({this.error});

  final Failure? error;
  int calls = 0;

  @override
  Future<CloudinaryUpload> uploadImage(XFile file) async {
    calls++;
    final failure = error;
    if (failure != null) throw failure;
    return const CloudinaryUpload(
      url: 'https://cdn.example.com/logo.png',
      publicId: 'wasl/logo',
    );
  }
}

RegistrationDraft _donorDraft() {
  return RegistrationDraft(
    accountType: AccountType.donor,
    displayName: 'سارة أحمد',
    email: ' Sara@Example.com ',
    password: 'secret1',
    confirmPassword: 'secret1',
    phone: '01012345678',
    governorate: 'cairo',
    area: 'nasr_city',
    termsAccepted: true,
    dateOfBirth: DateTime(1996, 4, 12),
    gender: Gender.female,
    donorInterests: const ['food', 'education'],
  );
}

void main() {
  group('RegisterCubit', () {
    test('walks the stepper forward and back', () {
      final cubit = RegisterCubit(FakeAuthRepository());

      expect(cubit.state.step, RegisterStep.accountType);
      expect(cubit.state.stepNumber, 1);
      expect(cubit.state.canContinue, isFalse);

      cubit.selectAccountType(AccountType.donor);
      expect(cubit.state.isDonor, isTrue);
      expect(cubit.state.canContinue, isTrue);
      expect(cubit.state.step, RegisterStep.accountType);

      cubit.continueToAccount();
      expect(cubit.state.step, RegisterStep.account);
      expect(cubit.state.stepNumber, 2);

      cubit.continueToDetails();
      expect(cubit.state.step, RegisterStep.details);
      expect(cubit.state.stepNumber, 3);

      cubit.back();
      expect(cubit.state.step, RegisterStep.account);

      cubit.back();
      expect(cubit.state.step, RegisterStep.accountType);
      cubit.close();
    });

    test('donor path has three steps and no confirmation', () {
      final cubit = RegisterCubit(FakeAuthRepository())
        ..selectAccountType(AccountType.donor)
        ..continueToAccount()
        ..continueToDetails();

      expect(cubit.state.steps, const [
        RegisterStep.accountType,
        RegisterStep.account,
        RegisterStep.details,
      ]);
      expect(cubit.state.totalSteps, 3);
      expect(cubit.state.stepNumber, 3);
      expect(cubit.state.isLastStep, isTrue);

      cubit.continueToConfirmation();
      expect(cubit.state.step, RegisterStep.details);
      cubit.close();
    });

    test('charity path has four steps ending in confirmation', () {
      final cubit = RegisterCubit(FakeAuthRepository())
        ..selectAccountType(AccountType.charityOrg)
        ..continueToAccount()
        ..continueToDetails();

      expect(cubit.state.totalSteps, 4);
      expect(cubit.state.isLastStep, isFalse);

      cubit.continueToConfirmation();
      expect(cubit.state.step, RegisterStep.confirmation);
      expect(cubit.state.stepNumber, 4);
      expect(cubit.state.isLastStep, isTrue);

      cubit.back();
      expect(cubit.state.step, RegisterStep.details);
      cubit.close();
    });

    test('a failed charity submit stays on the confirmation step', () async {
      final cubit = RegisterCubit(FakeAuthRepository(errorCode: 'email_in_use'))
        ..selectAccountType(AccountType.charityOrg)
        ..continueToAccount()
        ..continueToDetails()
        ..continueToConfirmation();

      await cubit.submit(_donorDraft().copyWithType(AccountType.charityOrg));

      expect(cubit.state.step, RegisterStep.confirmation);
      expect(cubit.state.status, RegisterStatus.failure);
      cubit.close();
    });

    test('before a type is picked the shared three steps are shown', () {
      const state = RegisterState();
      expect(state.totalSteps, 3);
      expect(state.stepNumber, 1);
      expect(
        registerStepsFor(AccountType.charityOrg).last,
        RegisterStep.confirmation,
      );
    });

    test('changing the account type returns to the first step', () {
      final cubit = RegisterCubit(FakeAuthRepository())
        ..selectAccountType(AccountType.donor)
        ..continueToAccount()
        ..continueToDetails();

      cubit.backToAccountType();

      expect(cubit.state.step, RegisterStep.accountType);
      expect(cubit.state.accountType, AccountType.donor);
      cubit.close();
    });

    test('uploads the organization logo into state', () async {
      final uploader = _FakeImageUploader();
      final cubit = RegisterCubit(
        FakeAuthRepository(),
        imageUploader: uploader,
      );

      await cubit.uploadOrganizationLogo(XFile('logo.png'));

      expect(uploader.calls, 1);
      expect(
        cubit.state.organizationLogoUrl,
        'https://cdn.example.com/logo.png',
      );
      expect(cubit.state.organizationLogoPublicId, 'wasl/logo');
      expect(cubit.state.isUploadingImage, isFalse);
      cubit.close();
    });

    test('clears the uploading flag when the logo upload fails', () async {
      final cubit = RegisterCubit(
        FakeAuthRepository(),
        imageUploader: _FakeImageUploader(
          error: const ImageUploadFailure('cloudinary_upload_failed'),
        ),
      );

      await cubit.uploadOrganizationLogo(XFile('logo.png'));

      expect(cubit.state.organizationLogoUrl, isNull);
      expect(cubit.state.isUploadingImage, isFalse);
      // The logo is optional: its failure is inline and never a form error.
      expect(cubit.state.logoErrorCode, 'cloudinary_upload_failed');
      expect(cubit.state.errorCode, isNull);
      cubit.close();
    });

    test('a charity registers without a logo after the upload fails', () async {
      final repository = FakeAuthRepository();
      final cubit =
          RegisterCubit(
              repository,
              imageUploader: _FakeImageUploader(
                error: const ImageUploadFailure('cloudinary_preset_invalid'),
              ),
            )
            ..selectAccountType(AccountType.charityOrg)
            ..continueToAccount()
            ..continueToDetails();

      await cubit.uploadOrganizationLogo(XFile('logo.png'));
      expect(cubit.state.logoErrorCode, 'cloudinary_preset_invalid');

      cubit.continueToConfirmation();
      await cubit.submit(_donorDraft().copyWithType(AccountType.charityOrg));

      expect(cubit.state.status, RegisterStatus.authenticated);
      expect(repository.lastDraft?.organizationLogoUrl, isNull);
      final profile =
          repository.lastDraft!.toUserDocument(
                now: DateTime(2026),
              )['organizationProfile']
              as Map<String, dynamic>;
      expect(profile['logoUrl'], isNull);
      cubit.close();
    });

    test('removing the logo clears its URL', () async {
      final cubit = RegisterCubit(
        FakeAuthRepository(),
        imageUploader: _FakeImageUploader(),
      );
      await cubit.uploadOrganizationLogo(XFile('logo.png'));
      cubit.removeOrganizationLogo();
      expect(cubit.state.organizationLogoUrl, isNull);
      expect(cubit.state.organizationLogoPublicId, isNull);
      cubit.close();
    });

    test('submits the draft and exposes the linked profile', () async {
      final repository = FakeAuthRepository();
      final cubit = RegisterCubit(repository)
        ..selectAccountType(AccountType.donor)
        ..continueToAccount()
        ..continueToDetails();

      await cubit.submit(_donorDraft());

      expect(repository.registerCalls, 1);
      expect(repository.lastDraft?.normalizedEmail, 'sara@example.com');
      expect(cubit.state.status, RegisterStatus.authenticated);
      expect(cubit.state.user?.email, 'sara@example.com');
      cubit.close();
    });

    test('keeps the details step and error on failure', () async {
      final cubit = RegisterCubit(FakeAuthRepository(errorCode: 'email_in_use'))
        ..selectAccountType(AccountType.charityOrg)
        ..continueToAccount()
        ..continueToDetails();

      await cubit.submit(_donorDraft().copyWithType(AccountType.charityOrg));

      expect(cubit.state.step, RegisterStep.details);
      expect(cubit.state.status, RegisterStatus.failure);
      expect(cubit.state.errorCode, 'email_in_use');
      cubit.close();
    });

    test('sign-out returns to the type step', () async {
      final cubit = RegisterCubit(FakeAuthRepository())
        ..selectAccountType(AccountType.donor)
        ..continueToAccount()
        ..continueToDetails();
      await cubit.submit(_donorDraft());

      await cubit.signOut();

      expect(cubit.state.step, RegisterStep.accountType);
      expect(cubit.state.user, isNull);
      cubit.close();
    });
  });
}

extension on RegistrationDraft {
  RegistrationDraft copyWithType(AccountType type) {
    return RegistrationDraft(
      accountType: type,
      displayName: displayName,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      phone: phone,
      governorate: governorate,
      area: area,
      termsAccepted: termsAccepted,
      dateOfBirth: dateOfBirth,
      gender: gender,
      donorInterests: donorInterests,
      showNameInDonations: showNameInDonations,
      organizationNameAr: 'جمعية الخير',
      organizationAddress: 'شارع النيل',
    );
  }
}
