import 'package:flutter/material.dart';

import 'theme/app_palette.dart';
import 'theme/app_theme.dart';
import 'widgets/demo_badge.dart';

class JConnectDemoApp extends StatelessWidget {
  const JConnectDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JConnect Demo',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(AppPalette.hijau),
      builder: (context, child) => Stack(children: [child ?? const SizedBox(), const DemoBadge()]),
      home: const Scaffold(),
    );
  }
}
