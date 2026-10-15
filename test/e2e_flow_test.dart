import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jconnect_demo/widgets/jc_button.dart';

import 'helpers.dart';

Future<void> _tap(WidgetTester t, Finder f, [Duration d = const Duration(milliseconds: 1200)]) async {
  await t.ensureVisible(f);
  await t.pump(const Duration(milliseconds: 200));
  await t.tap(f);
  await settle(t, d);
}

Future<void> _mpin(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.tap(find.text('1').last);
    await t.pump(const Duration(milliseconds: 120));
  }
  await settle(t, const Duration(seconds: 4));
}

void main() {
  testWidgets('E2E on us: beranda → transfer → resi → saldo SIMPEDA berkurang', (t) async {
    final s = await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await _tap(t, find.byKey(const ValueKey('menu-transfer')));
    await _tap(t, find.text('Transfer ke Tujuan Baru'));
    await _tap(t, find.text('Antar Bank Jatim'), const Duration(milliseconds: 600));
    await t.enterText(find.byKey(const ValueKey('field-norek')), '1234567888');
    await settle(t, const Duration(milliseconds: 400));
    await _tap(t, find.text('Lanjut'), const Duration(seconds: 2));
    expect(find.text('Muhammad Nukman'), findsOneWidget);
    await _tap(t, find.text('Lanjut').last);
    await t.enterText(find.byKey(const ValueKey('field-nominal')), '50000');
    await settle(t, const Duration(milliseconds: 500));
    await _tap(t, find.text('Lanjut'));
    expect(find.text('Konfirmasi'), findsWidgets);
    await _tap(t, find.widgetWithText(JcButton, 'Konfirmasi'));
    await _mpin(t);
    expect(find.text('Berhasil'), findsOneWidget);
    expect(s.accountById('simpeda').balance, 999950000);
    await _tap(t, find.byKey(const ValueKey('receipt-close')), const Duration(seconds: 3));
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
    expect(find.text('Rp 999.950.000'), findsOneWidget);
  });

  testWidgets('E2E off us BI-FAST: saldo SIKLUS berkurang nominal + biaya', (t) async {
    final s = await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await _tap(t, find.byKey(const ValueKey('menu-transfer')));
    await _tap(t, find.text('Transfer ke Tujuan Baru'));
    await _tap(t, find.text('Antar Bank Lain'), const Duration(milliseconds: 600));
    await _tap(t, find.byKey(const ValueKey('field-bank')));
    await _tap(t, find.text('Bank BCA'));
    await t.enterText(find.byKey(const ValueKey('field-norek')), '2121223434');
    await settle(t, const Duration(milliseconds: 400));
    await _tap(t, find.text('Simpeda 0123567891'));
    await _tap(t, find.text('SIKLUS'));
    await _tap(t, find.text('Lanjut'), const Duration(seconds: 2));
    expect(find.text('Bagus Santoso'), findsOneWidget);
    await _tap(t, find.text('Lanjut').last);
    // metode default BI-FAST sudah terpilih
    expect(find.textContaining('BI Fast'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('field-nominal')), '100000');
    await settle(t, const Duration(milliseconds: 500));
    await _tap(t, find.byKey(const ValueKey('field-purpose')));
    await _tap(t, find.text('Pemindahan Dana'));
    await _tap(t, find.text('Lanjut'));
    expect(find.text('Rp 102.500'), findsOneWidget);
    await _tap(t, find.widgetWithText(JcButton, 'Konfirmasi'));
    await _mpin(t);
    expect(find.text('Berhasil'), findsOneWidget);
    expect(s.accountById('siklus').balance, 999897500);
    expect(s.txns.length, 1);
  });
}
