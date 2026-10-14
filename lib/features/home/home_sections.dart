import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../motion/pressable.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';

/// Kontainer putih per bagian beranda dengan bayangan tipis di bawah.
class HomeSection extends StatelessWidget {
  const HomeSection({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: p.surface,
            boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .06), blurRadius: 8, offset: const Offset(0, 4))],
          ),
          child: child,
        )
        .animate(delay: (450 + index * 110).ms)
        .fadeIn(duration: 450.ms)
        .slideY(begin: .08, end: 0, duration: 600.ms, curve: Curves.easeOutCubic);
  }
}

/// Judul bagian + tombol outline "+ Ajukan ..." di kanan (opsional).
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action});
  final String title;
  final String? action;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: AppText.title.copyWith(color: p.textBody, fontSize: 17)),
          ),
          if (action != null)
            Pressable(
              onTap: () => showComingSoon(context, action!.replaceFirst(RegExp(r'^(Ajukan|Buka) '), '')),
              child: Container(
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: p.primary),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(Icons.add_rounded, size: 18, color: p.primary),
                    const SizedBox(width: 4),
                    Text(action!, style: AppText.labelBold.copyWith(color: p.primary)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Baris gambar statis horizontal (pinjaman/deposito/promo) — tiap item membuka coming soon.
class AssetStrip extends StatelessWidget {
  const AssetStrip({super.key, required this.items, required this.height, this.featureName});
  final List<(String asset, double width, String name)> items;
  final double height;
  final String? featureName;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (ctx, i) => Pressable(
          onTap: () => showComingSoon(ctx, featureName ?? items[i].$3),
          child: AppImage(items[i].$1, width: items[i].$2, height: height, fit: BoxFit.contain, alignment: Alignment.topCenter),
        ),
      ),
    );
  }
}

class EwalletSection extends StatelessWidget {
  const EwalletSection({super.key});
  @override
  Widget build(BuildContext context) {
    const items = [
      ('assets/images/ewallet_ovo.png', 'ovo'),
      ('assets/images/ewallet_gopay.png', 'gopay'),
      ('assets/images/ewallet_dana.png', 'dana'),
      ('assets/images/ewallet_shopeepay.png', 'shopeepay'),
    ];
    return HomeSection(
      index: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Isi Ulang E-Wallet'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 22),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final (i, e) in items.indexed)
                  Pressable(
                    scale: .92,
                    onTap: () => context.push('/bill/ewallet/${e.$2}'),
                    child: AppImage(
                      e.$1,
                      width: 72,
                      height: 93,
                    ).animate(delay: (700 + i * 70).ms).fadeIn().scaleXY(begin: .7, end: 1, curve: Curves.easeOutBack, duration: 500.ms),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
