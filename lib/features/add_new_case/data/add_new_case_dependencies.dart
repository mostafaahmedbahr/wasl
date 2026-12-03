import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';
import 'package:wasl/features/add_new_case/data/repos_impl/firebase_add_new_case_repository.dart';
import 'package:wasl/features/add_new_case/data/repos_impl/unavailable_add_new_case_repository.dart';

/// Builds the case-creation adapter once Firebase is ready.
AddNewCaseRepository createAddNewCaseRepository({
  required bool firebaseReady,
}) {
  if (!firebaseReady) return const UnavailableAddNewCaseRepository();

  try {
    return FirebaseAddNewCaseRepository(
      FirebaseAuth.instance,
      FirebaseFirestore.instance,
    );
  } catch (_) {
    return const UnavailableAddNewCaseRepository();
  }
}
