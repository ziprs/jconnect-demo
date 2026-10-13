import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Muncul berurutan: fade + naik + pegas kecil. [index] menentukan jeda.
class StaggerIn extends StatelessWidget {
  const StaggerIn({
    super.key,
    required this.index,
    required this.child,
    this.delayStep = const Duration(milliseconds: 40),
    this.baseDelay = Duration.zero,
    this.offsetY = .25,
  });

  final int index;
  final Widget child;
  final Duration delayStep;
  final Duration baseDelay;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    return child
        .animate(delay: baseDelay + delayStep * index)
        .fadeIn(duration: 260.ms, curve: Curves.easeOut)
        .slideY(begin: offsetY, end: 0, duration: 420.ms, curve: Curves.easeOutCubic)
        .scaleXY(begin: .92, end: 1, duration: 520.ms, curve: Curves.easeOutBack);
  }
}
