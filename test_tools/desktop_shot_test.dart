// Alat bantu (bukan bagian suite): render mode desktop (Windows) 1920×1080 ke PNG.
// Jalankan: flutter test test_tools/desktop_shot_test.dart --update-goldens
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/app.dart';
import 'package:jconnect_demo/desktop/desktop_mode.dart';
import 'package:jconnect_demo/desktop/onscreen_keyboard.dart';
import 'package:jconnect_demo/motion/sfx.dart';
import 'package:jconnect_demo/motion/tilt_card.dart';
import 'package:jconnect_demo/state/demo_store.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('PlusJakartaSans');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$w.ttf'));
  }
  await loader.load();
  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  final f = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  final mi = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(await f.readAsBytes())));
  await mi.load();
}

Future<void> _wait(WidgetTester t, int ms) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
    if (i % 5 == 0) {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
    }
  }
}

void main() {
  final full = Platform.environment['FULL'] == '1';
  final pre = full ? 'full' : 'desktop';
  for (final (name, route, tapKey) in [
    ('${pre}_home', '/home', null),
    ('${pre}_pulsa_kb', '/bill/pulsa', 'num'),
    ('${pre}_menu_kb', '/menu', 'menu-search'),
    if (full) ...[
      ('${pre}_login', '/login', null),
      ('${pre}_transfer', '/transfer', null),
      ('${pre}_qris', '/qris', null),
      ('${pre}_pajak', '/pajak', null),
    ],
  ]) {
    testWidgets(name, (t) async {
      Sfx.forceMute = true;
      TiltCard.sensorsEnabled = false;
      DesktopMode.debugOverride = true;
      DesktopMode.fullscreen = full;
      await t.runAsync(_loadFonts);
      t.view.physicalSize = const Size(1920, 1080);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        JConnectDemoApp(store: DemoStore(), initialLocation: route),
      );
      await _wait(t, 2500);
      if (tapKey == 'num') {
        await t.tap(find.byType(EditableText).first);
        await _wait(t, 400);
        for (final d in ['0', '8', '1', '2']) {
          await t.tap(
            find
                .descendant(
                  of: find.byType(KeyboardHost),
                  matching: find.text(d),
                )
                .last,
          );
          await t.pump();
        }
      } else if (tapKey != null) {
        await t.tap(find.byKey(ValueKey(tapKey)));
        await _wait(t, 400);
      }
      await _wait(t, 600);
      for (var i = 0; i < 4; i++) {
        await t.runAsync(
          () => Future.delayed(const Duration(milliseconds: 150)),
        );
        await t.pump(const Duration(milliseconds: 50));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('shots/$name.png'),
      );
      DesktopMode.debugOverride = null;
    });
  }
}
