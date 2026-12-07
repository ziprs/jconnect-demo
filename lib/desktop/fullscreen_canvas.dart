import 'package:flutter/material.dart';

/// Tampilan desktop tanpa bingkai HP: aplikasi mengisi seluruh layar.
/// Tinggi logis dikunci [logicalHeight] supaya ukuran huruf/tombol sama
/// dengan versi HP, lalu diperbesar mengikuti tinggi layar (4K, 1080p, dst.);
/// lebar logis mengikuti rasio layar (16:9 → ±1627).
class FullscreenCanvas extends StatelessWidget {
  const FullscreenCanvas({super.key, required this.child});
  final Widget child;

  static const logicalHeight = 915.0;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final real = mq.size;
    if (real.isEmpty) return const SizedBox();
    final scale = real.height / logicalHeight;
    final logical = Size(real.width / scale, logicalHeight);
    return ColoredBox(
      color: Colors.black,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox.fromSize(
          size: logical,
          child: MediaQuery(
            data: mq.copyWith(
              size: logical,
              padding: EdgeInsets.zero,
              viewPadding: EdgeInsets.zero,
              viewInsets: EdgeInsets.zero,
              systemGestureInsets: EdgeInsets.zero,
            ),
            child: Material(type: MaterialType.transparency, child: child),
          ),
        ),
      ),
    );
  }
}
