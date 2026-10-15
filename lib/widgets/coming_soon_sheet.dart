import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_palette.dart';
import '../theme/text.dart';
import 'bottom_sheet_frame.dart';
import 'jc_button.dart';

/// Sheet "Fitur sedang dikembangkan" untuk semua menu di luar cakupan v1.
/// [onTryTransfer] (opsional) menampilkan tombol untuk langsung mencoba Transfer.
Future<void> showComingSoon(BuildContext context, String featureName, {VoidCallback? onTryTransfer}) {
  final p = context.pal;
  return showJcSheet(
    context,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 150, width: 220, child: _BuildingAnim()),
          const SizedBox(height: 8),
          Text(
            'Fitur sedang dikembangkan',
            textAlign: TextAlign.center,
            style: AppText.h2.copyWith(color: p.text),
          ).animate().fadeIn(delay: 120.ms).slideY(begin: .3, end: 0, curve: Curves.easeOutCubic),
          const SizedBox(height: 8),
          Text(
            'Menu $featureName akan segera hadir di JConnect Demo.\nSaat ini, silakan coba menu Transfer ya!',
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: p.textMuted),
          ).animate().fadeIn(delay: 220.ms),
          const SizedBox(height: 22),
          if (onTryTransfer != null) ...[
            JcButton(
              label: 'Coba Transfer',
              icon: Icons.swap_horiz_rounded,
              width: double.infinity,
              onTap: () {
                Navigator.of(ctx).pop();
                onTryTransfer();
              },
            ),
            const SizedBox(height: 10),
          ],
          JcButton(label: 'Mengerti', style: JcButtonStyle.outline, width: double.infinity, onTap: () => Navigator.of(ctx).pop()),
        ],
      ),
    ),
  );
}

/// Ilustrasi bergerak: dua roda gigi berputar berlawanan + kotak bata yang
/// tersusun memantul + garis peringatan berjalan.
class _BuildingAnim extends StatefulWidget {
  const _BuildingAnim();
  @override
  State<_BuildingAnim> createState() => _BuildingAnimState();
}

class _BuildingAnimState extends State<_BuildingAnim> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) {
        final t = _c.value;
        double bounce(double phase) => -10 * math.max(0, math.sin((t * 2 + phase) * math.pi * 2)).toDouble();
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(shape: BoxShape.circle, color: p.primarySoft),
            ),
            Positioned(
              left: 52,
              top: 28,
              child: Transform.rotate(
                angle: t * math.pi * 2,
                child: Icon(Icons.settings_rounded, size: 58, color: p.primary),
              ),
            ),
            Positioned(
              right: 58,
              top: 22,
              child: Transform.rotate(
                angle: -t * math.pi * 2 * 1.6,
                child: Icon(Icons.settings_rounded, size: 36, color: p.gold),
              ),
            ),
            for (var i = 0; i < 3; i++)
              Positioned(
                bottom: 24,
                left: 70.0 + i * 28,
                child: Transform.translate(
                  offset: Offset(0, bounce(i * .18)),
                  child: Container(
                    width: 24,
                    height: 18,
                    decoration: BoxDecoration(color: i == 1 ? p.gold : p.primary, borderRadius: BorderRadius.circular(4)),
                  ),
                ),
              ),
            Positioned(
              bottom: 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(width: 150, height: 10, child: CustomPaint(painter: _StripePainter(t, p.gold, p.text))),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StripePainter extends CustomPainter {
  _StripePainter(this.t, this.a, this.b);
  final double t;
  final Color a, b;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = a);
    final paint = Paint()..color = b;
    const w = 12.0;
    final shift = (t * 4 % 1) * w * 2;
    for (var x = -w * 2 + shift; x < size.width + w; x += w * 2) {
      canvas.drawPath(
        Path()
          ..moveTo(x, size.height)
          ..lineTo(x + w, 0)
          ..lineTo(x + w * 2, 0)
          ..lineTo(x + w, size.height)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StripePainter old) => old.t != t;
}
