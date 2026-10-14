import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/data/demo_seed.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/state/demo_store.dart';

import '../helpers.dart';

void _spend(DemoStore s) => s.commitTransfer(
  TransferDraft(
    draftId: 'z',
    kind: TransferKind.onUs,
    bank: DemoSeed.bankJatim,
    toNumber: '1234567888',
    toName: 'Muhammad Nukman',
    fromAccountId: 'simpeda',
    method: null,
    amount: 50000,
    purpose: null,
    note: '',
  ),
);

Future<void> _enterPin(WidgetTester t, String pin) async {
  for (final d in pin.split('')) {
    await t.tap(find.text(d).last);
    await t.pump(const Duration(milliseconds: 100));
  }
  await settle(t);
}

void main() {
  testWidgets('panel petugas: PIN salah ditolak, PIN benar membuka panel', (t) async {
    await pumpApp(t, initial: '/staff');
    await settle(t);
    await _enterPin(t, '1111');
    expect(find.text('Reset Demo'), findsNothing);
    await _enterPin(t, '2468');
    expect(find.text('Reset Demo'), findsOneWidget);
  });

  testWidgets('Reset Demo mengembalikan saldo seed dan ke splash', (t) async {
    final s = DemoStore();
    _spend(s);
    await pumpApp(t, initial: '/staff', store: s);
    await settle(t);
    await _enterPin(t, '2468');
    await t.tap(find.text('Reset Demo'));
    await settle(t);
    await t.tap(find.text('Ya, Reset'));
    await settle(t, const Duration(milliseconds: 600));
    expect(s.accountById('simpeda').balance, 1000000000);
    expect(find.byKey(const ValueKey('splash-screen')), findsOneWidget);
    await settle(t, const Duration(seconds: 4));
  });

  testWidgets('idle 90 dtk tanpa sentuhan → reset ke splash', (t) async {
    final s = DemoStore();
    _spend(s);
    await pumpApp(t, initial: '/home', store: s);
    await settle(t, const Duration(seconds: 2));
    await t.pump(const Duration(seconds: 85));
    expect(find.textContaining('Kembali ke awal'), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
    await settle(t, const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('splash-screen')), findsOneWidget);
    expect(s.accountById('simpeda').balance, 1000000000);
    await settle(t, const Duration(seconds: 4));
  });

  testWidgets('idle saat sheet terbuka → sheet tertutup dan kembali ke splash', (t) async {
    final s = DemoStore();
    await pumpApp(t, initial: '/home', store: s);
    await settle(t, const Duration(seconds: 2));
    await t.tap(find.text('Pendidikan'));
    await settle(t);
    expect(find.text('Fitur sedang dikembangkan'), findsOneWidget);
    await t.pump(const Duration(seconds: 92));
    await settle(t, const Duration(milliseconds: 800));
    expect(find.text('Fitur sedang dikembangkan'), findsNothing);
    expect(find.byKey(const ValueKey('splash-screen')), findsOneWidget);
    await settle(t, const Duration(seconds: 4));
  });

  testWidgets('tekan lama logo beranda ±3 dtk membuka panel petugas', (t) async {
    await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    final logo = find.byKey(const ValueKey('home-logo'));
    final g = await t.startGesture(t.getCenter(logo));
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 2600));
    await g.up();
    await settle(t);
    expect(find.text('Masukkan PIN Petugas'), findsOneWidget);
  });

  testWidgets('tekan logo sebentar tidak membuka panel', (t) async {
    await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    final g = await t.startGesture(t.getCenter(find.byKey(const ValueKey('home-logo'))));
    await t.pump(const Duration(milliseconds: 900));
    await g.up();
    await settle(t, const Duration(seconds: 3));
    expect(find.text('Masukkan PIN Petugas'), findsNothing);
  });

  testWidgets('sentuhan menunda reset idle', (t) async {
    final s = DemoStore();
    await pumpApp(t, initial: '/home', store: s);
    await settle(t, const Duration(seconds: 2));
    await t.pump(const Duration(seconds: 60));
    await t.tapAt(const Offset(200, 400));
    await t.pump(const Duration(seconds: 60));
    expect(find.byKey(const ValueKey('splash-screen')), findsNothing);
    await settle(t, const Duration(seconds: 2));
  });

  testWidgets('idle dimatikan → tidak pernah reset', (t) async {
    final s = DemoStore()..idleResetSeconds = 0;
    await pumpApp(t, initial: '/home', store: s);
    await settle(t, const Duration(seconds: 2));
    await t.pump(const Duration(seconds: 300));
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
  });
}
