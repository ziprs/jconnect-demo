import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'desktop/desktop_mode.dart';
import 'router.dart';
import 'widgets/error_fallback.dart';
import 'state/demo_store.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Windows: bawaan layar penuh tanpa bingkai; `--bingkai` = tampilan bingkai HP lama.
  if (args.contains('--bingkai')) DesktopMode.fullscreen = false;
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  installErrorFallback(rootNavigatorKey);
  runApp(JConnectDemoApp(store: DemoStore()));
}
