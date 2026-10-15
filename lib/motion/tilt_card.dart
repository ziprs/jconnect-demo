import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Kartu yang sedikit miring mengikuti kemiringan HP (accelerometer),
/// dengan kilau bergerak. Aman bila sensor tidak tersedia.
class TiltCard extends StatefulWidget {
  const TiltCard({super.key, required this.child, this.maxTilt = .07, this.shine = true, this.radius = 14});

  static bool sensorsEnabled = true;

  final Widget child;
  final double maxTilt;
  final bool shine;
  final double radius;

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  StreamSubscription<AccelerometerEvent>? _sub;
  double _x = 0, _y = 0; // terfilter, -1..1

  @override
  void initState() {
    super.initState();
    if (!TiltCard.sensorsEnabled) return;
    try {
      _sub = accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen(
        (e) {
          // HP tegak: y ≈ 9.8. Ambil x (miring kiri-kanan) & deviasi z (miring depan-belakang).
          final tx = (e.x / 9.8).clamp(-1.0, 1.0);
          final ty = ((e.z - 4) / 9.8).clamp(-1.0, 1.0);
          const k = .12; // low-pass
          final nx = _x + (tx - _x) * k, ny = _y + (ty - _y) * k;
          if ((nx - _x).abs() > .002 || (ny - _y).abs() > .002) {
            setState(() {
              _x = nx;
              _y = ny;
            });
          }
        },
        onError: (_) {},
        cancelOnError: true,
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = Matrix4.identity()
      ..setEntry(3, 2, .0012)
      ..rotateY(-_x * widget.maxTilt * math.pi)
      ..rotateX(_y * widget.maxTilt * math.pi * .6);
    Widget card = widget.child;
    if (widget.shine) {
      card = Stack(
        children: [
          card,
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.radius),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1.4 + _x * .9, -1),
                      end: Alignment(1.4 + _x * .9, 1),
                      colors: const [Color(0x00FFFFFF), Color(0x33FFFFFF), Color(0x00FFFFFF)],
                      stops: [(.35 + _x * .25).clamp(0.0, 1.0), (.5 + _x * .25).clamp(0.0, 1.0), (.65 + _x * .25).clamp(0.0, 1.0)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Transform(transform: m, alignment: Alignment.center, child: card);
  }
}
