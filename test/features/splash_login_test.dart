import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/state/demo_store.dart';

import '../helpers.dart';

void main() {
  testWidgets('splash berpindah ke login', (t) async {
    await pumpApp(t);
    expect(find.byKey(const ValueKey('splash-screen')), findsOneWidget);
    await settle(t, const Duration(seconds: 4));
    expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
    expect(find.textContaining('Prita Maharani'), findsOneWidget);
  });

  testWidgets('tombol Login membuka Beranda', (t) async {
    await pumpApp(t, initial: '/login');
    await settle(t, const Duration(seconds: 2));
    await t.tap(find.text('Login'));
    await settle(t, const Duration(seconds: 3));
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
  });

  testWidgets('Login mengembalikan saldo ke 1 miliar & menghapus riwayat sesi sebelumnya', (t) async {
    final s = DemoStore();
    s.commitTransfer(const TransferDraft(
      draftId: 'x',
      kind: TransferKind.onUs,
      bank: Bank('JATIM', 'Bank Jatim'),
      toNumber: '1234567888',
      toName: 'Muhammad Nukman',
      fromAccountId: 'simpeda',
      method: null,
      amount: 500000,
      purpose: null,
      note: '',
    ));
    expect(s.accountById('simpeda').balance, lessThan(1000000000));
    await pumpApp(t, initial: '/login', store: s);
    await settle(t, const Duration(seconds: 2));
    await t.tap(find.text('Login'));
    await settle(t, const Duration(seconds: 3));
    for (final a in s.accounts) {
      expect(a.balance, 1000000000);
    }
    expect(s.txns, isEmpty);
    expect(find.text('Rp 1.000.000.000'), findsWidgets);
  });

  testWidgets('Lupa Password memunculkan sheet sedang dikembangkan', (t) async {
    await pumpApp(t, initial: '/login');
    await settle(t);
    await t.tap(find.text('Lupa Password ?'));
    await settle(t);
    expect(find.text('Fitur sedang dikembangkan'), findsOneWidget);
  });
}
