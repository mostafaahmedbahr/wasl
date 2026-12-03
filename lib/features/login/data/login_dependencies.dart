import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wasl/features/login/data/repos/login_repository.dart';
import 'package:wasl/features/login/data/repos_impl/firebase_login_repository.dart';
import 'package:wasl/features/login/data/repos_impl/unavailable_login_repository.dart';

/// Builds the login adapter once Firebase is ready.
///
/// [firebaseReady] comes from `main` so widget tests and misconfigured builds
/// keep running with a friendly, localized error instead of crashing.
LoginRepository createLoginRepository({required bool firebaseReady}) {
  if (!firebaseReady) return const UnavailableLoginRepository();

  try {
    return FirebaseLoginRepository(
      FirebaseAuth.instance,
      FirebaseFirestore.instance,
    );
  } catch (_) {
    return const UnavailableLoginRepository();
  }
}
