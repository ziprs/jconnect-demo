/// Format & parse Rupiah tanpa bergantung locale perangkat.
String formatRupiah(int v, {bool withPrefix = true}) {
  final neg = v < 0;
  final s = v.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  final body = '${neg ? '-' : ''}$buf';
  return withPrefix ? 'Rp $body' : body;
}

const _maxRupiah = 999999999999;

/// Ambil digit saja dari input bebas (tempelan, titik, huruf); kosong → 0.
int parseRupiahDigits(String s) {
  final digits = s.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return 0;
  final trimmed = digits.replaceFirst(RegExp(r'^0+'), '');
  if (trimmed.isEmpty) return 0;
  if (trimmed.length > 12) return _maxRupiah;
  final v = int.parse(trimmed);
  return v > _maxRupiah ? _maxRupiah : v;
}
