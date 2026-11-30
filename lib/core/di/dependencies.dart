import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../features/login/data/repos/auth_repository.dart';
import '../../features/login/data/repos_impl/firebase_auth_repository.dart';
import '../../features/login/data/repos_impl/in_memory_auth_repository.dart';
import '../../features/organizations/data/repos/membership_repository.dart';
import '../../features/organizations/data/repos/organization_repository.dart';
import '../../features/organizations/data/repos_impl/firebase_membership_repository.dart';
import '../../features/organizations/data/repos_impl/firebase_organization_repository.dart';
import '../../features/organizations/data/repos_impl/in_memory_membership_repository.dart';
import '../../features/organizations/data/repos_impl/in_memory_organization_repository.dart';
import '../backend/backend_actions.dart';
import '../backend/callable_backend_actions.dart';
import '../config/app_config.dart';

/// Single composition root. In demo mode no Firebase client is created.
class Dependencies {
  late final bool useFirebase;
  late final AuthRepository authRepository;
  late final OrganizationRepository organizationRepository;
  late final MembershipRepository membershipRepository;
  FirebaseFirestore? firestore;
  FirebaseAuth? auth;
  FirebaseFunctions? functions;
  BackendActions? backendActions;

  Future<void> init({bool? useFirebase}) async {
    this.useFirebase = useFirebase ?? AppConfig.useFirebase;

    if (this.useFirebase) {
      auth = FirebaseAuth.instance;
      firestore = FirebaseFirestore.instance;
      functions = FirebaseFunctions.instance;
      backendActions = CallableBackendActions(functions!);
      authRepository = FirebaseAuthRepository(auth!);
      organizationRepository =
          FirebaseOrganizationRepository(firestore!, backendActions!);
      membershipRepository =
          FirebaseMembershipRepository(firestore!, backendActions!);
    } else {
      authRepository = InMemoryAuthRepository();
      organizationRepository = InMemoryOrganizationRepository();
      membershipRepository = InMemoryMembershipRepository();
    }
  }
}
