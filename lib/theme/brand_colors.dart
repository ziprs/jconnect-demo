import 'package:flutter/material.dart';

import '../domain/billing.dart';

/// Warna merek pihak ketiga (operator & e-wallet) — bukan bagian tema JConnect,
/// jadi sengaja dipisah dari AppPalette dan tidak ikut berganti tema.
class BrandColors {
  static Color operator(Operator o) => switch (o) {
    Operator.telkomsel => const Color(0xFFE4002B),
    Operator.indosat => const Color(0xFFFFC20E),
    Operator.xl => const Color(0xFF0D47A1),
    Operator.axis => const Color(0xFF6A1B9A),
    Operator.tri => const Color(0xFF1A1A1A),
    Operator.smartfren => const Color(0xFFE91E63),
  };

  /// Latar "kamera" simulasi di layar Pindai QR.
  static const cameraBg = Color(0xFF111418);
  static const cameraGlow = [Color(0x2238A3A5), Color(0x1F8E7DBE), Color(0x18D3AD25)];

  static Color ewallet(EWallet w) => switch (w) {
    EWallet.ovo => const Color(0xFF4C2A86),
    EWallet.gopay => const Color(0xFF00AED6),
    EWallet.dana => const Color(0xFF118EEA),
    EWallet.shopeepay => const Color(0xFFEE4D2D),
    EWallet.linkaja => const Color(0xFFE82127),
  };
}
