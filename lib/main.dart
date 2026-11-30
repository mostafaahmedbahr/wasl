import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = Dependencies();
  await dependencies.init();
  runApp(WaslApp(dependencies: dependencies));
}
