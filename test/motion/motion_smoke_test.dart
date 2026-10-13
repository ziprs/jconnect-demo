import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/motion/check_draw.dart';
import 'package:jconnect_demo/motion/confetti.dart';
import 'package:jconnect_demo/motion/lock_unlock.dart';
import 'package:jconnect_demo/motion/odometer.dart';
import 'package:jconnect_demo/motion/pressable.dart';
import 'package:jconnect_demo/motion/receipt_print.dart';
import 'package:jconnect_demo/motion/sfx.dart';
import 'package:jconnect_demo/motion/stagger_in.dart';
import 'package:jconnect_demo/motion/tilt_card.dart';
import 'package:jconnect_demo/theme/app_palette.dart';
import 'package:jconnect_demo/theme/app_theme.dart';
import 'package:jconnect_demo/widgets/coming_soon_sheet.dart';
import 'package:jconnect_demo/widgets/jc_button.dart';
import 'package:jconnect_demo/widgets/jc_popup.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: buildTheme(AppPalette.hijau),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  setUpAll(() {
    Sfx.forceMute = true;
    TiltCard.sensorsEnabled = false;
  });

  testWidgets('Pressable memanggil onTap', (t) async {
    var tapped = 0;
    await t.pumpWidget(_wrap(Pressable(onTap: () => tapped++, child: const Text('A'))));
    await t.tap(find.text('A'));
    await t.pumpAndSettle();
    expect(tapped, 1);
  });

  testWidgets('Odometer bergulir ke nilai baru', (t) async {
    final v = ValueNotifier(1000);
    await t.pumpWidget(
      _wrap(
        ValueListenableBuilder<int>(
          valueListenable: v,
          builder: (_, x, _) => Odometer(value: x),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Rp 1.000'), findsOneWidget);
    v.value = 2000;
    await t.pumpAndSettle();
    expect(find.text('Rp 2.000'), findsOneWidget);
  });

  testWidgets('Odometer bisa disembunyikan', (t) async {
    await t.pumpWidget(_wrap(const Odometer(value: 5000, hidden: true)));
    await t.pumpAndSettle();
    expect(find.text('Rp 5.000'), findsNothing);
  });

  testWidgets('widget motion lain dirender tanpa error', (t) async {
    final c = AnimationController(vsync: const TestVSync(), duration: const Duration(milliseconds: 500));
    await t.pumpWidget(
      _wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StaggerIn(index: 2, child: const Text('S')),
            const TiltCard(child: SizedBox(width: 50, height: 30)),
            SizedBox(width: 120, height: 120, child: ConfettiBurst(animation: c)),
            SizedBox(width: 80, height: 80, child: CheckDraw(animation: c)),
            SizedBox(width: 100, height: 100, child: LockUnlock(progress: c)),
            const ReceiptPrint(child: SizedBox(width: 100, height: 100)),
          ],
        ),
      ),
    );
    c.forward();
    await t.pumpAndSettle();
    expect(find.text('S'), findsOneWidget);
    c.dispose();
  });

  testWidgets('showComingSoon menampilkan sheet', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      _wrap(
        Builder(
          builder: (ctx) => TextButton(onPressed: () => showComingSoon(ctx, 'Pulsa'), child: const Text('go')),
        ),
      ),
    );
    await t.tap(find.text('go'));
    // ilustrasi berulang tanpa henti → pumpAndSettle tak pernah selesai
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Fitur sedang dikembangkan'), findsOneWidget);
    expect(find.textContaining('Pulsa'), findsWidgets);
    await t.tap(find.text('Mengerti'));
    await t.pumpAndSettle();
    expect(find.text('Fitur sedang dikembangkan'), findsNothing);
  });

  testWidgets('showJcPopup menampilkan pesan dan tombol OK menutup', (t) async {
    await t.pumpWidget(
      _wrap(
        Builder(
          builder: (ctx) => TextButton(
            onPressed: () => showJcPopup(ctx, message: 'Pesan uji'),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.text('Pesan uji'), findsOneWidget);
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(find.text('Pesan uji'), findsNothing);
  });

  testWidgets('JcButton nonaktif tidak bisa ditekan', (t) async {
    var n = 0;
    await t.pumpWidget(_wrap(JcButton(label: 'Lanjut', onTap: () => n++, enabled: false)));
    await t.tap(find.text('Lanjut'));
    await t.pumpAndSettle();
    expect(n, 0);
  });
}
