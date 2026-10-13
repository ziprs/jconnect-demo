import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../data/demo_seed.dart';
import '../../domain/greeting.dart';
import '../../motion/pressable.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';

/// Header hijau: logo, ikon laporan & notifikasi, avatar, sapaan.
/// [onLogoLongPress] = pintu panel petugas (tekan lama logo).
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, this.logoKey, this.onLogoLongPressStart, this.onLogoLongPressEnd});
  final Key? logoKey;
  final VoidCallback? onLogoLongPressStart;
  final VoidCallback? onLogoLongPressEnd;

  static const height = 189.0;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: height + top - 20,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: p.primary),
                  const AppImage(
                    'assets/images/header_bg.png',
                    fit: BoxFit.cover,
                  ).animate().fadeIn(duration: 700.ms).slideX(begin: .08, end: 0, duration: 1200.ms, curve: Curves.easeOutCubic),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 12,
            top: top + 14,
            child: Row(
              children: [
                GestureDetector(
                  key: logoKey,
                  onLongPressStart: (_) => onLogoLongPressStart?.call(),
                  onLongPressEnd: (_) => onLogoLongPressEnd?.call(),
                  onLongPressCancel: () => onLogoLongPressEnd?.call(),
                  child: const AppImage('assets/images/logo_jconnect_white.png', width: 140, height: 32),
                ),
                const Spacer(),
                _HeaderIcon(asset: 'assets/images/ic_laporan.png', onTap: () => showComingSoon(context, 'Laporan Keuangan')),
                const SizedBox(width: 6),
                _HeaderIcon(asset: 'assets/images/ic_notif.png', onTap: () => showComingSoon(context, 'Notifikasi')),
              ],
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -.4, end: 0, curve: Curves.easeOutCubic),
          ),
          Positioned(
            left: 16,
            top: top + 62,
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: p.onPrimary, width: 2),
                  ),
                  child: const ClipOval(child: AppImage('assets/images/avatar_nasabah.png', fit: BoxFit.cover)),
                ).animate().scaleXY(begin: .4, end: 1, duration: 600.ms, curve: Curves.easeOutBack),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${greetingFor(DateTime.now())},',
                      style: AppText.body.copyWith(color: p.onPrimary, fontSize: 15, letterSpacing: .3),
                    ),
                    const SizedBox(height: 2),
                    Text(DemoSeed.customerName, style: AppText.title.copyWith(color: p.onPrimary, fontSize: 16, letterSpacing: .3)),
                  ],
                ).animate(delay: 150.ms).fadeIn(duration: 450.ms).slideX(begin: -.15, end: 0, curve: Curves.easeOutCubic),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({required this.asset, required this.onTap});
  final String asset;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Padding(padding: const EdgeInsets.all(6), child: AppImage(asset, width: 25, height: 25)),
  );
}
