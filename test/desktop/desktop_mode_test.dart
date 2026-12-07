import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/app.dart';
import 'package:jconnect_demo/desktop/desktop_mode.dart';
import 'package:jconnect_demo/desktop/fullscreen_canvas.dart';
import 'package:jconnect_demo/desktop/onscreen_keyboard.dart';
import 'package:jconnect_demo/desktop/phone_frame.dart';
import 'package:jconnect_demo/motion/sfx.dart';
import 'package:jconnect_demo/motion/tilt_card.dart';
import 'package:jconnect_demo/state/demo_store.dart';

import '../helpers.dart';

/// Layar Windows 1920×1080 dengan mode desktop dipaksa nyala.
Future<void> pumpDesktop(
  WidgetTester t,
  String initial, {
  bool fullscreen = false,
}) async {
  Sfx.forceMute = true;
  TiltCard.sensorsEnabled = false;
  DesktopMode.debugOverride = true;
  DesktopMode.fullscreen = fullscreen;
  addTearDown(() {
    DesktopMode.debugOverride = null;
    DesktopMode.fullscreen = true;
  });
  t.view.physicalSize = const Size(1920, 1080);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    JConnectDemoApp(store: DemoStore(), initialLocation: initial),
  );
  await settle(t);
}

EditableText _field(WidgetTester t) =>
    t.widget<EditableText>(find.byType(EditableText).first);

