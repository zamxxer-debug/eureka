import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app/eureka_app.dart';
import 'core/app_mode.dart';
import 'core/firebase/firebase_runtime_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!isLocalDemo) {
    await Firebase.initializeApp(options: FirebaseRuntimeOptions.current);
    await FirebaseRuntimeOptions.connectToEmulators();
  }
  runApp(const ProviderScope(child: EurekaApp()));
}
