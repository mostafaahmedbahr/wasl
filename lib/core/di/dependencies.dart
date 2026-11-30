import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../features/login/data/repos/auth_repository.dart';
import '../../features/login/data/repos_impl/firebase_auth_repository.dart';
import '../../features/login/data/repos_impl/in_memory_auth_repository.dart';
import '../../features/organizations/data/repos/membership_repository.dart';
import '../../features/organizations/data/repos/organization_repository.dart';
import '../../features/organizations/data/repos_impl/in_memory_membership_repository.dart';
import '../../features/organizations/data/repos_impl/in_memory_organization_repository.dart';
import '../../features/onboarding/data/repos/onboarding_repository.dart';
import '../../features/onboarding/data/repos_impl/shared_preferences_onboarding_repository.dart';
import '../config/app_config.dart';

/// Single composition root.
/// Firebase mode is used for authentication only; feature data stays local.
class Dependencies {
  late final bool useFirebase;
  late final AuthRepository authRepository;
  late final OrganizationRepository organizationRepository;
  late final MembershipRepository membershipRepository;
  late final OnboardingRepository onboardingRepository;
  FirebaseFirestore? firestore;
  FirebaseAuth? auth;

  Future<void> init({
    bool? useFirebase,
    OnboardingRepository? onboardingRepository,
  }) async {
    this.useFirebase = useFirebase ?? AppConfig.useFirebase;

    if (this.useFirebase) {
      auth = FirebaseAuth.instance;
      firestore = FirebaseFirestore.instance;
      authRepository = FirebaseAuthRepository(auth!);
    } else {
      authRepository = InMemoryAuthRepository();
    }

    organizationRepository = InMemoryOrganizationRepository();
    membershipRepository = InMemoryMembershipRepository();
    this.onboardingRepository =
        onboardingRepository ??
        await SharedPreferencesOnboardingRepository.create();
  }
}
