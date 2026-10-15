import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/domain/money.dart';

void main() {
  test('formatRupiah memakai titik ribuan dan prefix Rp', () {
    expect(formatRupiah(17081961), 'Rp 17.081.961');
    expect(formatRupiah(0), 'Rp 0');
    expect(formatRupiah(2500, withPrefix: false), '2.500');
  });

  test('parseRupiahDigits hanya mengambil digit', () {
    expect(parseRupiahDigits('Rp 0.050.000'), 50000);
    expect(parseRupiahDigits(''), 0);
    expect(parseRupiahDigits('12a,3'), 123);
    expect(parseRupiahDigits('00000'), 0);
  });

  test('parseRupiahDigits membatasi nilai sangat besar', () {
    expect(parseRupiahDigits('99999999999999999999'), 999999999999);
  });
}
