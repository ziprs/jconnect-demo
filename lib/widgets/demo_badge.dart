import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/text.dart';

/// Pil "MODE DEMO" yang selalu tampil di atas semua layar, supaya aplikasi
/// ini tidak pernah disangka JConnect asli.
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final top = MediaQuery.paddingOf(context).top;
    return Positioned(
      top: top + 2,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: pal.gold.withValues(alpha: .92),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'MODE DEMO',
              style: AppText.caption.copyWith(color: pal.text, fontWeight: FontWeight.w800, letterSpacing: .8, fontSize: 9),
            ),
          ),
        ),
      ),
    );
  }
}
