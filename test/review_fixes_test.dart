import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/data/demo_seed.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/motion/pressable.dart';
import 'package:jconnect_demo/state/demo_store.dart';
import 'package:jconnect_demo/state/transfer_flow.dart';
import 'package:jconnect_demo/widgets/error_fallback.dart';

import 'helpers.dart';

void main() {
  // Review #1: tombol back sistem di Beranda tidak boleh keluar dari aplikasi.
  testWidgets('back sistem di Beranda tidak menutup aplikasi', (t) async {
    final calls = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      calls.add(c.method);
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await pumpApp(t, initial: '/home');
    await settle(t, const Duration(seconds: 2));
    await t.binding.handlePopRoute();
    await settle(t);
    expect(calls, isNot(contains('SystemNavigator.pop')));
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
  });

  // Review #2: ketukan ganda cepat hanya dihitung sekali.
  testWidgets('Pressable mengabaikan ketukan ganda cepat', (t) async {
    var n = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Center(
          child: Pressable(onTap: () => n++, child: const Text('X')),
        ),
      ),
    );
    await t.tap(find.text('X'));
    await t.pump(const Duration(milliseconds: 80));
    await t.tap(find.text('X'));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('X'));
    await t.pumpAndSettle();
    expect(n, 2);
  });

  testWidgets('Pressable(debounce: false) menerima ketukan cepat (keypad MPIN)', (t) async {
    var n = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Center(
          child: Pressable(debounce: false, onTap: () => n++, child: const Text('X')),
        ),
      ),
    );
    for (var i = 0; i < 3; i++) {
      await t.tap(find.text('X'));
      await t.pump(const Duration(milliseconds: 60));
    }
    await t.pumpAndSettle();
    expect(n, 3);
  });

  // Review #3: chip nominal cepat tidak boleh memicu assert ticker ganda.
  testWidgets('chip nominal cepat mengisi nominal tanpa error', (t) async {
    final s = DemoStore();
    final f = TransferFlow()..start(s);
    f.setKind(TransferKind.onUs);
    f.toNumber = '1234567888';
    f.toName = 'Muhammad Nukman';
    await pumpApp(t, initial: '/transfer/amount', store: s, flow: f);
    await settle(t);
    await t.tap(find.text('Rp 50rb'));
    await settle(t);
    expect(t.takeException(), isNull);
    expect(f.amount, 50000);
    expect(find.text('50.000'), findsOneWidget);
  });

  // Review #4: error tak terduga menampilkan fallback dengan tombol kembali.
  testWidgets('ErrorFallback menampilkan tombol Kembali ke Beranda', (t) async {
    var home = 0;
    await t.pumpWidget(MaterialApp(home: ErrorFallback(onHome: () => home++)));
    expect(find.text('Kembali ke Beranda'), findsOneWidget);
    await t.tap(find.text('Kembali ke Beranda'));
    await t.pumpAndSettle();
    expect(home, 1);
  });

  // Review #5: mengganti jenis transfer saat "memeriksa" tidak boleh membuat alur macet.
  testWidgets('ganti ke Antar Bank Lain saat memeriksa tidak melempar error', (t) async {
    await pumpApp(t, initial: '/transfer');
    await settle(t);
    await t.tap(find.text('Transfer ke Tujuan Baru'));
    await settle(t);
    await t.tap(find.text('Antar Bank Jatim'));
    await settle(t, const Duration(milliseconds: 500));
    await t.enterText(find.byKey(const ValueKey('field-norek')), '5566778899');
    await settle(t, const Duration(milliseconds: 400));
    await t.tap(find.text('Lanjut'));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.text('Antar Bank Lain'), warnIfMissed: false);
    await settle(t);
    expect(t.takeException(), isNull);
    expect(find.text('Rekening Tujuan'), findsOneWidget);
    expect(find.text('${DemoSeed.bankJatim.name} 5566778899'), findsOneWidget);
  });
}
