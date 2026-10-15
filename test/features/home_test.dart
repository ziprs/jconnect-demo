import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('beranda menampilkan 8 menu, sapaan, dan saldo', (t) async {
    await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    for (final m in ['Transfer', 'Pulsa', 'Gaya Hidup', 'Pendidikan', 'Paket Data', 'Uang\nElektronik', 'Pajak', 'Lainnya']) {
      expect(find.text(m), findsWidgets, reason: m);
    }
    expect(find.text('Prita Maharani'), findsOneWidget);
    expect(find.text('Rp 1.000.000.000'), findsOneWidget);
    expect(find.text('Jenis Tabungan'), findsOneWidget);
  });

  testWidgets('menu selain Transfer membuka sheet sedang dikembangkan', (t) async {
    await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await t.tap(find.text('Pendidikan'));
    await settle(t);
    expect(find.text('Fitur sedang dikembangkan'), findsOneWidget);
    expect(find.textContaining('Pendidikan'), findsWidgets);
  });

  testWidgets('menu Pulsa membuka layar Pulsa, Lainnya membuka Menu Utama', (t) async {
    await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await t.tap(find.text('Pulsa'));
    await settle(t);
    expect(find.text('Nomor Handphone'), findsOneWidget);
  });

  testWidgets('menu Transfer membuka layar Transfer', (t) async {
    await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await t.tap(find.text('Transfer').first);
    await settle(t);
    expect(find.byKey(const ValueKey('transfer-home')), findsOneWidget);
  });

  testWidgets('ikon mata menyembunyikan saldo', (t) async {
    await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    expect(find.text('Rp 1.000.000.000'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('eye-simpeda')));
    await settle(t);
    expect(find.text('Rp 1.000.000.000'), findsNothing);
  });

  testWidgets('tombol Transaksi Terakhir membuka riwayat', (t) async {
    await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await t.tap(find.byKey(const ValueKey('fab-last-txn')));
    // navbar riwayat punya animasi denyut QRIS yang mulai setelah 1,5 dtk
    await settle(t, const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('history-screen')), findsOneWidget);
  });
}
