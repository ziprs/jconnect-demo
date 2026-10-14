import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'motion/sfx.dart';
import 'router.dart';
import 'state/bill_flow.dart';
import 'state/demo_store.dart';
import 'state/idle_watcher.dart';
import 'state/transfer_flow.dart';
import 'theme/app_palette.dart';
import 'theme/app_theme.dart';
import 'widgets/demo_badge.dart';

class JConnectDemoApp extends StatefulWidget {
  const JConnectDemoApp({super.key, required this.store, this.initialLocation = '/', this.flow, this.bill});
  final DemoStore store;
  final TransferFlow? flow;
  final BillFlow? bill;
  final String initialLocation;

  @override
  State<JConnectDemoApp> createState() => _JConnectDemoAppState();
}

class _JConnectDemoAppState extends State<JConnectDemoApp> {
  late final GoRouter _router = buildRouter(initialLocation: widget.initialLocation);
  late final TransferFlow _flow = widget.flow ?? TransferFlow();
  late final BillFlow _bill = widget.bill ?? BillFlow();

  @override
  void dispose() {
    _router.dispose();
    _flow.dispose();
    _bill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.store),
        ChangeNotifierProvider.value(value: _flow),
        ChangeNotifierProvider.value(value: _bill),
      ],
      child: Selector<DemoStore, (ThemeVariant, bool)>(
        selector: (_, s) => (s.themeVariant, s.soundOn),
        builder: (context, v, _) {
          Sfx.enabled = v.$2;
          return MaterialApp.router(
            title: 'JConnect Demo',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(AppPalette.of(v.$1)),
            routerConfig: _router,
            // default: ikon status bar gelap (layar berlatar putih); Beranda menimpanya dengan putih
            builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
              child: Stack(
                children: [
                  IdleWatcher(router: _router, child: child ?? const SizedBox()),
                  const DemoBadge(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
