import 'package:flutter/foundation.dart';

/// Mode desktop (Windows): aplikasi tampil di dalam bingkai HP dengan keyboard
/// di layar, supaya bisa dipakai di laptop/monitor sentuh tanpa keyboard fisik.
class DesktopMode {
  /// Hanya untuk test: paksa nyala/mati tanpa bergantung platform.
  static bool? debugOverride;

  static bool get enabled =>
      debugOverride ??
      (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.windows ||
              defaultTargetPlatform == TargetPlatform.linux ||
              defaultTargetPlatform == TargetPlatform.macOS));
}
