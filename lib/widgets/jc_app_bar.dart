import 'package:flutter/material.dart';

import '../motion/pressable.dart';
import '../theme/app_palette.dart';
import '../theme/text.dart';

/// App bar putih dengan panah kembali & judul di tengah (gaya Figma).
class JcAppBar extends StatelessWidget implements PreferredSizeWidget {
  const JcAppBar({super.key, required this.title, this.onBack, this.trailing, this.closeIcon = false, this.sideWidth = 56});
  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool closeIcon;

  /// Lebar sisi kiri & kanan (sama, agar judul tetap di tengah) — perbesar bila [trailing] lebar.
  final double sideWidth;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Material(
      color: p.surface,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              SizedBox(
                width: sideWidth,
                child: Pressable(
                  onTap: onBack ?? () => Navigator.of(context).maybePop(),
                  child: SizedBox(
                    height: 56,
                    child: Icon(closeIcon ? Icons.close_rounded : Icons.arrow_back_rounded, color: p.text, size: 24),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppText.title.copyWith(color: p.text),
                ),
              ),
              SizedBox(width: sideWidth, child: trailing),
            ],
          ),
        ),
      ),
    );
  }
}
