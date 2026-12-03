import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wasl/features/register/data/repos/register_repository.dart';
import 'package:wasl/features/register/data/repos_impl/firebase_register_repository.dart';
import 'package:wasl/features/register/data/repos_impl/unavailable_register_repository.dart';

/// Builds the sign-up adapter once Firebase is ready.
RegisterRepository createRegisterRepository({required bool firebaseReady}) {
  if (!firebaseReady) return const UnavailableRegisterRepository();

  try {
    return FirebaseRegisterRepository(
      FirebaseAuth.instance,
      FirebaseFirestore.instance,
    );
  } catch (_) {
    return const UnavailableRegisterRepository();
  }
}
