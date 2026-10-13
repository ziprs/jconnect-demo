// Alat bantu (bukan bagian suite): render layar dengan font & gambar asli ke PNG.
// Jalankan: flutter test test_tools/shot_test.dart --update-goldens --dart-define=ROUTE=/home --dart-define=AT=2500 --dart-define=NAME=home
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/app.dart';
import 'package:jconnect_demo/motion/sfx.dart';
import 'package:jconnect_demo/motion/tilt_card.dart';
import 'package:jconnect_demo/data/demo_seed.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/state/demo_store.dart';
import 'package:jconnect_demo/state/transfer_flow.dart';

const route = String.fromEnvironment('ROUTE', defaultValue: '/home');
const at = int.fromEnvironment('AT', defaultValue: 2500);
const name = String.fromEnvironment('NAME', defaultValue: 'shot');
const scrollY = int.fromEnvironment('SCROLL', defaultValue: 0);
const tall = int.fromEnvironment('H', defaultValue: 844);

Future<void> _loadFonts() async {
  final loader = FontLoader('PlusJakartaSans');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$w.ttf'));
  }
  await loader.load();
  final mi = FontLoader('MaterialIcons')..addFont(_materialIcons());
  await mi.load();
}

Future<ByteData> _materialIcons() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  final f = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  return ByteData.sublistView(await f.readAsBytes());
}

void main() {
  testWidgets('shot', (t) async {
    Sfx.forceMute = true;
    TiltCard.sensorsEnabled = false;
    await t.runAsync(_loadFonts);
    t.view.physicalSize = Size(390 * 2, tall * 2.0);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final store = DemoStore();
    final flow = TransferFlow()..start(store);
    if (route.startsWith('/transfer/') && route != '/transfer/form' && route != '/transfer/banks') {
      flow.setKind(const String.fromEnvironment('KIND') == 'onus' ? TransferKind.onUs : TransferKind.offUs);
      if (flow.kind == TransferKind.offUs) {
        flow.bank = DemoSeed.bankByCode('BCA');
        flow.method = TransferMethod.biFast;
        flow.purpose = 'Pemindahan Dana';
      }
      flow.toNumber = '2121223434';
      flow.toName = 'Bagus Santoso';
      flow.amount = 3500000;
      flow.note = 'Bayar sekolah';
    }
    var loc = route;
    if (route == '/receipt' || route == '/history') {
      final f = TransferFlow()..start(store);
      f.setKind(TransferKind.offUs);
      f.bank = DemoSeed.bankByCode('BCA');
      f.method = TransferMethod.biFast;
      f.purpose = 'Pemindahan Dana';
      f.toNumber = '2121223434';
      f.toName = 'Bagus Santoso';
      f.amount = 3500000;
      f.note = 'Bayar sekolah';
      final txn = store.commitTransfer(f.toDraft());
      loc = route == '/receipt' ? '/transfer/receipt/${txn.id}' : '/history';
    }
    await t.pumpWidget(JConnectDemoApp(store: store, initialLocation: loc, flow: flow));
    for (var i = 0; i < at ~/ 100; i++) {
      await t.pump(const Duration(milliseconds: 100));
      if (i % 5 == 0) await t.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
    }
    if (scrollY > 0) {
      await t.drag(find.byType(Scrollable).first, Offset(0, -scrollY.toDouble()));
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }
    // beri waktu decode gambar
    for (var i = 0; i < 4; i++) {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 150)));
      await t.pump(const Duration(milliseconds: 50));
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/$name.png'));
  });
}
