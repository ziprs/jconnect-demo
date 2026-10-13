import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// Lingkaran hijau membesar, lalu centang tergambar, dikelilingi titik-titik
/// kecil yang memencar (meniru ikon sukses di Figma).
class CheckDraw extends StatelessWidget {
  const CheckDraw({super.key, required this.animation});
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return CustomPaint(painter: _CheckPainter(animation, p.success, p.onPrimary, [p.success, p.gold, p.dangerSoft, p.warning]));
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.a, this.fill, this.stroke, this.dots) : super(repaint: a);
  final Animation<double> a;
  final Color fill, stroke;
  final List<Color> dots;

  double _seg(double t, double s, double e) => ((t - s) / (e - s)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final t = a.value;
    final c = size.center(Offset.zero);
    final r = size.shortestSide * .3;
    final pop = Curves.easeOutBack.transform(_seg(t, 0, .4));
    canvas.drawCircle(c, r * pop, Paint()..color = fill);
    // titik memencar
    final dt = _seg(t, .25, 1);
    if (dt > 0) {
      for (var i = 0; i < 10; i++) {
        final ang = i / 10 * math.pi * 2 + .3;
        final dist = r * (1.15 + .55 * Curves.easeOut.transform(dt));
        final o = c + Offset(math.cos(ang), math.sin(ang)) * dist;
        final alpha = dt < .7 ? 1.0 : 1 - (dt - .7) / .3;
        canvas.drawCircle(o, (i.isEven ? 2.6 : 1.8) * (1 - dt * .3), Paint()..color = dots[i % dots.length].withValues(alpha: alpha));
      }
    }
    // centang
    final ct = Curves.easeInOut.transform(_seg(t, .3, .75));
    if (ct > 0) {
      final path = Path()
        ..moveTo(c.dx - r * .42, c.dy + r * .02)
        ..lineTo(c.dx - r * .1, c.dy + r * .34)
        ..lineTo(c.dx + r * .46, c.dy - r * .3);
      final m = path.computeMetrics().first;
      canvas.drawPath(
        m.extractPath(0, m.length * ct),
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .16
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CheckPainter old) => false;
}
