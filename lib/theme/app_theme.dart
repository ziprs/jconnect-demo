import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;

import 'app_palette.dart';
import 'text.dart';

ThemeData buildTheme(AppPalette p) {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: AppText.family,
    colorScheme: ColorScheme.fromSeed(seedColor: p.primary, primary: p.primary, surface: p.surface),
    scaffoldBackgroundColor: p.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
  return base.copyWith(
    extensions: [PaletteExt(p)],
    textTheme: base.textTheme.apply(bodyColor: p.text, displayColor: p.text),
    textSelectionTheme: TextSelectionThemeData(cursorColor: p.primary, selectionHandleColor: p.primary),
  );
}
