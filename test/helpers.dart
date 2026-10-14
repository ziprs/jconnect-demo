import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/app.dart';
import 'package:jconnect_demo/motion/sfx.dart';
import 'package:jconnect_demo/motion/tilt_card.dart';
import 'package:jconnect_demo/state/bill_flow.dart';
import 'package:jconnect_demo/state/demo_store.dart';
import 'package:jconnect_demo/state/transfer_flow.dart';

/// Ukuran layar HP (iPhone 13/14) & matikan sensor/suara di test.
Future<DemoStore> pumpApp(WidgetTester t, {String initial = '/', DemoStore? store, TransferFlow? flow, BillFlow? bill}) async {
  Sfx.forceMute = true;
  TiltCard.sensorsEnabled = false;
  t.view.physicalSize = const Size(390 * 3, 844 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final s = store ?? DemoStore();
  await t.pumpWidget(JConnectDemoApp(store: s, initialLocation: initial, flow: flow, bill: bill));
  await t.pump();
  return s;
}

/// Jalankan animasi beberapa saat tanpa menunggu animasi berulang selesai.
Future<void> settle(WidgetTester t, [Duration d = const Duration(milliseconds: 1500)]) async {
  const step = Duration(milliseconds: 100);
  for (var e = Duration.zero; e < d; e += step) {
    await t.pump(step);
  }
}
