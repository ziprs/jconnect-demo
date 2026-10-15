import 'package:flutter/material.dart';

/// Skala tipografi dari Figma (Plus Jakarta Sans). Warna diisi oleh pemanggil
/// lewat `.copyWith(color: context.pal.x)` atau mewarisi DefaultTextStyle.
class AppText {
  static const family = 'PlusJakartaSans';
  static const h1 = TextStyle(fontFamily: family, fontSize: 24, fontWeight: FontWeight.w700, height: 1.25);
  static const h2 = TextStyle(fontFamily: family, fontSize: 20, fontWeight: FontWeight.w700, height: 1.3);
  static const title = TextStyle(fontFamily: family, fontSize: 16, fontWeight: FontWeight.w700, height: 1.35);
  static const body = TextStyle(fontFamily: family, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4);
  static const bodyBold = TextStyle(fontFamily: family, fontSize: 14, fontWeight: FontWeight.w700, height: 1.4);
  static const label = TextStyle(fontFamily: family, fontSize: 12, fontWeight: FontWeight.w500, height: 1.35);
  static const labelBold = TextStyle(fontFamily: family, fontSize: 12, fontWeight: FontWeight.w700, height: 1.35);
  static const caption = TextStyle(fontFamily: family, fontSize: 10, fontWeight: FontWeight.w500, height: 1.3);
  static const amount = TextStyle(fontFamily: family, fontSize: 22, fontWeight: FontWeight.w800, height: 1.2);
}
