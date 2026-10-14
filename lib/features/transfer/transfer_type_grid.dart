import 'package:flutter/material.dart';

import '../../domain/transfer_types.dart';
import '../../motion/pressable.dart';
import '../../motion/stagger_in.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';

/// Grid "Pilih Jenis Transfer" (4 × 2) dengan ikon berwarna gaya menu beranda.
class TransferTypeGrid extends StatelessWidget {
  const TransferTypeGrid({super.key, required this.onTap});
  final ValueChanged<TransferType> onTap;

  static IconData iconOf(TransferType t) => switch (t) {
    TransferType.onUs => Icons.account_balance_rounded,
    TransferType.biFast => Icons.bolt_rounded,
    TransferType.online => Icons.send_rounded,
    TransferType.skn => Icons.schedule_send_rounded,
    TransferType.rtgs => Icons.workspace_premium_rounded,
    TransferType.terjadwal => Icons.event_repeat_rounded,
    TransferType.proxy => Icons.alternate_email_rounded,
    TransferType.va => Icons.receipt_long_rounded,
  };

  static Color colorOf(AppPalette p, TransferType t) =>
      p.accents[switch (t) {
        TransferType.onUs => 4,
        TransferType.biFast => 0,
        TransferType.online => 2,
        TransferType.skn => 5,
        TransferType.rtgs => 3,
        TransferType.terjadwal => 1,
        TransferType.proxy => 6,
        TransferType.va => 6,
      }];

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Wrap(
      runSpacing: 6,
      children: [
        for (final (i, t) in TransferType.values.indexed)
          FractionallySizedBox(
            widthFactor: .25,
            child: StaggerIn(
              index: i,
              baseDelay: const Duration(milliseconds: 150),
              child: Pressable(
                key: ValueKey('type-${t.key}'),
                scale: .9,
                onTap: () => onTap(t),
                child: Column(
                  children: [
                    _Tile(color: colorOf(p, t), icon: iconOf(t), dimmed: !t.available),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 30,
                      child: Text(
                        t.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: AppText.caption.copyWith(color: p.text, fontSize: 11, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.color, required this.icon, required this.dimmed});
  final Color color;
  final IconData icon;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Opacity(
      opacity: dimmed ? .55 : 1,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(color, p.surface, .18)!, color],
          ),
          boxShadow: [BoxShadow(color: color.withValues(alpha: .35), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Icon(icon, color: p.onPrimary, size: 26),
      ),
    );
  }
}
