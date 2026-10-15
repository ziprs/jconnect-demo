import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../motion/check_draw.dart';
import '../theme/app_palette.dart';
import '../theme/text.dart';
import 'jc_button.dart';

enum PopupIcon { alert, success }

/// Pop-up gaya Figma: ikon (alert merah / sukses hijau) + pesan + tombol.
/// Mengembalikan `true` bila tombol utama ditekan, `false` bila tombol kedua.
Future<bool?> showJcPopup(
  BuildContext context, {
  PopupIcon icon = PopupIcon.alert,
  required String message,
  String? subMessage,
  String primaryLabel = 'OK',
  String? secondaryLabel,
}) {
  final p = context.pal;
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'popup',
    barrierColor: p.scrim,
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (ctx, _, _) => Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 320,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(16)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 92, height: 92, child: icon == PopupIcon.alert ? const _AlertIcon() : const _SuccessIcon()),
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: p.textBody, fontSize: 15),
              ),
              if (subMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  subMessage,
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(color: p.danger),
                ),
              ],
              const SizedBox(height: 20),
              if (secondaryLabel == null)
                JcButton(label: primaryLabel, width: double.infinity, onTap: () => Navigator.of(ctx).pop(true))
              else
                Row(
                  children: [
                    Expanded(
                      child: JcButton(label: secondaryLabel, style: JcButtonStyle.outline, onTap: () => Navigator.of(ctx).pop(false)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: JcButton(label: primaryLabel, onTap: () => Navigator.of(ctx).pop(true)),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    ),
    transitionBuilder: (_, a, _, child) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn);
      return FadeTransition(
        opacity: a,
        child: ScaleTransition(scale: Tween(begin: .85, end: 1.0).animate(c), child: child),
      );
    },
  );
}

class _AlertIcon extends StatelessWidget {
  const _AlertIcon();
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(shape: BoxShape.circle, color: p.dangerSoft.withValues(alpha: .12)),
        ),
        Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(shape: BoxShape.circle, color: p.dangerSoft),
          child: Icon(Icons.priority_high_rounded, color: p.onPrimary, size: 42),
        ),
      ],
    ).animate().scaleXY(begin: .6, end: 1, duration: 420.ms, curve: Curves.elasticOut).then().shake(hz: 4, rotation: .04, duration: 360.ms);
  }
}

class _SuccessIcon extends StatefulWidget {
  const _SuccessIcon();
  @override
  State<_SuccessIcon> createState() => _SuccessIconState();
}

class _SuccessIconState extends State<_SuccessIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CheckDraw(animation: _c);
}
