import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../motion/pressable.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';
import 'lainnya_popup.dart';

/// Navbar bawah hijau dengan tombol QRIS bulat menonjol di tengah.
class JcNavbar extends StatelessWidget {
  const JcNavbar({super.key, this.onTryTransfer, this.onHome});
  final VoidCallback? onTryTransfer;

  /// Bila diisi (mis. dari layar riwayat), "Beranda" kembali ke beranda.
  final VoidCallback? onHome;

  static const barH = 64.0;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final bottom = MediaQuery.paddingOf(context).bottom;
    void soon(String n) => showComingSoon(context, n, onTryTransfer: onTryTransfer);
    Widget item(String label, String asset, {bool active = false}) => Expanded(
      child: Pressable(
        onTap: active ? onHome : (label == 'Lainnya' ? () => showLainnyaPopup(context) : () => soon(label)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppImage(asset, width: 24, height: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppText.label.copyWith(color: p.onPrimary, fontWeight: active ? FontWeight.w800 : FontWeight.w500),
            ),
          ],
        ),
      ),
    );
    return SizedBox(
      height: barH + bottom + 30,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            height: barH + bottom,
            padding: EdgeInsets.only(bottom: bottom),
            decoration: BoxDecoration(
              color: p.primary,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              boxShadow: [BoxShadow(color: p.shadow, blurRadius: 16, offset: const Offset(0, -2))],
            ),
            child: Row(
              children: [
                item('Beranda', 'assets/images/nav_beranda.png', active: true),
                item('Soft Token', 'assets/images/nav_soft_token.png'),
                const SizedBox(width: 84),
                item('Favorit', 'assets/images/nav_favorit.png'),
                item('Lainnya', 'assets/images/nav_lainnya.png'),
              ],
            ),
          ),
          Positioned(
            bottom: barH + bottom - 50,
            child: Pressable(
              scale: .9,
              key: const ValueKey('nav-qris'),
              onTap: () => context.push('/qris'),
              child: Container(
                width: 81,
                height: 81,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.primary,
                  border: Border.all(color: p.surface, width: 7),
                  boxShadow: [BoxShadow(color: p.primary.withValues(alpha: .35), blurRadius: 14, offset: const Offset(0, 4))],
                ),
                alignment: Alignment.center,
                child: const AppImage('assets/images/nav_qris.png', width: 36, height: 36)
                    .animate(onPlay: (c) => c.repeat(reverse: true), delay: 1500.ms)
                    .scaleXY(begin: 1, end: 1.08, duration: 1200.ms, curve: Curves.easeInOut),
              ),
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: 1, end: 0, duration: 600.ms, curve: Curves.easeOutCubic);
  }
}
