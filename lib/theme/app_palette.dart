import 'package:flutter/material.dart';

const _accents = <Color>[
  Color(0xFF9B3FB5),
  Color(0xFFB23E6B),
  Color(0xFF3D8FE0),
  Color(0xFFD3AD25),
  Color(0xFF289672),
  Color(0xFFF2994A),
  Color(0xFF7A7A7A),
];

/// Varian tema. v1 hanya [hijau] yang aktif; [merah] & [emas] menyusul.
enum ThemeVariant { hijau, merah, emas }

/// Token warna. Layar TIDAK boleh memakai Color literal — selalu lewat token ini,
/// supaya tema bisa ditukar cukup dengan mengganti palette.
@immutable
class AppPalette {
  const AppPalette({
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
    required this.onPrimary,
    required this.bg,
    required this.surface,
    required this.text,
    required this.textBody,
    required this.textMuted,
    required this.border,
    required this.divider,
    required this.danger,
    required this.dangerSoft,
    required this.gold,
    required this.success,
    required this.warning,
    required this.shadow,
    required this.scrim,
    this.accents = _accents,
  });

  final Color primary;
  final Color primaryDark;
  final Color primarySoft;
  final Color onPrimary;
  final Color bg;
  final Color surface;
  final Color text;
  final Color textBody;
  final Color textMuted;
  final Color border;
  final Color divider;
  final Color danger;
  final Color dangerSoft;
  final Color gold;
  final Color success;
  final Color warning;
  final Color shadow;
  final Color scrim;

  /// Warna ikon menu (ungu, magenta, biru, emas, hijau, oranye, abu) — sama di semua tema.
  final List<Color> accents;

  static const hijau = AppPalette(
    primary: Color(0xFF289672),
    primaryDark: Color(0xFF1D7457),
    primarySoft: Color(0xFFE6F4EF),
    onPrimary: Color(0xFFFFFFFF),
    bg: Color(0xFFFAFCFF),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF2F2F32),
    textBody: Color(0xFF444444),
    textMuted: Color(0xFF828282),
    border: Color(0xFFE3E6EA),
    divider: Color(0xFFEDEFF2),
    danger: Color(0xFFB11016),
    dangerSoft: Color(0xFFEB5757),
    gold: Color(0xFFD3AD25),
    success: Color(0xFF289672),
    warning: Color(0xFFF2994A),
    shadow: Color(0x1A1B2B3A),
    scrim: Color(0x8A000000),
  );

  static const merah = AppPalette(
    primary: Color(0xFFB11016),
    primaryDark: Color(0xFF8A0C11),
    primarySoft: Color(0xFFFBE9EA),
    onPrimary: Color(0xFFFFFFFF),
    bg: Color(0xFFFAFCFF),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF2F2F32),
    textBody: Color(0xFF444444),
    textMuted: Color(0xFF828282),
    border: Color(0xFFE3E6EA),
    divider: Color(0xFFEDEFF2),
    danger: Color(0xFFB11016),
    dangerSoft: Color(0xFFEB5757),
    gold: Color(0xFFD3AD25),
    success: Color(0xFF289672),
    warning: Color(0xFFF2994A),
    shadow: Color(0x1A1B2B3A),
    scrim: Color(0x8A000000),
  );

  static const emas = AppPalette(
    primary: Color(0xFFC9A227),
    primaryDark: Color(0xFF9E7E17),
    primarySoft: Color(0xFFFBF5E1),
    onPrimary: Color(0xFFFFFFFF),
    bg: Color(0xFFFAFCFF),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF2F2F32),
    textBody: Color(0xFF444444),
    textMuted: Color(0xFF828282),
    border: Color(0xFFE3E6EA),
    divider: Color(0xFFEDEFF2),
    danger: Color(0xFFB11016),
    dangerSoft: Color(0xFFEB5757),
    gold: Color(0xFFD3AD25),
    success: Color(0xFF289672),
    warning: Color(0xFFF2994A),
    shadow: Color(0x1A1B2B3A),
    scrim: Color(0x8A000000),
  );

  static AppPalette of(ThemeVariant v) => switch (v) {
    ThemeVariant.hijau => hijau,
    ThemeVariant.merah => merah,
    ThemeVariant.emas => emas,
  };
}

/// Palette disimpan sebagai ThemeExtension agar bisa diakses `context.pal`.
class PaletteExt extends ThemeExtension<PaletteExt> {
  const PaletteExt(this.p);
  final AppPalette p;
  @override
  PaletteExt copyWith({AppPalette? p}) => PaletteExt(p ?? this.p);
  @override
  PaletteExt lerp(covariant PaletteExt? other, double t) => t < .5 ? this : (other ?? this);
}

extension PaletteContext on BuildContext {
  AppPalette get pal => Theme.of(this).extension<PaletteExt>()?.p ?? AppPalette.hijau;
}
