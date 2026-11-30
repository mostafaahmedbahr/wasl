import 'package:firebase_auth/firebase_auth.dart';

import '../../features/login/data/repos/auth_repository.dart';
import '../../features/login/data/repos_impl/firebase_auth_repository.dart';
import '../../features/login/data/repos_impl/in_memory_auth_repository.dart';
import '../config/app_config.dart';

/// Single composition root for authentication.
///
/// Demo mode is the default; pass `--dart-define=WASL_USE_FIREBASE=true` to
/// use Firebase Auth. Feature data remains local in both modes.
class Dependencies {
  late final bool useFirebase;
  late final AuthRepository authRepository;
  FirebaseAuth? auth;

  Future<void> init({bool? useFirebase}) async {
    this.useFirebase = useFirebase ?? AppConfig.useFirebase;

    if (this.useFirebase) {
      auth = FirebaseAuth.instance;
      authRepository = FirebaseAuthRepository(auth!);
    } else {
      authRepository = InMemoryAuthRepository();
    }
  }
}
