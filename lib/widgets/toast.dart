import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/text.dart';

/// Toast melayang kecil di bawah layar.
void showToast(BuildContext context, String message, {IconData icon = Icons.check_circle_rounded}) {
  final p = context.pal;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.text,
        elevation: 0,
        duration: const Duration(milliseconds: 1800),
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            Icon(icon, color: p.gold, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: AppText.label.copyWith(color: p.onPrimary, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
}
