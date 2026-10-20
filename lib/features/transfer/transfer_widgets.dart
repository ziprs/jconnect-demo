import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/models.dart';
import '../../motion/odometer.dart';
import '../../motion/pressable.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';

/// Label kecil di atas field (mis. "No Rekening").
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6, top: 14),
    child: Text(text, style: AppText.label.copyWith(color: context.pal.text)),
  );
}

/// Kotak putih berbayang tipis (gaya kartu Figma).
BoxDecoration cardDeco(AppPalette p, {bool selected = false, double radius = 10}) => BoxDecoration(
  color: p.surface,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: selected ? p.primary.withValues(alpha: .5) : p.surface, width: 1.2),
  boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 10, offset: const Offset(0, 3))],
);

/// Pilihan radio dalam kartu (Rekening/Proxy, Antar Bank Jatim/Lain).
class RadioCard extends StatelessWidget {
  const RadioCard({super.key, required this.label, required this.selected, required this.onTap, this.height = 44});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      scale: .98,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: cardDeco(p, selected: selected),
        child: Row(
          children: [
            RadioDot(selected: selected),
            const SizedBox(width: 10),
            Expanded(
              child: Text(label, style: AppText.label.copyWith(color: p.text, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lingkaran radio dengan centang yang muncul memantul.
class RadioDot extends StatelessWidget {
  const RadioDot({super.key, required this.selected, this.size = 20});
  final bool selected;
  final double size;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: selected ? p.primary : p.textBody, width: 1.4),
        color: selected ? p.primarySoft : p.surface,
      ),
      child: AnimatedScale(
        scale: selected ? 1 : 0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutBack,
        child: Icon(Icons.check_rounded, size: size * .7, color: p.primary),
      ),
    );
  }
}

/// Field pilihan dengan chevron kanan (Nama Bank, Rekening Sumber, Metode, Tujuan).
class SelectField extends StatelessWidget {
  const SelectField({super.key, required this.text, required this.onTap, this.placeholder = false});
  final String text;
  final VoidCallback onTap;
  final bool placeholder;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      scale: .99,
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(.1, 0), end: Offset.zero).animate(a),
                    child: c,
                  ),
                ),
                child: Align(
                  key: ValueKey(text),
                  alignment: Alignment.centerLeft,
                  child: Text(text, style: AppText.label.copyWith(color: placeholder ? p.textMuted : p.text, fontSize: 13)),
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.textBody),
          ],
        ),
      ),
    );
  }
}

/// Field teks angka (No Rekening).
class DigitField extends StatelessWidget {
  const DigitField({super.key, required this.controller, required this.hint, this.maxLength = 20, this.onChanged, this.error = false});
  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final ValueChanged<String>? onChanged;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: error ? p.danger : p.border),
    );
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(maxLength)],
      onChanged: onChanged,
      style: AppText.body.copyWith(color: p.text, letterSpacing: 1),
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: AppText.label.copyWith(color: p.textMuted, fontSize: 13),
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        enabledBorder: border,
        border: border,
        focusedBorder: border.copyWith(borderSide: BorderSide(color: error ? p.danger : p.primary, width: 1.4)),
      ),
    );
  }
}

/// Lingkaran inisial nama (mis. "MN").
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.name, {super.key, this.size = 36, this.filled = false});
  final String name;
  final double size;
  final bool filled;

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts[1][0] : '')).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: filled ? p.primary : p.divider),
      child: Text(
        initials(name),
        style: AppText.labelBold.copyWith(color: filled ? p.onPrimary : p.primary, fontSize: size * .34),
      ),
    );
  }
}

/// Baris rekening sumber (kartu mini + nama + nomor + saldo).
class SourceAccountTile extends StatelessWidget {
  const SourceAccountTile({super.key, required this.account, this.selected, this.onTap, this.showBalance = true, this.maskNumber = false});
  final Account account;
  final bool? selected;
  final VoidCallback? onTap;
  final bool showBalance;
  final bool maskNumber;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final number = maskNumber ? '•••••••${account.number.substring(account.number.length - 3)}' : account.number;
    return Pressable(
      scale: .98,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: cardDeco(p, selected: selected ?? false, radius: 12),
        child: Row(
          children: [
            if (selected != null) ...[RadioDot(selected: selected!), const SizedBox(width: 10)],
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: AppImage(account.cardAsset, width: 96, height: 60, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(account.shortName, style: AppText.bodyBold.copyWith(color: p.text)),
                  Text(account.holder, style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                  Text(number, style: AppText.caption.copyWith(color: p.textBody, fontSize: 11, letterSpacing: .5)),
                  if (showBalance)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Odometer(
                        value: account.balance,
                        style: AppText.bodyBold.copyWith(color: p.primary, fontSize: 13),
                        duration: const Duration(milliseconds: 600),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
