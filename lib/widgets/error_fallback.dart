import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_palette.dart';
import '../theme/text.dart';

/// Pengganti kotak abu-abu Flutter saat terjadi error tak terduga di build rilis:
/// pesan ramah + tombol kembali ke Beranda, supaya HP stage tidak "macet".
class ErrorFallback extends StatelessWidget {
  const ErrorFallback({super.key, required this.onHome});
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    const p = AppPalette.hijau;
    return Material(
      color: p.bg,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sentiment_dissatisfied_rounded, size: 48, color: p.primary),
              const SizedBox(height: 10),
              Text(
                'Ups, ada yang kurang tepat',
                textAlign: TextAlign.center,
                style: AppText.title.copyWith(color: p.text),
              ),
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: p.primary, foregroundColor: p.onPrimary),
                onPressed: onHome,
                child: const Text('Kembali ke Beranda'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pasang [ErrorFallback] sebagai ErrorWidget (hanya di rilis; debug tetap memakai layar merah).
void installErrorFallback(GlobalKey<NavigatorState> navigatorKey) {
  if (!kReleaseMode) return;
  ErrorWidget.builder = (details) => ErrorFallback(
    onHome: () {
      final ctx = navigatorKey.currentContext;
      if (ctx != null) GoRouter.of(ctx).go('/home');
    },
  );
}
