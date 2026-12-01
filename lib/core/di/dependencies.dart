import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../features/login/data/repos/auth_repository.dart';
import '../../features/login/data/repos_impl/firebase_auth_repository.dart';
import '../../features/login/data/repos_impl/in_memory_auth_repository.dart';
import '../config/app_config.dart';
import '../services/demo_session_storage.dart';

/// Single composition root for authentication.
///
/// Firebase Auth is the default; pass `--dart-define=WASL_USE_FIREBASE=false`
/// to use the local demo accounts. Feature data remains local in both modes.
class Dependencies {
  late final bool useFirebase;
  late final AuthRepository authRepository;
  FirebaseAuth? auth;

  Future<void> init({bool? useFirebase}) async {
    this.useFirebase = useFirebase ?? AppConfig.useFirebase;

    if (this.useFirebase) {
      auth = FirebaseAuth.instance;
      authRepository = FirebaseAuthRepository(
        auth!,
        FirebaseFirestore.instance,
      );
    } else {
      // Storage is initialized lazily by the repository so a slow platform
      // call never delays the first frame.
      authRepository = InMemoryAuthRepository(
        storage: DemoSessionStorage.create(),
      );
    }
  }
}

/// Exposes the active auth mode to features that pick environment-specific
/// services (e.g. the organization logo uploader in sign-up).
class AuthMode {
  const AuthMode({required this.useFirebase});

  final bool useFirebase;
}
