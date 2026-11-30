import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../backend/backend_actions.dart';
import '../backend/callable_backend_actions.dart';

/// Single composition root. Call after Firebase.initializeApp().
/// Feature repositories are registered here as they are implemented.
class Dependencies {
  late final FirebaseFirestore firestore;
  late final FirebaseAuth auth;
  late final FirebaseFunctions functions;
  late final BackendActions backendActions;

  Future<void> init() async {
    firestore = FirebaseFirestore.instance;
    auth = FirebaseAuth.instance;
    functions = FirebaseFunctions.instance;
    backendActions = CallableBackendActions(functions);
  }
}
