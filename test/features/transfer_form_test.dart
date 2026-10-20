import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/data/demo_seed.dart';
import 'package:jconnect_demo/domain/transfer_rules.dart';

import '../helpers.dart';

Future<void> _openForm(WidgetTester t) async {
  await pumpApp(t, initial: '/transfer');
  await settle(t);
  await t.tap(find.text('Transfer ke Tujuan Baru'));
  await settle(t);
}

void main() {
  testWidgets('daftar favorit menampilkan kontak favorit', (t) async {
    await pumpApp(t, initial: '/transfer');
    await settle(t);
    expect(find.text('Muhammad Nukman'), findsOneWidget);
    await t.tap(find.text('Daftar Transfer'));
    await settle(t);
    expect(find.text('Bagus Santoso'), findsOneWidget);
  });

  testWidgets('demo: nomor bebas (mis. 123) langsung memunculkan nama penerima', (t) async {
    await _openForm(t);
    await t.tap(find.text('Antar Bank Jatim'));
    await settle(t, const Duration(milliseconds: 500));
    await t.enterText(find.byKey(const ValueKey('field-norek')), '123');
    await settle(t, const Duration(milliseconds: 500));
    await t.tap(find.text('Lanjut'));
    await settle(t);
    expect(find.text(TransferRules.msgNotFound), findsNothing);
    expect(find.textContaining(TransferRules.resolveName('123', DemoSeed.contacts)), findsWidgets);
  });

  testWidgets('rekening sendiri sebagai tujuan ditolak', (t) async {
    await _openForm(t);
    await t.tap(find.text('Antar Bank Jatim'));
    await settle(t, const Duration(milliseconds: 500));
    await t.enterText(find.byKey(const ValueKey('field-norek')), DemoSeed.accounts.first.number);
    await settle(t, const Duration(milliseconds: 500));
    await t.tap(find.text('Lanjut'));
    await settle(t);
    expect(find.text(TransferRules.msgSame), findsOneWidget);
  });

  testWidgets('nomor valid menampilkan sheet rekening tujuan dengan nama', (t) async {
    await _openForm(t);
    await t.tap(find.text('Antar Bank Jatim'));
    await settle(t, const Duration(milliseconds: 500));
    await t.enterText(find.byKey(const ValueKey('field-norek')), '5566778899');
    await settle(t, const Duration(milliseconds: 500));
    await t.tap(find.text('Lanjut'));
    await settle(t);
    expect(find.text('Rekening Tujuan'), findsOneWidget);
    expect(find.text(TransferRules.resolveName('5566778899', DemoSeed.contacts)), findsOneWidget);
  });

  testWidgets('antar bank lain wajib memilih bank dari daftar', (t) async {
    await _openForm(t);
    await t.tap(find.text('Antar Bank Lain'));
    await settle(t, const Duration(milliseconds: 600));
    await t.tap(find.byKey(const ValueKey('field-bank')));
    await settle(t);
    expect(find.text('Daftar Bank'), findsOneWidget);
    await t.tap(find.text('Bank BCA'));
    await settle(t);
    expect(find.text('Bank BCA'), findsOneWidget);
  });
}
