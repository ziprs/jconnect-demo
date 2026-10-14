// Alur biller nyata di emulator/HP: flutter test integration_test/bill_demo_test.dart -d <device>
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jconnect_demo/app.dart';
import 'package:jconnect_demo/motion/sfx.dart';
import 'package:jconnect_demo/state/demo_store.dart';
import 'package:jconnect_demo/widgets/jc_button.dart';

Future<void> _wait(WidgetTester t, int ms) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 16));
  }
}

/// Tunggu sampai [f] muncul (maks [ms]) — emulator bisa lambat.
Future<void> _waitFor(WidgetTester t, Finder f, {int ms = 15000}) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (f.evaluate().isEmpty && DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _tap(WidgetTester t, Finder f, {int after = 1500}) async {
  await _waitFor(t, f);
  await t.ensureVisible(f);
  await _wait(t, 300);
  await t.tap(f);
  await _wait(t, after);
}

Future<void> _type(WidgetTester t, String key, String text) async {
  await _waitFor(t, find.byKey(ValueKey(key)));
  await t.enterText(find.byKey(ValueKey(key)), text);
  await _wait(t, 700);
  FocusManager.instance.primaryFocus?.unfocus();
  await _wait(t, 600);
}

Future<void> _pay(WidgetTester t) async {
  await _tap(t, find.widgetWithText(JcButton, 'Konfirmasi'), after: 1500);
  await _waitFor(t, find.text('6'));
  await _wait(t, 600);
  for (var i = 0; i < 6; i++) {
    await t.tap(find.text('${i + 1}').last);
    await _wait(t, 220);
  }
  await _wait(t, 5000);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('demo fitur: QRIS → Tarik Tunai → Tiket Wisata', (t) async {
    Sfx.forceMute = true;
    final store = DemoStore()..idleResetSeconds = 0;
    await t.pumpWidget(JConnectDemoApp(store: store));
    await _waitFor(t, find.text('Login'));
    await _wait(t, 1500);
    await _tap(t, find.text('Login'), after: 3500);
    // QRIS (tombol tengah navbar → layar pindai)
    await _tap(t, find.byKey(const ValueKey('nav-qris')), after: 2500);
    await _tap(t, find.byKey(const ValueKey('qr-frame')), after: 2200);
    await _type(t, 'field-qris-amount', '75000');
    await _type(t, 'field-qris-tips', '5000');
    await _tap(t, find.text('Lanjut'), after: 1800);
    await _pay(t);
    await _tap(t, find.byKey(const ValueKey('receipt-close')), after: 3000);
    // Tarik Tunai lewat Lainnya → Cardless
    await _tap(t, find.text('Lainnya').last, after: 1800);
    await _tap(t, find.byKey(const ValueKey('menu-Cardless')), after: 1500);
    await _tap(t, find.byKey(const ValueKey('cl-Tarik Tunai')), after: 1500);
    await _tap(t, find.byKey(const ValueKey('amt-150000')), after: 900);
    await _tap(t, find.text('Lanjut'), after: 1800);
    await _pay(t);
    await _wait(t, 1500);
    await _tap(t, find.byKey(const ValueKey('receipt-close')), after: 3000);
    // Gaya Hidup → Tiket Wisata
    await _tap(t, find.text('Gaya Hidup').first, after: 1500);
    await _tap(t, find.byKey(const ValueKey('ls-Tiket Wisata')), after: 1800);
    await _tap(t, find.byKey(const ValueKey('dest-jp2')), after: 1800);
    await _tap(t, find.byKey(const ValueKey('ticket-0')), after: 1200);
    await _tap(t, find.byKey(const ValueKey('visitor-plus')), after: 600);
    await _tap(t, find.text('Tambah pengunjung'), after: 1800);
    await _tap(t, find.byKey(const ValueKey('agree')), after: 600);
    await _tap(t, find.text('Lanjutkan'), after: 1800);
    await _pay(t);
    expect(find.text('Pembelian Tiket Wisata'), findsOneWidget);
    await _wait(t, 2500);
  });
}
