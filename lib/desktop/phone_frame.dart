import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../theme/app_palette.dart';
import '../theme/text.dart';

/// Tampilan desktop: latar hijau JConnect + "HP" di tengah yang membesar
/// mengikuti tinggi layar. Di dalamnya aplikasi melihat layar HP 412×915
/// lengkap dengan status bar.
class PhoneFrame extends StatefulWidget {
  const PhoneFrame({super.key, required this.child});
  final Widget child;

  static const screen = Size(412, 915);
  static const bezel = 12.0;
  static const statusBarHeight = 30.0;

  // Warna bodi HP = perangkat keras, bukan bagian tema aplikasi.
  static const _bodyColor = Color(0xFF15191B);
  static const _edgeColor = Color(0xFF3A4246);

  @override
  State<PhoneFrame> createState() => _PhoneFrameState();
}

class _PhoneFrameState extends State<PhoneFrame> {
  // Ikon status bar putih (Beranda berlatar hijau) atau gelap (layar putih).
  final _lightIcons = ValueNotifier(false);

  @override
  void dispose() {
    _lightIcons.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final mq = MediaQuery.of(context);
    const screen = PhoneFrame.screen;
    final device = Container(
      width: screen.width + PhoneFrame.bezel * 2,
      height: screen.height + PhoneFrame.bezel * 2,
      padding: const EdgeInsets.all(PhoneFrame.bezel),
      decoration: BoxDecoration(
        color: PhoneFrame._bodyColor,
        borderRadius: BorderRadius.circular(54),
        border: Border.all(color: PhoneFrame._edgeColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: p.scrim.withValues(alpha: .35),
            blurRadius: 48,
            offset: const Offset(0, 22),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(42),
        child: SizedBox.fromSize(
          size: screen,
          child: MediaQuery(
            data: mq.copyWith(
              size: screen,
              padding: const EdgeInsets.only(top: PhoneFrame.statusBarHeight),
              viewPadding: const EdgeInsets.only(
                top: PhoneFrame.statusBarHeight,
              ),
              viewInsets: EdgeInsets.zero,
              systemGestureInsets: EdgeInsets.zero,
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: _StatusStyleProbe(
                    lightIcons: _lightIcons,
                    child: widget.child,
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: PhoneFrame.statusBarHeight,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _lightIcons,
                    builder: (_, light, _) =>
                        _StatusBar(color: light ? p.onPrimary : p.text),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // Bingkai berada di luar Navigator → beri Material agar teks tidak bergaris kuning.
    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -.2),
            radius: 1.1,
            colors: [
              p.primary,
              p.primaryDark,
              Color.lerp(p.primaryDark, p.text, .55)!,
            ],
            stops: const [0, .55, 1],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 34),
              child: FittedBox(child: device),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 10,
              child: IgnorePointer(
                child: Text(
                  'JConnect Demo · aplikasi edukasi · semua data fiktif',
                  textAlign: TextAlign.center,
                  style: AppText.label.copyWith(
                    color: p.onPrimary.withValues(alpha: .7),
                    letterSpacing: .3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBar extends StatefulWidget {
  const _StatusBar({required this.color});
  final Color color;

  @override
  State<_StatusBar> createState() => _StatusBarState();
}

class _StatusBarState extends State<_StatusBar> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = clock.now();
    final hm =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final c = widget.color;
    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 6, 24, 0),
        child: Row(
          children: [
            Text(hm, style: AppText.labelBold.copyWith(color: c, fontSize: 13)),
            const Spacer(),
            Icon(Icons.signal_cellular_alt_rounded, size: 15, color: c),
            const SizedBox(width: 4),
            Icon(Icons.wifi_rounded, size: 15, color: c),
            const SizedBox(width: 4),
            Icon(Icons.battery_full_rounded, size: 15, color: c),
          ],
        ),
      ),
    );
  }
}

/// Membaca `AnnotatedRegion<SystemUiOverlayStyle>` di bagian atas layar HP —
/// cara yang sama dengan Flutter di Android — untuk menentukan warna ikon
/// status bar tiruan.
class _StatusStyleProbe extends SingleChildRenderObjectWidget {
  const _StatusStyleProbe({required this.lightIcons, required super.child});
  final ValueNotifier<bool> lightIcons;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStatusStyleProbe(lightIcons);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderStatusStyleProbe renderObject,
  ) {
    renderObject.lightIcons = lightIcons;
  }
}

class _RenderStatusStyleProbe extends RenderProxyBox {
  _RenderStatusStyleProbe(this.lightIcons);
  ValueNotifier<bool> lightIcons;
  bool _scheduled = false;

  @override
  bool get isRepaintBoundary => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (_scheduled) return;
    _scheduled = true;
    // Setelah komposisi selesai offset layer sudah final.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      final l = layer;
      if (!attached || l is! OffsetLayer) return;
      final style = l.find<SystemUiOverlayStyle>(
        l.offset + Offset(size.width / 2, 2),
      );
      lightIcons.value = style?.statusBarIconBrightness == Brightness.light;
    });
  }
}
