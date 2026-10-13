import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/bottom_sheet_frame.dart';
import '../../widgets/jc_button.dart';
import 'transfer_widgets.dart';

/// Sheet "Rekening Tujuan": konfirmasi nama penerima. Mengembalikan true bila Lanjut.
Future<bool?> showRecipientSheet(BuildContext context, {required String name, required String bankName, required String number}) {
  final p = context.pal;
  return showJcSheet<bool>(
    context,
    title: 'Rekening Tujuan',
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InitialsAvatar(name, size: 56, filled: true).animate().scaleXY(begin: .3, end: 1, duration: 500.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 12),
          Text(
            name,
            textAlign: TextAlign.center,
            style: AppText.h2.copyWith(color: p.text, fontSize: 18),
          ).animate(delay: 120.ms).fadeIn().slideY(begin: .3, end: 0),
          const SizedBox(height: 6),
          Text('$bankName $number', style: AppText.body.copyWith(color: p.textBody)).animate(delay: 180.ms).fadeIn(),
          const SizedBox(height: 14),
          Text('Pastikan nama penerima transfer benar', style: AppText.label.copyWith(color: p.textBody)),
          const SizedBox(height: 20),
          JcButton(label: 'Lanjut', style: JcButtonStyle.outline, width: 180, onTap: () => Navigator.of(ctx).pop(true)),
        ],
      ),
    ),
  );
}
