import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../data/demo_seed.dart';
import '../../motion/pressable.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';

/// Dua kartu poin (Undian merah, Hadiah hijau) yang menumpang di bawah header.
class PoinCards extends StatelessWidget {
  const PoinCards({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _PoinCard(
              index: 0,
              title: 'Poin Undian',
              value: DemoSeed.poinUndian,
              icon: 'assets/images/ic_poin_undian.png',
              color: p.danger,
              footer: const AppImage('assets/images/ic_chevron_double_down.png', width: 13, height: 19),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _PoinCard(
              index: 1,
              title: 'Poin Hadiah',
              value: DemoSeed.poinHadiah,
              icon: 'assets/images/ic_poin_hadiah.png',
              color: p.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PoinCard extends StatelessWidget {
  const _PoinCard({required this.index, required this.title, required this.value, required this.icon, required this.color, this.footer});
  final int index;
  final String title;
  final int value;
  final String icon;
  final Color color;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
          onTap: () => showComingSoon(context, title),
          child: Container(
            height: 95,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: p.shadow, blurRadius: 14, offset: const Offset(0, 6))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 65,
                  padding: const EdgeInsets.fromLTRB(14, 10, 12, 6),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Stack(
                    children: [
                      AppImage(icon, width: 28, height: 28),
                      Positioned(
                        right: 4,
                        top: 12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Poin', style: AppText.caption.copyWith(color: p.textBody)),
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: value.toDouble()),
                              duration: const Duration(milliseconds: 1200),
                              curve: Curves.easeOutCubic,
                              builder: (_, v, _) => Text('${v.round()}', style: AppText.bodyBold.copyWith(color: p.text)),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        bottom: 0,
                        child: Text(title, style: AppText.bodyBold.copyWith(color: color)),
                      ),
                    ],
                  ),
                ),
                Expanded(child: Center(child: footer ?? const SizedBox())),
              ],
            ),
          ),
        )
        .animate(delay: (200 + index * 90).ms)
        .fadeIn(duration: 350.ms)
        .slideY(begin: .35, end: 0, duration: 550.ms, curve: Curves.easeOutBack);
  }
}
