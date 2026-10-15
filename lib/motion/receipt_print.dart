import 'package:flutter/material.dart';

/// Kertas resi "keluar dari printer": terungkap dari atas ke bawah sambil turun sedikit.
class ReceiptPrint extends StatefulWidget {
  const ReceiptPrint({super.key, required this.child, this.duration = const Duration(milliseconds: 1100), this.delay = Duration.zero});
  final Widget child;
  final Duration duration;
  final Duration delay;

  @override
  State<ReceiptPrint> createState() => _ReceiptPrintState();
}

class _ReceiptPrintState extends State<ReceiptPrint> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reveal = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: reveal,
      child: widget.child,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -24 * (1 - reveal.value)),
        child: ClipRect(
          child: Align(alignment: Alignment.topCenter, heightFactor: reveal.value, child: child),
        ),
      ),
    );
  }
}
