import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/domain/billing.dart';

void main() {
  group('operator & nomor HP', () {
    test('deteksi operator dari awalan', () {
      expect(detectOperator('081234567890'), Operator.telkomsel);
      expect(detectOperator('085212345678'), Operator.telkomsel);
      expect(detectOperator('081512345678'), Operator.indosat);
      expect(detectOperator('085712345678'), Operator.indosat);
      expect(detectOperator('087889172727'), Operator.xl);
      expect(detectOperator('083112345678'), Operator.axis);
      expect(detectOperator('089612345678'), Operator.tri);
      expect(detectOperator('088112345678'), Operator.smartfren);
      expect(detectOperator(''), isNull);
    });
    test('demo: nomor tak dikenal tetap dapat operator fiktif yang sama', () {
      expect(detectOperator('0700'), isNotNull);
      expect(detectOperator('08'), isNotNull);
      expect(detectOperator('070012345678'), detectOperator('070012345678'));
    });
    test('demo: nomor HP bebas — cukup angka & tidak kosong', () {
      expect(validatePhone('087889172727'), isNull);
      expect(validatePhone('0878'), isNull);
      expect(validatePhone('08788917272712'), isNull);
      expect(validatePhone('070012345678'), isNull);
      expect(validatePhone(''), msgPhoneLength);
    });
  });

  test('harga pulsa = nominal + admin 1.500', () {
    expect(pulsaNominals, [15000, 20000, 25000, 75000, 100000, 200000]);
    expect(pulsaAdmin, 1500);
  });

  test('paket data tersedia untuk setiap operator, harga positif', () {
    for (final o in Operator.values) {
      final p = packagesFor(o);
      expect(p, isNotEmpty, reason: o.name);
      expect(p.every((x) => x.price > 0 && x.name.isNotEmpty), isTrue);
    }
  });

  group('PLN', () {
    test('validasi ID pelanggan', () {
      expect(validatePlnId(''), msgPlnShort);
      for (final id in ['1', '1234567890', '12345678901', '1234567890123', '00012345678']) {
        expect(validatePlnId(id), isNull, reason: id);
      }
    });
    test('pelanggan & token deterministik, token 20 digit berkelompok', () {
      final c1 = plnCustomer('12345588612'), c2 = plnCustomer('12345588612');
      expect(c1.name, c2.name);
      expect(c1.tariff, startsWith('R1/'));
      final t = plnToken('12345588612', 100000, 'ref1');
      expect(t, matches(RegExp(r'^\d{4}-\d{4}-\d{4}-\d{4}-\d{4}$')));
      expect(plnToken('12345588612', 100000, 'ref1'), t);
      expect(plnToken('12345588612', 100000, 'ref2'), isNot(t));
    });
    test('kWh sebanding nominal', () {
      expect(plnKwh(100000), greaterThan(plnKwh(50000)));
    });
    test('tagihan pascabayar deterministik dan masuk akal', () {
      final b = plnBill('12345678900');
      expect(b, plnBill('12345678900'));
      expect(b.sheets, inInclusiveRange(1, 3));
      expect(b.amount, greaterThan(50000));
      expect(b.periods.length, b.sheets);
    });
  });

  group('PDAM', () {
    test('wilayah sesuai Figma', () {
      expect(pdamRegions.first, 'PDAM Tirta Kanjuruhan Malang');
      expect(pdamRegions, contains('Kota Surabaya'));
      expect(pdamRegions.length, 9);
    });
    test('validasi ID', () {
      expect(validatePdamId(''), msgPdamShort);
      expect(validatePdamId('123'), isNull);
      expect(validatePdamId('00012345'), isNull);
      expect(validatePdamId('12345678'), isNull);
    });
    test('tagihan: total = jumlah tagihan per bulan', () {
      final b = pdamBill('Kota Surabaya', '12345678');
      expect(b.months, isNotEmpty);
      expect(b.amount, b.months.fold<int>(0, (s, m) => s + m.total));
      for (final m in b.months) {
        expect(m.total, m.k1 + m.k2 + m.k3 + m.denda + m.usage);
      }
    });
  });

  group('BPJS', () {
    test('validasi VA', () {
      expect(validateBpjsVa('8888801234567890'), isNull);
      expect(validateBpjsVa(''), msgBpjsInvalid);
      expect(validateBpjsVa('1234'), isNull);
      expect(validateBpjsVa('1234567890123456'), isNull);
      expect(validateBpjsVa('8888801234560000'), isNull);
    });
    test('total iuran = peserta × iuran × bulan', () {
      final b = bpjsBill('8888801234567890', 2);
      expect(b.total, b.participants * bpjsIuranPerPeserta * 2);
      expect(b.participants, inInclusiveRange(1, 5));
    });
  });

  group('e-wallet', () {
    test('nominal & validasi', () {
      expect(ewalletNominals, [50000, 100000, 150000, 200000, 500000, 1000000]);
      expect(validateEwalletAmount(5000), msgEwalletMin);
      expect(validateEwalletAmount(15000), isNull);
      expect(validateEwalletAmount(20000000), msgEwalletMax);
    });
    test('nama akun deterministik', () {
      expect(ewalletAccountName(EWallet.gopay, '081234567890'), ewalletAccountName(EWallet.gopay, '081234567890'));
    });
  });

  group('QRIS & tarik tunai', () {
    test('merchant deterministik dan payload CPM bertanda demo', () {
      expect(pickMerchant(3), pickMerchant(3));
      expect(cpmPayload('0123567891', 1), contains('DEMO'));
    });
    test('validasi tarik tunai: minimal, maksimal, kelipatan', () {
      expect(validateTarik(20000), msgTarikMin);
      expect(validateTarik(5000000), msgTarikMax);
      expect(validateTarik(120000), msgTarikMultiple);
      expect(validateTarik(150000), isNull);
    });
    test('kode tarik tunai 6 digit deterministik', () {
      expect(cardlessCode('a'), matches(RegExp(r'^\d{6}$')));
      expect(cardlessCode('a'), cardlessCode('a'));
    });
  });
}