void main() {
  testWidgets(
    'desktop layar penuh (bawaan): tanpa bingkai HP, mengisi seluruh layar',
    (t) async {
      await pumpDesktop(t, '/home', fullscreen: true);
      expect(find.byType(PhoneFrame), findsNothing);
      expect(find.byType(FullscreenCanvas), findsOneWidget);
      expect(find.text('MODE DEMO'), findsOneWidget);
      // Tinggi logis sama dengan HP (915) supaya ukuran huruf sama; lebar ikut rasio 16:9.
      final ctx = t.element(find.byType(Scaffold).first);
      final size = MediaQuery.sizeOf(ctx);
      expect(size.height, FullscreenCanvas.logicalHeight);
      expect(size.width, closeTo(915 * 16 / 9, 1));
      expect(MediaQuery.paddingOf(ctx).top, 0);
      // Scaffold menutup seluruh layar fisik 1920×1080.
      final r = t.getRect(find.byType(Scaffold).first);
      expect(r.width, closeTo(1920, 1));
      expect(r.height, closeTo(1080, 1));
    },
  );

  testWidgets('desktop layar penuh: keyboard di layar tetap muncul', (t) async {
    await pumpDesktop(t, '/bill/pulsa', fullscreen: true);
    await t.tap(find.byType(EditableText).first);
    await settle(t);
    expect(
      find.descendant(
        of: find.byType(KeyboardHost),
        matching: find.text('Selesai'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'desktop: aplikasi tampil di bingkai HP 412×915 di tengah layar',
    (t) async {
      await pumpDesktop(t, '/home');
      expect(find.byType(PhoneFrame), findsOneWidget);
      expect(find.text('MODE DEMO'), findsOneWidget);
      // Layar aplikasi melihat ukuran HP, bukan ukuran monitor.
      final ctx = t.element(find.byType(Scaffold).first);
      expect(MediaQuery.sizeOf(ctx), PhoneFrame.screen);
      expect(MediaQuery.paddingOf(ctx).top, PhoneFrame.statusBarHeight);
      // HP di tengah dan setinggi hampir seluruh layar.
      final r = t.getRect(find.byType(ClipRRect).first);
      expect(r.center.dx, closeTo(960, 1));
      expect(r.height, greaterThan(950));
    },
  );

  testWidgets(
    'desktop: ikon status bar putih di Beranda, gelap di layar putih',
    (t) async {
      await pumpDesktop(t, '/home');
      await t.pump();
      final icon = find.byIcon(Icons.battery_full_rounded);
      final home = t.widget<Icon>(icon).color;
      await t.pumpWidget(const SizedBox());
      await pumpDesktop(t, '/menu');
      await t.pump();
      final menu = t.widget<Icon>(icon).color;
      expect(home, isNot(menu));
      expect(home!.computeLuminance(), greaterThan(.9));
      expect(menu!.computeLuminance(), lessThan(.1));
    },
  );

  testWidgets('desktop: kolom angka → keyboard angka, ketik/hapus/Selesai', (
    t,
  ) async {
    await pumpDesktop(t, '/bill/pulsa');
    expect(find.byType(EditableText), findsWidgets);
    await t.tap(find.byType(EditableText).first);
    await settle(t, const Duration(milliseconds: 400));
    expect(find.text('Selesai'), findsOneWidget);
    expect(find.text('spasi'), findsNothing);
    // Konten terdorong ke atas: Scaffold menerima viewInsets setinggi keyboard.
    final ctx = t.element(find.byType(Scaffold).first);
    expect(MediaQuery.viewInsetsOf(ctx).bottom, KeyboardHost.numericHeight);

    for (final d in ['0', '8', '1', '2']) {
      await t.tap(
        find
            .descendant(of: find.byType(KeyboardHost), matching: find.text(d))
            .last,
      );
      await t.pump();
    }
    expect(_field(t).controller.text.replaceAll(RegExp(r'\D'), ''), '0812');
    await t.tap(find.byIcon(Icons.backspace_outlined));
    await t.pump();
    expect(_field(t).controller.text.replaceAll(RegExp(r'\D'), ''), '081');
    // Fokus tetap di kolom setelah mengetik.
    expect(_field(t).focusNode.hasFocus, isTrue);

    await t.tap(find.text('Selesai'));
    await settle(t, const Duration(milliseconds: 400));
    expect(find.text('Selesai'), findsNothing);
    expect(
      MediaQuery.viewInsetsOf(t.element(find.byType(Scaffold).first)).bottom,
      0,
    );
  });

  testWidgets('desktop: kolom teks → keyboard huruf + shift', (t) async {
    await pumpDesktop(t, '/menu');
    await t.tap(find.byKey(const ValueKey('menu-search')));
    await settle(t, const Duration(milliseconds: 400));
    expect(find.text('spasi'), findsOneWidget);
    Future<void> key(String k) async {
      await t.tap(
        find
            .descendant(of: find.byType(KeyboardHost), matching: find.text(k))
            .last,
      );
      await t.pump();
    }

    await t.tap(find.byIcon(Icons.arrow_upward_outlined));
    await t.pump();
    await key('P');
    for (final c in 'ajak'.split('')) {
      await key(c);
    }
    expect(_field(t).controller.text, 'Pajak');
    await settle(t); // animasi hasil pencarian selesai
  });

  testWidgets(
    'desktop: kolom huruf kapital (Nomor Mesin) tetap kapital tiap huruf',
    (t) async {
      await pumpDesktop(t, '/pajak/pkb/esamsat/form');
      await t.tap(find.byKey(const ValueKey('field-mesin')));
      await settle(t, const Duration(milliseconds: 400));
      for (final c in ['M', 'H', '1']) {
        await t.tap(
          find
              .descendant(of: find.byType(KeyboardHost), matching: find.text(c))
              .last,
        );
        await t.pump();
      }
      final f = t.widget<EditableText>(
        find.descendant(
          of: find.byKey(const ValueKey('field-mesin')),
          matching: find.byType(EditableText),
        ),
      );
      expect(f.controller.text, 'MH1');
      await settle(t);
    },
  );

  testWidgets(
    'desktop Windows: sentuhan jari di luar kolom tidak menutup keyboard, klik mouse menutup',
    (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      await pumpDesktop(t, '/menu');
      await t.tap(find.byKey(const ValueKey('menu-search')));
      await settle(t, const Duration(milliseconds: 400));
      expect(find.text('spasi'), findsOneWidget);
      // Jari menyentuh judul layar → keyboard tetap.
      await t.tapAt(t.getCenter(find.text('Menu Utama')));
      await settle(t, const Duration(milliseconds: 400));
      expect(find.text('spasi'), findsOneWidget);
      // Klik mouse di tempat yang sama → keyboard tertutup (perilaku desktop).
      await t.tapAt(
        t.getCenter(find.text('Menu Utama')),
        kind: PointerDeviceKind.mouse,
      );
      await settle(t, const Duration(milliseconds: 400));
      expect(find.text('spasi'), findsNothing);
      await settle(t);
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets('HP (bukan desktop): tanpa bingkai & tanpa keyboard tiruan', (
    t,
  ) async {
    await pumpApp(t, initial: '/menu');
    await settle(t);
    expect(find.byType(PhoneFrame), findsNothing);
    expect(find.byType(KeyboardHost), findsNothing);
  });
}
