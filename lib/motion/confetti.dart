import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// Ledakan konfeti hijau–emas yang digerakkan oleh [animation] (0→1).
class ConfettiBurst extends StatelessWidget {
  const ConfettiBurst({super.key, required this.animation, this.count = 90, this.seed = 7});

  final Animation<double> animation;
  final int count;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final colors = [p.primary, p.gold, p.primarySoft, p.primaryDark, p.gold.withValues(alpha: .7)];
    final rnd = math.Random(seed);
    final parts = List.generate(count, (i) {
      final ang = -math.pi / 2 + (rnd.nextDouble() - .5) * math.pi * 1.25;
      final speed = .55 + rnd.nextDouble() * .75;
      return _Part(
        vx: math.cos(ang) * speed,
        vy: math.sin(ang) * speed,
        spin: (rnd.nextDouble() - .5) * 18,
        w: 5 + rnd.nextDouble() * 6,
        h: 3 + rnd.nextDouble() * 4,
        color: colors[i % colors.length],
        circle: rnd.nextDouble() < .3,
      );
    });
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(painter: _ConfettiPainter(animation, parts), size: Size.infinite),
      ),
    );
  }
}

class _Part {
  const _Part({
    required this.vx,
    required this.vy,
    required this.spin,
    required this.w,
    required this.h,
    required this.color,
    required this.circle,
  });
  final double vx, vy, spin, w, h;
  final Color color;
  final bool circle;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.a, this.parts) : super(repaint: a);
  final Animation<double> a;
  final List<_Part> parts;

  @override
  void paint(Canvas canvas, Size size) {
    final t = a.value;
    if (t <= 0 || t >= 1) return;
    final origin = Offset(size.width / 2, size.height * .42);
    final scale = size.shortestSide * .95;
    final fade = t < .75 ? 1.0 : (1 - (t - .75) / .25);
    final paint = Paint();
    for (final p in parts) {
      // gerak parabola + hambatan udara
      final drag = 1 - math.exp(-3.2 * t);
      final dx = p.vx * drag / 3.2 * scale * 1.6;
      final dy = (p.vy * drag / 3.2 * 1.6 + 1.1 * t * t) * scale;
      paint.color = p.color.withValues(alpha: p.color.a * fade);
      canvas.save();
      canvas.translate(origin.dx + dx, origin.dy + dy);
      canvas.rotate(p.spin * t);
      if (p.circle) {
        canvas.drawCircle(Offset.zero, p.h * .7, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.w, height: p.h), const Radius.circular(1.2)),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => false;
}
