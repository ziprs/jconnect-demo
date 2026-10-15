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

  testWidgets('demo biller: pulsa → PLN token → menu utama → PDAM', (t) async {
    Sfx.forceMute = true; // pemutar audio meninggalkan ticker posisi saat test dibongkar
    final store = DemoStore()..idleResetSeconds = 0;
    await t.pumpWidget(JConnectDemoApp(store: store));
    await _wait(t, 4500);
    await _tap(t, find.text('Login'), after: 3500);
    // Pulsa
    await _tap(t, find.text('Pulsa').first, after: 1500);
    await _type(t, 'field-phone', '087889172727');
    await _tap(t, find.byKey(const ValueKey('amt-25000')), after: 900);
    await _tap(t, find.byKey(const ValueKey('btn-next')), after: 2500);
    await _pay(t);
    expect(find.text('Pembelian Pulsa'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('receipt-close')), after: 3000);
    // Lainnya → Menu Utama → PLN Prabayar
    await _tap(t, find.text('Lainnya').last, after: 1800);
    await _tap(t, find.byKey(const ValueKey('menu-PLN Prabayar')), after: 1500);
    await _type(t, 'field-pln', '12345588612');
    await _tap(t, find.byKey(const ValueKey('amt-100000')), after: 900);
    await _tap(t, find.byKey(const ValueKey('btn-next')), after: 2500);
    await _pay(t);
    expect(find.text('Stroom/Token'), findsOneWidget);
    await _wait(t, 1500);
    await _tap(t, find.byKey(const ValueKey('receipt-close')), after: 3000);
    expect(store.accountById('simpeda').balance, 1000000000 - 26500 - 102500);
  });
}
