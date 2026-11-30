import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../features/audit/data/firebase_audit_repository.dart';
import '../../features/audit/data/in_memory_audit_repository.dart';
import '../../features/audit/domain/repositories/audit_repository.dart';
import '../../features/auth/data/firebase_auth_repository.dart';
import '../../features/auth/data/in_memory_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/organizations/data/firebase_membership_repository.dart';
import '../../features/organizations/data/firebase_organization_repository.dart';
import '../../features/organizations/data/in_memory_membership_repository.dart';
import '../../features/organizations/data/in_memory_organization_repository.dart';
import '../../features/organizations/domain/repositories/membership_repository.dart';
import '../../features/organizations/domain/repositories/organization_repository.dart';
import '../backend/callable_backend_actions.dart';
import '../config/app_config.dart';

/// Wires repositories once at startup. In-memory by default; Firebase when the
/// build uses --dart-define=WASL_USE_FIREBASE=true with platform config files.
/// In Firebase mode all writes go through callable Cloud Functions; Firestore
/// rules deny direct client writes.
class Dependencies {
  late final AuthRepository authRepository;
  late final OrganizationRepository organizationRepository;
  late final MembershipRepository membershipRepository;
  late final AuditRepository auditRepository;

  Future<void> init() async {
    if (AppConfig.useFirebase) {
      await Firebase.initializeApp();
      final db = FirebaseFirestore.instance;
      final actions = CallableBackendActions(FirebaseFunctions.instance);

      membershipRepository = FirebaseMembershipRepository(db, actions);
      authRepository = FirebaseAuthRepository(
        FirebaseAuth.instance,
        db,
        membershipRepository,
      );
      organizationRepository = FirebaseOrganizationRepository(db, actions);
      auditRepository = FirebaseAuditRepository(db);
      return;
    }

    membershipRepository = InMemoryMembershipRepository();
    authRepository = InMemoryAuthRepository(membershipRepository);
    organizationRepository = InMemoryOrganizationRepository();
    auditRepository = InMemoryAuditRepository();
  }
}
