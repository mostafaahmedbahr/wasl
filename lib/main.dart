import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/lang/lang_store.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseReady = await _initializeFirebase();
  await setupServiceLocator(firebaseReady: firebaseReady);
  const langStore = SharedPreferencesLangStore();
  final savedLocale = await langStore.load();
  runApp(WaslApp(initialLocale: savedLocale, langStore: langStore));
}

/// Firebase reads the native Android/iOS configs. A failure here (for example
/// on an unsupported desktop target) must not stop the branded app from
/// launching; auth surfaces show a localized "not configured" error instead.
Future<bool> _initializeFirebase() async {
  try {
    await Firebase.initializeApp();
    return true;
  } catch (error) {
    debugPrint('Firebase initialization failed: $error');
    return false;
  }
}
