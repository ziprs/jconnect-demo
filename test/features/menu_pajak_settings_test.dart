import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/domain/menu_ids.dart';
import 'package:jconnect_demo/domain/tax.dart';
import 'package:jconnect_demo/state/demo_store.dart';
import 'package:jconnect_demo/widgets/jc_button.dart';

import '../helpers.dart';

Future<void> _tap(WidgetTester t, Finder f, [Duration d = const Duration(milliseconds: 1200)]) async {
  if (f.evaluate().isEmpty) {
    // ListView malas: gulir sampai widget dibangun
    final sc = find.byType(Scrollable).first;
    try {
      await t.scrollUntilVisible(f, 250, scrollable: sc, maxScrolls: 20);
    } on StateError {
      await t.scrollUntilVisible(f, -250, scrollable: sc, maxScrolls: 40);
    }
  }
  await t.ensureVisible(f);
  await t.pump(const Duration(milliseconds: 200));
  await t.tap(f);
  await settle(t, d);
}

Future<void> _type(WidgetTester t, String key, String text) async {
  await t.enterText(find.byKey(ValueKey(key)), text);
  await settle(t, const Duration(milliseconds: 400));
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
  testWidgets('Ubah menu Beranda: lepas Gaya Hidup, tambah BPJS, simpan → Beranda ikut berubah', (t) async {
    final s = await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await _tap(t, find.text('Lainnya').first);
    await _tap(t, find.byKey(const ValueKey('menu-ubah')), const Duration(milliseconds: 600));
    expect(find.text('Simpan'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('home-pick-gaya_hidup')), const Duration(milliseconds: 500));
    await _tap(t, find.byKey(const ValueKey('menu-BPJS')), const Duration(milliseconds: 500));
    await _tap(t, find.byKey(const ValueKey('menu-ubah')), const Duration(milliseconds: 800));
    expect(s.homeMenuIds, [...defaultHomeMenuIds.where((i) => i != 'gaya_hidup'), 'bpjs']);
    await _tap(t, find.byIcon(Icons.arrow_back_rounded).last, const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('home-bpjs')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-gaya_hidup')), findsNothing);
  });

  testWidgets('Ubah menu: maksimal 8', (t) async {
    final s = DemoStore();
    await pumpApp(t, initial: '/menu', store: s);
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('menu-ubah')), const Duration(milliseconds: 600));
    await _tap(t, find.byKey(const ValueKey('menu-BPJS')), const Duration(milliseconds: 400));
    await _tap(t, find.byKey(const ValueKey('menu-PDAM')), const Duration(milliseconds: 400)); // ke-9 ditolak
    expect(find.text('Maksimal 8 menu di Beranda'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('menu-ubah')), const Duration(milliseconds: 600));
    expect(s.homeMenuIds.length, 8);
    expect(s.homeMenuIds.contains('pdam'), isFalse);
  });

  testWidgets('navbar Lainnya → popup → Pengaturan; sakelar; Keluar → Login', (t) async {
    final s = await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await t.tap(find.text('Lainnya').last); // navbar kanan bawah
    await settle(t, const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('lainnya-popup')), findsOneWidget);
    expect(find.text('Hubungi Prita'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('lainnya-Pengaturan')));
    expect(find.byKey(const ValueKey('settings-screen')), findsOneWidget);
    expect(find.text('Prita Maharani'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('switch-notif')), const Duration(milliseconds: 400));
    expect(s.notifOn, isFalse);
    await _tap(t, find.byKey(const ValueKey('switch-bahasa')), const Duration(milliseconds: 400));
    expect(s.languageEn, isTrue);
    await _tap(t, find.byKey(const ValueKey('set-Profil')));
    expect(find.text('Nama Lengkap'), findsOneWidget);
    await _tap(t, find.byIcon(Icons.arrow_back_rounded).last);
    await _tap(t, find.byKey(const ValueKey('settings-logout')), const Duration(milliseconds: 600));
    await _tap(t, find.widgetWithText(JcButton, 'Keluar').last, const Duration(seconds: 4));
    expect(find.text('Login'), findsWidgets);
    expect(s.notifOn, isTrue, reason: 'reset demo');
    expect(s.languageEn, isFalse);
  });

  testWidgets('PBB: Pajak → PBB → Kota Batu → NOP → periode → konfirmasi → resi, saldo terpotong', (t) async {
    final s = await pumpApp(t, initial: '/pajak');
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('pajak-PBB')));
    await _tap(t, find.byKey(const ValueKey('pbb-region-Kota Batu')));
    const nop = '357901000200200021';
    await _type(t, 'field-nop', nop);
    await _tap(t, find.widgetWithText(JcButton, 'Lanjut'), const Duration(seconds: 2));
    expect(find.text('Silahkan pilih periode pajak yang akan anda bayar'), findsOneWidget);
    final bill = pbbBill('Kota Batu', nop, now: DateTime.now());
    for (final p in bill.periods) {
      await _tap(t, find.byKey(ValueKey('pbb-cek-${p.year}')), const Duration(milliseconds: 300));
    }
    final total = bill.periods.fold<int>(0, (a, p) => a + p.total);
    await _tap(t, find.widgetWithText(JcButton, 'Lanjut'), const Duration(seconds: 2));
    expect(find.text('No Objek Pajak'), findsOneWidget);
    expect(find.text('Rincian Tagihan'), findsOneWidget);
    await _confirmAndPay(t);
    expect(find.text('Pembayaran PBB'), findsOneWidget);
    expect(find.text('Kode Pengesahan'), findsOneWidget);
    expect(s.accountById('simpeda').balance, 1000000000 - total - pbbAdmin);
  });

  testWidgets('PKB e-Samsat: data contoh → konfirmasi (Identitas Kendaraan) → resi, saldo terpotong', (t) async {
    final s = await pumpApp(t, initial: '/pajak/pkb');
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('list-e-Samsat Jatim')));
    await _tap(t, find.byKey(const ValueKey('list-Input Nomor Polisi')));
    await _tap(t, find.byKey(const ValueKey('esamsat-contoh')), const Duration(milliseconds: 500));
    await _tap(t, find.byKey(const ValueKey('esamsat-lanjut')), const Duration(seconds: 2));
    expect(find.text('Identitas Kendaraan'), findsOneWidget);
    expect(find.text('L 381 H'), findsOneWidget);
    final bill = pkbBill('L', '381', 'H', now: DateTime.now());
    await _confirmAndPay(t);
    expect(find.text('Pembayaran PKB'), findsOneWidget);
    expect(s.accountById('simpeda').balance, 1000000000 - bill.nominal - pkbAdmin);
  });

  testWidgets('demo: nopol bebas (luar Jatim) diterima → nama pemilik muncul', (t) async {
    await pumpApp(t, initial: '/pajak/pkb/esamsat/form');
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('esamsat-contoh')), const Duration(milliseconds: 500));
    await _type(t, 'field-nopol-a', 'B');
    await _tap(t, find.byKey(const ValueKey('esamsat-lanjut')), const Duration(seconds: 2));
    expect(find.text('Identitas Kendaraan'), findsOneWidget);
    expect(find.text('B 381 H'), findsOneWidget);
    expect(find.text(pkbBill('B', '381', 'H', now: DateTime.now()).owner), findsOneWidget);
  });

  testWidgets('menu Pajak hanya PBB & PKB', (t) async {
    await pumpApp(t, initial: '/pajak');
    await settle(t);
    expect(find.byKey(const ValueKey('pajak-PBB')), findsOneWidget);
    expect(find.byKey(const ValueKey('pajak-PKB')), findsOneWidget);
    for (final l in ['PDL', 'Uji Kir', 'Retribusi Parkir', 'MPN']) {
      expect(find.byKey(ValueKey('pajak-$l')), findsNothing, reason: l);
    }
  });

  testWidgets('PBB: pilih sebagian periode → hanya periode terpilih ditagih; resi pakai judul bagian, tanpa §', (t) async {
    final now = DateTime.now();
    // cari NOP yang punya ≥ 3 periode
    var nop = '';
    for (var i = 0; nop.isEmpty; i++) {
      final c = (357301000000000000 + i * 7919).toString();
      if (pbbBill('Kota Malang', c, now: now).periods.length >= 3) nop = c;
    }
    final bill = pbbBill('Kota Malang', nop, now: now);
    final s = await pumpApp(t, initial: '/pajak/pbb');
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('pbb-region-Kota Malang')));
    await _type(t, 'field-nop', nop);
    await _tap(t, find.widgetWithText(JcButton, 'Lanjut'), const Duration(seconds: 2));
    final first = bill.periods.first;
    await _tap(t, find.byKey(ValueKey('pbb-cek-${first.year}')), const Duration(milliseconds: 300));
    await _tap(t, find.widgetWithText(JcButton, 'Lanjut'), const Duration(seconds: 2));
    expect(find.text('1 Tahun'), findsOneWidget);
    expect(find.text('${first.year}'), findsWidgets);
    await _confirmAndPay(t);
    expect(find.text('Pembayaran PBB'), findsOneWidget);
    expect(find.text(pbbKodePengesahan(nop, first.year)), findsOneWidget);
    expect(find.text('Detail Objek Pajak'), findsOneWidget);
    expect(find.text('§'), findsNothing);
    expect(s.accountById('simpeda').balance, 1000000000 - first.total - pbbAdmin);
  });

  testWidgets('PKB: resi menyamarkan NIK & HP; Pembayaran Terakhir tanpa judul ganda & mengisi form', (t) async {
    final s = await pumpApp(t, initial: '/pajak/pkb/esamsat/form');
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('esamsat-contoh')), const Duration(milliseconds: 500));
    await _tap(t, find.byKey(const ValueKey('esamsat-lanjut')), const Duration(seconds: 2));
    expect(find.text('3578019999990001'), findsOneWidget, reason: 'konfirmasi menampilkan NIK yang diketik');
    await _confirmAndPay(t);
    expect(find.text('Pembayaran PKB'), findsOneWidget);
    expect(find.text('3578********0001'), findsOneWidget);
    expect(find.text('3578019999990001'), findsNothing);
    expect(find.text('§'), findsNothing);
    expect(s.txns.first.historyLine, 'PKB L 381 H');
  });

  testWidgets('Pajak: Pembayaran Terakhir PKB tampil "L 381 H" sekali dan mengisi nopol', (t) async {
    final s = DemoStore();
    await pumpApp(t, initial: '/pajak/pkb/esamsat/form', store: s);
    await settle(t);
    await _tap(t, find.byKey(const ValueKey('esamsat-contoh')), const Duration(milliseconds: 500));
    await _tap(t, find.byKey(const ValueKey('esamsat-lanjut')), const Duration(seconds: 2));
    await _confirmAndPay(t);
    await _tap(t, find.byKey(const ValueKey('receipt-close')), const Duration(seconds: 3));
    await _tap(t, find.byKey(const ValueKey('home-pajak')), const Duration(seconds: 2));
    expect(find.text('PKB L 381 H'), findsNothing);
    expect(find.text('L 381 H'), findsNWidgets(2), reason: 'judul + nomor');
    await _tap(t, find.byKey(const ValueKey('pajak-recent-L 381 H')));
    final a = t.widget<TextField>(find.byKey(const ValueKey('field-nopol-a')));
    final b = t.widget<TextField>(find.byKey(const ValueKey('field-nopol-b')));
    expect(a.controller!.text, 'L');
    expect(b.controller!.text, '381');
  });

  testWidgets('rute PBB tanpa argumen kembali ke Daftar Wilayah', (t) async {
    await pumpApp(t, initial: '/pajak/pbb/periode');
    await settle(t);
    expect(find.text('Daftar Wilayah PBB'), findsOneWidget);
  });
}
