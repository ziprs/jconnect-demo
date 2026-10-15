import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../domain/money.dart';
import '../../domain/models.dart';
import '../../motion/pressable.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/bottom_sheet_frame.dart';
import 'transfer_widgets.dart';

/// Sheet "Metode Transfer" — teks persis seperti Figma.
Future<TransferMethod?> showMethodSheet(BuildContext context, {TransferMethod? selected}) {
  final p = context.pal;
  return showJcSheet<TransferMethod>(
    context,
    title: 'Metode Transfer',
    builder: (ctx) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      children: [
        for (final (i, m) in TransferMethod.values.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Pressable(
              scale: .98,
              onTap: () => Navigator.of(ctx).pop(m),
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                decoration: cardDeco(p, selected: m == selected, radius: 12),
                child: Row(
                  children: [
                    RadioDot(selected: m == selected, size: 22),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: m.label,
                                  style: AppText.title.copyWith(color: p.text, fontWeight: FontWeight.w500),
                                ),
                                TextSpan(
                                  text: ' (Biaya ${formatRupiah(m.fee)})',
                                  style: AppText.label.copyWith(color: p.text, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          for (final l in m.descLines) _line(p, l),
                          _line(p, 'Limit Per Transaksi ${formatRupiah(m.limitPerTrx)}'),
                          _line(p, 'Limit Harian ${formatRupiah(m.limitDaily)}'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ).animate(delay: (70 * i).ms).fadeIn().slideX(begin: .15, end: 0, curve: Curves.easeOutCubic),
          ),
      ],
    ),
  );
}

Widget _line(AppPalette p, String s) => Padding(
  padding: const EdgeInsets.only(top: 4),
  child: Text(s, style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
);
