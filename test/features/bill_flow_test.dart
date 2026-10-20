import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/domain/billing.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/state/demo_store.dart';
import 'package:jconnect_demo/widgets/jc_button.dart';

import '../helpers.dart';

Future<void> _tap(WidgetTester t, Finder f, [Duration d = const Duration(milliseconds: 1200)]) async {
  await t.ensureVisible(f);
  await t.pump(const Duration(milliseconds: 200));
  await t.tap(f);
  await settle(t, d);
}

Future<void> _type(WidgetTester t, String key, String text) async {
  await t.enterText(find.byKey(ValueKey(key)), text);
  await settle(t, const Duration(milliseconds: 500));
}

Future<void> _confirmAndPay(WidgetTester t) async {
  await _tap(t, find.widgetWithText(JcButton, 'Konfirmasi'));
  for (var i = 0; i < 6; i++) {
    await t.tap(find.text('1').last);
    await t.pump(const Duration(milliseconds: 120));
  }
  await settle(t, const Duration(seconds: 4));
}

void main() {
  testWidgets('Pulsa: beranda → nomor XL → 25.000 → resi, saldo −26.500, riwayat Pembelian', (t) async {
    final s = await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await _tap(t, find.text('Pulsa').first);
    await _type(t, 'field-phone', '087889172727');
    expect(find.text('XL Axiata'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('amt-25000')), const Duration(milliseconds: 600));
    expect(find.text('Rp 26.500'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('btn-next')));
    expect(find.text('Pulsa'), findsWidgets);
    await _confirmAndPay(t);
    expect(find.text('Pembelian Pulsa'), findsOneWidget);
    expect(s.accountById('simpeda').balance, 1000000000 - 26500);
    expect(s.txns.first.category, TxnCategory.pembelian);
  });

  testWidgets('Paket Data: Telkomsel → paket pertama → resi Nama Paket', (t) async {
    final s = await pumpApp(t, initial: '/bill/paket');
    await settle(t);
    await _type(t, 'field-phone', '081234567890');
    expect(find.text('Telkomsel'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('pkg-0')), const Duration(milliseconds: 600));
    await _tap(t, find.byKey(const ValueKey('btn-next')));
    expect(find.text('Nama Paket'), findsOneWidget);
    await _confirmAndPay(t);
    expect(find.text('Pembelian Paket Data'), findsOneWidget);
    expect(s.accountById('simpeda').balance, 1000000000 - packagesFor(Operator.telkomsel).first.price - paketAdmin);
  });

  testWidgets('demo: nomor HP bebas (operator tak dikenal) tetap memunculkan nama akun', (t) async {
    await pumpApp(t, initial: '/bill/ewallet/gopay');
    await settle(t);
    await _type(t, 'field-phone', '0700123');
    await _tap(t, find.byKey(const ValueKey('amt-100000')), const Duration(milliseconds: 600));
    await _tap(t, find.text('Lanjut'), const Duration(seconds: 2));
    expect(find.text(ewalletAccountName(EWallet.gopay, '0700123')), findsOneWidget);
  });

  testWidgets('E-Wallet GoPay: isi ulang 100.000 → saldo −101.000', (t) async {
    final s = await pumpApp(t, initial: '/bill/ewallet/gopay');
    await settle(t);
    await _type(t, 'field-phone', '081234567890');
    await _tap(t, find.byKey(const ValueKey('amt-100000')), const Duration(milliseconds: 600));
    await _tap(t, find.text('Lanjut'), const Duration(seconds: 2));
    expect(find.text(ewalletAccountName(EWallet.gopay, '081234567890')), findsOneWidget);
    await _confirmAndPay(t);
    expect(find.text('Isi Ulang GOPAY'), findsOneWidget);
    expect(s.accountById('simpeda').balance, 1000000000 - 101000);
  });

  testWidgets('PLN Token: resi menampilkan Stroom/Token 20 digit', (t) async {
    final s = await pumpApp(t, initial: '/bill/pln/token');
    await settle(t);
    await _type(t, 'field-pln', '12345588612');
    await _tap(t, find.byKey(const ValueKey('amt-100000')), const Duration(milliseconds: 600));
    await _tap(t, find.byKey(const ValueKey('btn-next')));
    expect(find.text('PLN Prabayar'), findsOneWidget);
    await _confirmAndPay(t);
    expect(find.text('Pembelian PLN'), findsOneWidget);
    expect(find.text('Stroom/Token'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d{4}-\d{4}-\d{4}-\d{4}-\d{4}$')), findsOneWidget);
    expect(s.accountById('simpeda').balance, 1000000000 - 102500);
  });

  testWidgets('PLN Pascabayar: ID bebas (mis. 123) → nama pelanggan muncul', (t) async {
    await pumpApp(t, initial: '/bill/pln/tagihan');
    await settle(t);
    await _type(t, 'field-pln', '123');
    await _tap(t, find.text('Lanjut'), const Duration(seconds: 2));
    expect(find.text(msgPlnShort), findsNothing);
    expect(find.textContaining(plnCustomer('123').name), findsWidgets);
  });

  testWidgets('PLN Pascabayar: tagihan → resi Pembayaran PLN', (t) async {
    final s = await pumpApp(t, initial: '/bill/pln/tagihan');
    await settle(t);
    await _type(t, 'field-pln', '12345678900');
    await _tap(t, find.text('Lanjut'), const Duration(seconds: 2));
    expect(find.text('Rp Tag PLN'), findsOneWidget);
    await _confirmAndPay(t);
    expect(find.text('Pembayaran PLN'), findsOneWidget);
    expect(s.txns.first.category, TxnCategory.pembayaran);
  });

  testWidgets('PDAM: pilih wilayah → rincian tagihan → resi', (t) async {
    final s = await pumpApp(t, initial: '/bill/pdam');
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('field-region')));
    await _tap(t, find.text('Kota Surabaya'));
    await _type(t, 'field-pdam', '12345678');
    await _tap(t, find.text('Lanjut'), const Duration(seconds: 2));
    expect(find.text('Rincian Tagihan'), findsOneWidget);
    await _confirmAndPay(t);
    expect(find.text('Pembayaran PDAM'), findsOneWidget);
    final b = pdamBill('Kota Surabaya', '12345678');
    expect(s.accountById('simpeda').balance, 1000000000 - b.amount - pdamAdmin);
  });

  testWidgets('BPJS: VA bebas (mis. 1234) 2 bulan → nama peserta → resi', (t) async {
    final s = await pumpApp(t, initial: '/bill/bpjs/kesehatan');
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('field-months')));
    await _tap(t, find.byKey(const ValueKey('month-2')));
    await _type(t, 'field-va', '1234');
    await _tap(t, find.text('Lanjut'), const Duration(seconds: 2));
    expect(find.text(msgBpjsInvalid), findsNothing);
    expect(find.text('Total Peserta'), findsOneWidget);
    expect(find.textContaining(bpjsBill('1234', 2).name), findsWidgets);
    await _confirmAndPay(t);
    expect(find.text('Pembayaran BPJS'), findsOneWidget);
    final b = bpjsBill('1234', 2);
    expect(s.accountById('simpeda').balance, 1000000000 - b.total - bpjsAdmin);
  });

  testWidgets('Menu Utama: dari Lainnya; Multifinance segera, Pajak aktif, pencarian', (t) async {
    await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await _tap(t, find.text('Lainnya').first);
    expect(find.text('Menu Utama'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('menu-Multifinance')));
    expect(find.text('Fitur sedang dikembangkan'), findsOneWidget);
    await _tap(t, find.text('Mengerti'));
    await _tap(t, find.byKey(const ValueKey('menu-Pajak')));
    expect(find.text('Pembayaran Terakhir'), findsOneWidget);
    await _tap(t, find.byIcon(Icons.arrow_back_rounded).last);
    await t.scrollUntilVisible(
      find.byKey(const ValueKey('menu-search')),
      -300,
      scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
    );
    await t.enterText(find.byKey(const ValueKey('menu-search')), 'pdam');
    await settle(t, const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('menu-Pulsa')), findsNothing);
    await _tap(t, find.byKey(const ValueKey('menu-PDAM')));
    expect(find.text('Pilih Wilayah'), findsWidgets);
  });

  testWidgets('riwayat: tab Pembayaran hanya berisi pembayaran', (t) async {
    final s = DemoStore();
    await pumpApp(t, initial: '/bill/pln/tagihan', store: s);
    await settle(t);
    await _type(t, 'field-pln', '12345678900');
    await _tap(t, find.text('Lanjut'), const Duration(seconds: 2));
    await _confirmAndPay(t);
    await _tap(t, find.byKey(const ValueKey('receipt-close')), const Duration(seconds: 3));
    await _tap(t, find.byKey(const ValueKey('fab-last-txn')), const Duration(seconds: 2));
    await _tap(t, find.byKey(const ValueKey('htab-Pembayaran')));
    expect(find.textContaining('Tagihan PLN'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('htab-Pembelian')), const Duration(seconds: 2));
    expect(find.text('Belum ada transaksi yang dilakukan'), findsOneWidget);
  });
}
