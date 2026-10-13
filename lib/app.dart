import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'motion/sfx.dart';
import 'router.dart';
import 'state/demo_store.dart';
import 'theme/app_palette.dart';
import 'theme/app_theme.dart';
import 'widgets/demo_badge.dart';

class JConnectDemoApp extends StatefulWidget {
  const JConnectDemoApp({super.key, required this.store, this.initialLocation = '/'});
  final DemoStore store;
  final String initialLocation;

  @override
  State<JConnectDemoApp> createState() => _JConnectDemoAppState();
}

class _JConnectDemoAppState extends State<JConnectDemoApp> {
  late final GoRouter _router = buildRouter(initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.store,
      child: Selector<DemoStore, (ThemeVariant, bool)>(
        selector: (_, s) => (s.themeVariant, s.soundOn),
        builder: (context, v, _) {
          Sfx.enabled = v.$2;
          return MaterialApp.router(
            title: 'JConnect Demo',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(AppPalette.of(v.$1)),
            routerConfig: _router,
            builder: (context, child) => Stack(children: [child ?? const SizedBox(), const DemoBadge()]),
          );
        },
      ),
    );
  }

}
