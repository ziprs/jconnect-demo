import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../data/demo_seed.dart';
import '../../theme/app_palette.dart';
import '../../widgets/bottom_sheet_frame.dart';
import 'transfer_widgets.dart';

/// Sheet "Tujuan Transfer": Investasi / Pemindahan Dana / Pembelian / Lainnya.
Future<String?> showPurposeSheet(BuildContext context, {String? selected}) {
  context.pal;
  return showJcSheet<String>(
    context,
    title: 'Tujuan Transfer',
    builder: (ctx) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      children: [
        for (final (i, x) in DemoSeed.purposes.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: RadioCard(
              label: x,
              selected: x == selected,
              onTap: () => Navigator.of(ctx).pop(x),
            ).animate(delay: (60 * i).ms).fadeIn().slideY(begin: .3, end: 0, curve: Curves.easeOutCubic),
          ),
      ],
    ),
  );
}
