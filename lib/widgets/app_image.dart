import 'package:flutter/material.dart';

/// Image.asset dengan fallback kosong agar aset yang hilang tidak membuat layar error.
class AppImage extends StatelessWidget {
  const AppImage(this.path, {super.key, this.width, this.height, this.fit = BoxFit.contain, this.color, this.alignment = Alignment.center});
  final String path;
  final double? width, height;
  final BoxFit fit;
  final Color? color;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image.asset(
    path,
    width: width,
    height: height,
    fit: fit,
    color: color,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
    errorBuilder: (_, _, _) => SizedBox(width: width, height: height),
  );
}
