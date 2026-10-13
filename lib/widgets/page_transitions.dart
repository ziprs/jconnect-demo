import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Halaman dengan transisi fade (+ sedikit zoom).
CustomTransitionPage<void> fadePage(GoRouterState s, Widget child, {int ms = 450}) => CustomTransitionPage<void>(
      key: s.pageKey,
      child: child,
      transitionDuration: Duration(milliseconds: ms),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (_, a, _, c) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: ScaleTransition(scale: Tween(begin: 1.03, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: c),
      ),
    );

/// Halaman geser dari kanan (gaya iOS) — dipakai di alur transfer.
CustomTransitionPage<void> slidePage(GoRouterState s, Widget child) => CustomTransitionPage<void>(
      key: s.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (_, a, sa, c) {
        final inC = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        final outC = CurvedAnimation(parent: sa, curve: Curves.easeOutCubic);
        return SlideTransition(
          position: Tween(begin: Offset.zero, end: const Offset(-.25, 0)).animate(outC),
          child: SlideTransition(position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(inC), child: c),
        );
      },
    );

/// Titik asal untuk transisi "membesar dari ikon" (container transform).
class RevealOrigin {
  static Rect? rect;
}

/// Halaman yang tumbuh dari kotak ikon yang disentuh ([RevealOrigin.rect])
/// menjadi layar penuh — meniru container transform Material.
CustomTransitionPage<void> expandPage(GoRouterState s, Widget child) => CustomTransitionPage<void>(
      key: s.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 520),
      reverseTransitionDuration: const Duration(milliseconds: 380),
      transitionsBuilder: (ctx, a, _, c) {
        final origin = RevealOrigin.rect;
        if (origin == null) return FadeTransition(opacity: a, child: c);
        final curve = CurvedAnimation(parent: a, curve: Curves.easeInOutCubicEmphasized, reverseCurve: Curves.easeInCubic);
        return AnimatedBuilder(
          animation: curve,
          child: c,
          builder: (context, child) {
            final size = MediaQuery.sizeOf(context);
            final full = Offset.zero & size;
            final t = curve.value;
            final r = Rect.lerp(origin, full, t)!;
            final radius = 22 * (1 - t);
            return Stack(children: [
              Positioned.fromRect(
                rect: r,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: size.width,
                    maxWidth: size.width,
                    minHeight: size.height,
                    maxHeight: size.height,
                    child: Transform.translate(
                      offset: Offset(-r.left * (1 - t) * 0, 0),
                      child: Opacity(opacity: Curves.easeIn.transform((t * 1.6).clamp(0.0, 1.0)), child: child),
                    ),
                  ),
                ),
              ),
            ]);
          },
        );
      },
    );
