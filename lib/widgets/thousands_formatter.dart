import 'package:flutter/services.dart';

import '../domain/money.dart';

/// Format ribuan saat mengetik: 1500000 → 1.500.000 (kursor selalu di akhir).
class ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final v = parseRupiahDigits(newValue.text);
    final text = v == 0 ? '' : formatRupiah(v, withPrefix: false);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
