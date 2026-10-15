import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import 'app_image.dart';

/// Latar lanskap hijau lembut (Splash/Login). Gradien dasar tetap tampil
/// bila gambar latar belum ada.
class BrandBackground extends StatelessWidget {
  const BrandBackground({super.key, this.asset = 'assets/images/login_bg.png', required this.child});
  final String asset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [p.surface, p.primarySoft, p.primary.withValues(alpha: .55)],
              stops: const [0, .55, 1],
            ),
          ),
        ),
        AppImage(asset, fit: BoxFit.cover),
        child,
      ],
    );
  }
}
