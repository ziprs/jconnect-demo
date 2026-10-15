import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../motion/pressable.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/coming_soon_sheet.dart';
import 'jc_navbar.dart';

/// Popup "Lainnya" (navbar kanan bawah): e-Statement, Info Kurs & Suku Bunga, Lokasi, Hubungi Prita, Pengaturan.
/// Hanya Pengaturan yang berfungsi di demo; lainnya "segera hadir" (butuh data resmi).
Future<void> showLainnyaPopup(BuildContext context) {
  const items = <(String, IconData, String?)>[
    ('e-Statement', Icons.description_outlined, null),
    ('Info Kurs &\nSuku Bunga', Icons.currency_exchange_rounded, null),
    ('Lokasi', Icons.location_on_outlined, null),
    ('Hubungi Prita', Icons.chat_outlined, null),
    ('Pengaturan', Icons.settings_outlined, '/settings'),
  ];
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: Colors.black.withValues(alpha: .12),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (ctx, _, _) {
      final p = ctx.pal;
      final bottom = MediaQuery.paddingOf(ctx).bottom + JcNavbar.barH + 14;
      return Stack(
        children: [
          Positioned(
            right: 10,
            bottom: bottom,
            child: Material(
              color: Colors.transparent,
              child: Container(
                key: const ValueKey('lainnya-popup'),
                width: 214,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .18), blurRadius: 24, offset: const Offset(0, 8))],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, (label, icon, route)) in items.indexed)
                      Pressable(
                        key: ValueKey('lainnya-${label.split('\n').first}'),
                        scale: .97,
                        onTap: () {
                          Navigator.of(ctx).pop();
                          final name = label.replaceAll('\n', ' ');
                          if (route != null) {
                            context.push(route);
                          } else {
                            showComingSoon(context, name);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: i == items.length - 1 ? null : Border(bottom: BorderSide(color: p.divider)),
                          ),
                          child: Row(
                            children: [
                              Icon(icon, color: p.primaryDark, size: 24),
                              const SizedBox(width: 18),
                              Expanded(
                                child: Text(
                                  label,
                                  style: AppText.label.copyWith(color: p.primaryDark, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: (30 * i).ms, duration: 180.ms).slideX(begin: .08, end: 0),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (ctx, a, _, child) => FadeTransition(
      opacity: a,
      child: ScaleTransition(
        alignment: Alignment.bottomRight,
        scale: Tween(begin: .9, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  );
}
