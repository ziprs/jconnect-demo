import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'router.dart';
import 'widgets/error_fallback.dart';
import 'state/demo_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  installErrorFallback(rootNavigatorKey);
  runApp(JConnectDemoApp(store: DemoStore()));
}
