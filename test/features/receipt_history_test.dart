import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/data/demo_seed.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/state/demo_store.dart';

import '../helpers.dart';

Txn _commit(DemoStore s) => s.commitTransfer(
  TransferDraft(
    draftId: 'x1',
    kind: TransferKind.offUs,
    bank: DemoSeed.bankByCode('BCA'),
    toNumber: '5566778899',
    toName: 'Fajar Nugroho',
    fromAccountId: 'siklus',
    method: TransferMethod.biFast,
    amount: 100000,
    purpose: 'Pemindahan Dana',
    note: 'Uji',
  ),
);

void main() {
  testWidgets('resi menampilkan Berhasil, penerima, dan total', (t) async {
    final s = DemoStore();
    final txn = _commit(s);
    await pumpApp(t, initial: '/transfer/receipt/${txn.id}', store: s);
    await settle(t, const Duration(seconds: 3));
    expect(find.text('Berhasil'), findsOneWidget);
    expect(find.text('Fajar Nugroho'), findsOneWidget);
    expect(find.text('Rp 102.500'), findsOneWidget);
  });

  testWidgets('Tambahkan ke Favorit menyimpan kontak', (t) async {
    final s = DemoStore();
    final txn = _commit(s);
    await pumpApp(t, initial: '/transfer/receipt/${txn.id}', store: s);
    await settle(t, const Duration(seconds: 3));
    await t.ensureVisible(find.text('Tambahkan ke Favorit'));
    await t.tap(find.text('Tambahkan ke Favorit'));
    await settle(t);
    expect(s.isFavorite('BCA', '5566778899'), isTrue);
  });

  testWidgets('tombol X di resi kembali ke beranda', (t) async {
    final s = DemoStore();
    final txn = _commit(s);
    await pumpApp(t, initial: '/transfer/receipt/${txn.id}', store: s);
    await settle(t, const Duration(seconds: 3));
    await t.tap(find.byKey(const ValueKey('receipt-close')));
    await settle(t, const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
  });

  testWidgets('riwayat menampilkan transaksi baru dan tab kosong', (t) async {
    final s = DemoStore();
    _commit(s);
    await pumpApp(t, initial: '/history', store: s);
    await settle(t);
    expect(find.text('Fajar Nugroho'), findsOneWidget);
    expect(find.text('1 Transaksi Terakhir'), findsOneWidget);
    await t.tap(find.text('Pembelian'));
    await settle(t);
    expect(find.text('Belum ada transaksi yang dilakukan'), findsOneWidget);
  });
}
