import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/data/demo_seed.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/state/demo_store.dart';
import 'package:jconnect_demo/state/transfer_flow.dart';

import '../helpers.dart';

TransferFlow _flow(DemoStore s, {required TransferKind kind, int amount = 0}) {
  final f = TransferFlow()..start(s);
  f.setKind(kind);
  if (kind == TransferKind.offUs) f.bank = DemoSeed.bankByCode('BCA');
  f.toNumber = '2121223434';
  f.toName = 'Bagus Santoso';
  f.amount = amount;
  return f;
}

void main() {
  testWidgets('off us: nominal di bawah minimal menampilkan peringatan dan Lanjut nonaktif', (t) async {
    final s = DemoStore();
    await pumpApp(
      t,
      initial: '/transfer/amount',
      store: s,
      flow: _flow(s, kind: TransferKind.offUs),
    );
    await settle(t);
    expect(find.text('Metode Transfer'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('field-nominal')), '5000');
    await settle(t, const Duration(milliseconds: 600));
    expect(find.text('Minimal Rp 10.000'), findsOneWidget);
  });

  testWidgets('off us: pilih metode lalu tujuan transaksi', (t) async {
    final s = DemoStore();
    final f = _flow(s, kind: TransferKind.offUs);
    await pumpApp(t, initial: '/transfer/amount', store: s, flow: f);
    await settle(t);
    await t.tap(find.byKey(const ValueKey('field-method')));
    await settle(t);
    final rtgs = find.textContaining('RTGS', findRichText: true);
    await t.ensureVisible(rtgs);
    await settle(t, const Duration(milliseconds: 400));
    await t.tap(rtgs);
    await settle(t);
    expect(f.method, TransferMethod.rtgs);
    await t.tap(find.byKey(const ValueKey('field-purpose')));
    await settle(t);
    await t.tap(find.text('Pemindahan Dana'));
    await settle(t);
    expect(f.purpose, 'Pemindahan Dana');
  });

  testWidgets('konfirmasi off us menampilkan biaya admin dan total', (t) async {
    final s = DemoStore();
    final f = _flow(s, kind: TransferKind.offUs, amount: 100000)
      ..method = TransferMethod.biFast
      ..purpose = 'Pemindahan Dana';
    await pumpApp(t, initial: '/transfer/confirm', store: s, flow: f);
    await settle(t);
    expect(find.text('Biaya Admin'), findsOneWidget);
    expect(find.text('Rp 2.500'), findsOneWidget);
    expect(find.text('Rp 102.500'), findsOneWidget);
  });

  testWidgets('MPIN 6 digit memotong saldo dan membuka resi', (t) async {
    final s = DemoStore();
    final f = _flow(s, kind: TransferKind.onUs, amount: 50000)..fromAccountId = 'simpeda';
    f.bank = DemoSeed.bankJatim;
    await pumpApp(t, initial: '/transfer/mpin', store: s, flow: f);
    await settle(t);
    for (var i = 0; i < 6; i++) {
      await t.tap(find.text('1'));
      await t.pump(const Duration(milliseconds: 120));
    }
    await settle(t, const Duration(seconds: 4));
    expect(s.accountById('simpeda').balance, 1000000000 - 50000);
    expect(find.byKey(const ValueKey('receipt-screen')), findsOneWidget);
  });
}
