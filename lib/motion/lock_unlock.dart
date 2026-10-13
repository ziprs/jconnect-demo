import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// Gembok emas yang terbuka saat [progress] 0→1 (pengait naik & berputar),
/// dengan lingkaran latar lembut dan titik dekorasi seperti ilustrasi MPIN Figma.
class LockUnlock extends StatelessWidget {
  const LockUnlock({super.key, required this.progress, this.filledDots = 0});
  final Animation<double> progress;
  final int filledDots;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return CustomPaint(painter: _LockPainter(progress, p.gold, p.warning, p.primarySoft, p.danger, p.onPrimary));
  }
}

class _LockPainter extends CustomPainter {
  _LockPainter(this.a, this.gold, this.orange, this.halo, this.badge, this.white) : super(repaint: a);
  final Animation<double> a;
  final Color gold, orange, halo, badge, white;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOutBack.transform(a.value.clamp(0.0, 1.0));
    final s = size.shortestSide;
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, s * .46, Paint()..color = halo.withValues(alpha: .55));
    // titik dekorasi
    final deco = [Offset(-.42, -.36), Offset(.4, -.28), Offset(-.36, .34), Offset(.44, .3)];
    for (var i = 0; i < deco.length; i++) {
      canvas.drawCircle(c + deco[i] * s, s * (i.isEven ? .025 : .018), Paint()..color = i.isEven ? orange : gold);
    }
    final bw = s * .44, bh = s * .34;
    final body = RRect.fromRectAndRadius(Rect.fromCenter(center: c + Offset(0, s * .09), width: bw, height: bh), Radius.circular(s * .07));
    // pengait
    final shackleW = bw * .62;
    final lift = s * .1 * t;
    canvas.save();
    final pivot = Offset(c.dx + shackleW / 2, body.top);
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(-math.pi * .12 * t);
    canvas.translate(-pivot.dx, -pivot.dy - lift);
    final sh = Path()
      ..moveTo(c.dx - shackleW / 2, body.top + s * .02)
      ..lineTo(c.dx - shackleW / 2, body.top - s * .1)
      ..arcToPoint(Offset(c.dx + shackleW / 2, body.top - s * .1), radius: Radius.circular(shackleW / 2))
      ..lineTo(c.dx + shackleW / 2, body.top + s * .02);
    canvas.drawPath(
      sh,
      Paint()
        ..color = gold.withValues(alpha: 1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .065
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
    // badan
    canvas.drawRRect(
      body,
      Paint()
        ..shader = LinearGradient(
          colors: [Color.lerp(gold, white, .25)!, orange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(body.outerRect),
    );
    // titik kode di badan
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(Offset(c.dx - bw * .24 + i * bw * .16, body.center.dy), s * .02, Paint()..color = white);
    }
    // lencana "?" → centang saat terbuka
    final bc = Offset(body.right - s * .02, body.bottom - s * .02);
    canvas.drawCircle(bc, s * .065, Paint()..color = Color.lerp(badge, const Color(0xFF289672), a.value.clamp(0.0, 1.0))!);
    final tp = TextPainter(
      text: TextSpan(
        text: a.value > .5 ? '✓' : '?',
        style: TextStyle(color: white, fontSize: s * .08, fontWeight: FontWeight.w800),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, bc - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _LockPainter old) => false;
}
