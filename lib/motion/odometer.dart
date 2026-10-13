import 'dart:ui';

import 'package:flutter/material.dart';

import '../domain/money.dart';

/// Angka Rupiah yang "bergulir" dari nilai lama ke nilai baru.
/// [hidden] menampilkan titik-titik dengan transisi blur.
class Odometer extends StatefulWidget {
  const Odometer({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 900),
    this.prefix = true,
    this.hidden = false,
    this.startFromZero = false,
  });

  final int value;
  final TextStyle? style;
  final Duration duration;
  final bool prefix;
  final bool hidden;
  final bool startFromZero;

  @override
  State<Odometer> createState() => _OdometerState();
}

class _OdometerState extends State<Odometer> {
  late int _from = widget.startFromZero ? 0 : widget.value;

  @override
  void didUpdateWidget(covariant Odometer old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _from = old.value;
  }

  @override
  Widget build(BuildContext context) {
    final style = (widget.style ?? DefaultTextStyle.of(context).style)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, a) => AnimatedBuilder(
        animation: a,
        child: child,
        builder: (_, c) => ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: (1 - a.value) * 6, sigmaY: (1 - a.value) * 6),
          child: Opacity(opacity: a.value, child: c),
        ),
      ),
      child: widget.hidden
          ? Text('${widget.prefix ? 'Rp ' : ''}••••••••', key: const ValueKey('hidden'), style: style)
          : TweenAnimationBuilder<double>(
              key: const ValueKey('shown'),
              tween: Tween(begin: _from.toDouble(), end: widget.value.toDouble()),
              duration: widget.duration,
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => Text(formatRupiah(v.round(), withPrefix: widget.prefix), style: style),
            ),
    );
  }
}
