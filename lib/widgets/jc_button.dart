import 'package:flutter/material.dart';

import '../motion/pressable.dart';
import '../theme/app_palette.dart';
import '../theme/text.dart';

enum JcButtonStyle { filled, outline }

/// Tombol gaya JConnect: filled hijau (mis. "Transfer ke Tujuan Baru", "Konfirmasi")
/// atau outline pil (mis. "Lanjut"). Nonaktif = abu-abu.
class JcButton extends StatelessWidget {
  const JcButton({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.style = JcButtonStyle.filled,
    this.width,
    this.height = 46,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool enabled;
  final JcButtonStyle style;
  final double? width;
  final double height;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final on = enabled && onTap != null && !loading;
    final filled = style == JcButtonStyle.filled;
    final bg = filled ? (on || loading ? p.primary : p.border) : p.surface;
    final fg = filled ? p.onPrimary : (on ? p.primary : p.textMuted.withValues(alpha: .6));
    final border = filled ? null : Border.all(color: on ? p.primary : p.border, width: 1.4);
    return Pressable(
      onTap: on ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: bg,
          border: border,
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: filled && on ? [BoxShadow(color: p.primary.withValues(alpha: .28), blurRadius: 12, offset: const Offset(0, 4))] : null,
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: loading
            ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 8)],
                  Flexible(
                    child: Text(
                      label,
                      style: AppText.bodyBold.copyWith(color: fg),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
