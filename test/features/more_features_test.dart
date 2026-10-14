import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/domain/billing.dart';
import 'package:jconnect_demo/domain/lifestyle.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/widgets/jc_button.dart';

import '../helpers.dart';

Future<void> _tap(WidgetTester t, Finder f, [Duration d = const Duration(milliseconds: 1200)]) async {
  await t.ensureVisible(f);
  await t.pump(const Duration(milliseconds: 200));
  await t.tap(f);
  await settle(t, d);
}

Future<void> _pay(WidgetTester t) async {
  await _tap(t, find.widgetWithText(JcButton, 'Konfirmasi'));
  for (var i = 0; i < 6; i++) {
    await t.tap(find.text('1').last);
    await t.pump(const Duration(milliseconds: 120));
  }
  await settle(t, const Duration(seconds: 4));
}

void main() {
  testWidgets('QRIS: pindai → bayar Rp 100.000 + tips Rp 10.000 → saldo −110.000', (t) async {
    final s = await pumpApp(t, initial: '/qris');
    await settle(t);
    expect(find.text('Tampilkan Kode QRIS'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('qr-frame')), const Duration(seconds: 2));
    expect(find.text('Pembayaran QR'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('field-qris-amount')), '100000');
    await t.enterText(find.byKey(const ValueKey('field-qris-tips')), '10000');
    await settle(t, const Duration(milliseconds: 500));
    await _tap(t, find.text('Lanjut'));
    expect(find.text('Rp 110.000'), findsOneWidget);
    await _pay(t);
    expect(find.text('Pembayaran QRIS'), findsOneWidget);
    expect(s.accountById('simpeda').balance, 1000000000 - 110000);
  });

  testWidgets('QRIS: tombol Bayar menampilkan QR dengan hitung mundur', (t) async {
    await pumpApp(t, initial: '/qris');
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('qris-Bayar')));
    expect(find.text('Tunjukkan kode ini ke kasir'), findsOneWidget);
    expect(find.textContaining('Berlaku 0'), findsOneWidget);
  });

  testWidgets('Tarik Tunai: nominal bukan kelipatan → pesan; 150.000 → resi kode transaksi', (t) async {
    final s = await pumpApp(t, initial: '/cardless');
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('cl-Tarik Tunai')));
    await t.enterText(find.byKey(const ValueKey('field-tarik')), '120000');
    await settle(t, const Duration(milliseconds: 500));
    expect(find.text(msgTarikMultiple), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('amt-150000')), const Duration(milliseconds: 600));
    await _tap(t, find.text('Lanjut'));
    await _pay(t);
    expect(find.text('Tarik Tunai Tanpa Kartu'), findsOneWidget);
    expect(find.text('Kode Transaksi'), findsOneWidget);
    expect(s.txns.first.category, TxnCategory.tunai);
    expect(s.accountById('simpeda').balance, 1000000000 - 150000);
  });

  testWidgets('Gaya Hidup: beranda → Tiket Wisata → Jatim Park 2 → 2 pengunjung → e-tiket', (t) async {
    final s = await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await _tap(t, find.text('Gaya Hidup').first);
    await _tap(t, find.byKey(const ValueKey('ls-Tiket Wisata')));
    await _tap(t, find.byKey(const ValueKey('dest-jp2')));
    expect(find.text('JATIM PARK 2'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('ticket-0')));
    await t.tap(find.byKey(const ValueKey('visitor-plus')));
    await settle(t, const Duration(milliseconds: 400));
    expect(find.text('2 Orang'), findsOneWidget);
    await _tap(t, find.text('Tambah pengunjung'));
    expect(find.text('Form Pemesanan'), findsOneWidget);
    await _tap(t, find.text('Lanjutkan'));
    expect(find.textContaining('Syarat & Ketentuan terlebih dahulu'), findsOneWidget);
    await _tap(t, find.text('OK'));
    await _tap(t, find.byKey(const ValueKey('agree')), const Duration(milliseconds: 500));
    await _tap(t, find.text('Lanjutkan'));
    await _pay(t);
    expect(find.text('Pembelian Tiket Wisata'), findsOneWidget);
    final price = destinationById('jp2').tickets.first.price;
    expect(s.accountById('simpeda').balance, 1000000000 - price * 2 - wisataServiceFee);
    expect(s.txns.first.qrData, contains('ETIKET'));
  });

  testWidgets('Gaya Hidup: Tiket Pesawat masih sedang dikembangkan', (t) async {
    await pumpApp(t, initial: '/lifestyle');
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('ls-Tiket Pesawat')));
    expect(find.text('Fitur sedang dikembangkan'), findsOneWidget);
  });
}
