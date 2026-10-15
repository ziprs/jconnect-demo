// Alur demo nyata di simulator/HP (bukan bagian suite unit):
// flutter test integration_test/demo_flow_test.dart -d <device>
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jconnect_demo/app.dart';
import 'package:jconnect_demo/state/demo_store.dart';
import 'package:jconnect_demo/widgets/jc_button.dart';

Future<void> _wait(WidgetTester t, int ms) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _tap(WidgetTester t, Finder f, {int after = 1600}) async {
  await t.ensureVisible(f);
  await _wait(t, 300);
  await t.tap(f);
  await _wait(t, after);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('demo: login → transfer off us → resi → beranda', (t) async {
    final store = DemoStore()..idleResetSeconds = 0;
    await t.pumpWidget(JConnectDemoApp(store: store));
    await _wait(t, 4500); // splash → login + password terketik
    await _tap(t, find.text('Login'), after: 3500);
    await _tap(t, find.byKey(const ValueKey('menu-transfer')), after: 2000);
    await _tap(t, find.text('Transfer ke Tujuan Baru'));
    await _tap(t, find.text('Antar Bank Lain'), after: 900);
    await _tap(t, find.byKey(const ValueKey('field-bank')));
    await _tap(t, find.text('Bank BCA'));
    await t.enterText(find.byKey(const ValueKey('field-norek')), '2121223434');
    await _wait(t, 800);
    FocusManager.instance.primaryFocus?.unfocus();
    await _wait(t, 600);
    await _tap(t, find.text('Lanjut'), after: 2600);
    await _tap(t, find.text('Lanjut').last, after: 1800);
    await t.enterText(find.byKey(const ValueKey('field-nominal')), '250000');
    await _wait(t, 800);
    FocusManager.instance.primaryFocus?.unfocus();
    await _wait(t, 600);
    await _tap(t, find.byKey(const ValueKey('field-purpose')));
    await _tap(t, find.text('Pemindahan Dana'));
    await _tap(t, find.text('Lanjut'), after: 2200);
    await _tap(t, find.widgetWithText(JcButton, 'Konfirmasi'), after: 1500);
    for (var i = 0; i < 6; i++) {
      await t.tap(find.text('${i + 1}').last);
      await _wait(t, 250);
    }
    await _wait(t, 5000); // gembok terbuka → resi + konfeti
    expect(find.text('Berhasil'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('receipt-close')), after: 3500);
    expect(store.accountById('simpeda').balance, 1000000000 - 250000 - 2500);
    await _wait(t, 1500);
  });
}
