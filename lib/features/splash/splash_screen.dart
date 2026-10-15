import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/brand_background.dart';

const ojkText =
    'PT. Bank Pembangunan Daerah Jawa Timur Tbk.\nberizin dan diawasi oleh Otoritas Jasa Keuangan\n'
    '(OJK) serta merupakan peserta penjamin Lembaga\nPenjamin Simpanan (LPS)';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) context.go('/login');
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return PopScope(
      // halaman akar: back sistem tidak boleh menutup aplikasi demo
      canPop: false,
      child: Scaffold(
        key: const ValueKey('splash-screen'),
        body: BrandBackground(
          asset: 'assets/images/splash_bg.png',
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 5),
                Hero(
                  tag: 'jc-logo',
                  child: const AppImage('assets/images/logo_jconnect_color.png', width: 190)
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .scaleXY(begin: .72, end: 1, duration: 900.ms, curve: Curves.easeOutBack)
                      .rotate(begin: -.03, end: 0, duration: 900.ms, curve: Curves.easeOutCubic)
                      .then(delay: 150.ms)
                      .shimmer(duration: 1000.ms, angle: .9, color: p.surface.withValues(alpha: .85)),
                ),
                const Spacer(flex: 6),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                  child: Text(
                    ojkText,
                    textAlign: TextAlign.center,
                    style: AppText.label.copyWith(color: p.text, fontWeight: FontWeight.w600),
                  ).animate(delay: 700.ms).fadeIn(duration: 600.ms).slideY(begin: .4, end: 0, curve: Curves.easeOutCubic),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
