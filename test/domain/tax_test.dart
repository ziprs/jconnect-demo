import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/domain/tax.dart';

void main() {
  final now = DateTime(2026, 10, 15);

  group('PBB', () {
    test('daftar wilayah = 38 kab/kota Jawa Timur, diawali Kota Surabaya', () {
      expect(pbbRegions.length, 38);
      expect(pbbRegions.first, 'Kota Surabaya');
      expect(pbbRegions.toSet().length, 38);
    });

    test('NOP wajib 18 digit angka', () {
      expect(validateNop(''), msgNopLength);
      expect(validateNop('35781700010180112'), msgNopLength);
      expect(validateNop('3578170001018011AB'), msgNopLength);
      expect(validateNop('357817000101801120'), isNull);
    });

    test('NOP berawalan 000 dianggap tidak ditemukan', () {
      expect(validateNop('000817000101801120'), msgNopNotFound);
    });

    test('tagihan deterministik: NOP sama → hasil sama', () {
      final a = pbbBill('Kota Batu', '357901000100100010', now: now);
      final b = pbbBill('Kota Batu', '357901000100100010', now: now);
      expect(a.name, b.name);
      expect(a.kelurahan, b.kelurahan);
      expect(a.periods.map((p) => (p.year, p.pokok, p.denda)), b.periods.map((p) => (p.year, p.pokok, p.denda)));
    });

    test('periode: tahun berjalan + tunggakan berurutan menurun, maks 11', () {
      for (var i = 0; i < 40; i++) {
        final nop = (357800000000000000 + i * 7919).toString();
        final bill = pbbBill('Kota Surabaya', nop, now: now);
        expect(bill.periods, isNotEmpty);
        expect(bill.periods.length, lessThanOrEqualTo(11));
        expect(bill.periods.first.year, 2026);
        for (var k = 1; k < bill.periods.length; k++) {
          expect(bill.periods[k].year, bill.periods[k - 1].year - 1);
        }
      }
    });

    test('denda 1% per bulan sejak jatuh tempo 31 Agustus, maks 24 bulan', () {
      final bill = pbbBill('Kota Surabaya', '357817000101801120', now: now);
      for (final p in bill.periods) {
        final months = monthsLate(DateTime(p.year, 8, 31), now);
        expect(p.denda, (p.pokok * months / 100).round());
        expect(months, lessThanOrEqualTo(24));
      }
      // 2026: jatuh tempo 31 Agt → 15 Okt = 1 bulan penuh
      expect(monthsLate(DateTime(2026, 8, 31), now), 1);
      expect(monthsLate(DateTime(2020, 8, 31), now), 24);
      expect(monthsLate(DateTime(2026, 8, 31), DateTime(2026, 8, 1)), 0);
    });

    test('pokok wajar (kelipatan 100, 20rb–2,5jt)', () {
      for (var i = 0; i < 40; i++) {
        final bill = pbbBill('Kota Malang', (357300000000000000 + i * 104729).toString(), now: now);
        for (final p in bill.periods) {
          expect(p.pokok % 100, 0);
          expect(p.pokok, inInclusiveRange(20000, 2500000));
          expect(p.total, p.pokok + p.denda);
        }
      }
    });

    test('kode pengesahan 16 karakter alfanumerik & deterministik', () {
      final k = pbbKodePengesahan('357817000101801120', 2026);
      expect(k, matches(RegExp(r'^[0-9A-Z]{16}$')));
      expect(pbbKodePengesahan('357817000101801120', 2026), k);
    });
  });

  group('PKB e-Samsat', () {
    test('kode wilayah nopol Jawa Timur', () {
      for (final c in ['L', 'M', 'N', 'P', 'S', 'W', 'AE', 'AG']) {
        expect(validateNopol(c, '381', 'H'), isNull, reason: c);
      }
      expect(validateNopol('B', '1234', 'ABC'), msgNopolNotJatim);
      expect(validateNopol('', '381', 'H'), msgNopolFormat);
      expect(validateNopol('L', '', 'H'), msgNopolFormat);
      expect(validateNopol('L', '12345', 'H'), msgNopolFormat);
      expect(validateNopol('L', '381', 'ABCD'), msgNopolFormat);
      expect(validateNopol('l', '381', 'h'), isNull, reason: 'huruf kecil diterima');
    });

    test('NIK 16 digit, nomor mesin 6–20 alfanumerik, email sederhana', () {
      expect(validateNik('3522123456789123'), isNull);
      expect(validateNik('35221234567891'), msgNikLength);
      expect(validateEngine('ABC123456789'), isNull);
      expect(validateEngine('AB1'), msgEngineLength);
      expect(validateEmail('rama@example.com'), isNull);
      expect(validateEmail('rama@'), msgEmail);
    });

    test('kendaraan deterministik & total = jumlah rincian', () {
      final a = pkbBill('L', '381', 'H', now: now);
      final b = pkbBill('l', '381', 'h', now: now);
      expect(a.owner, b.owner);
      expect(a.nopol, 'L 381 H');
      final sum = a.pkbPokok + a.pkbDenda + a.pkbBunga + a.progresif + a.jrPokok + a.jrDenda + a.parkir + a.pnbp;
      expect(a.nominal, sum);
      expect(a.pkbPokok, greaterThan(0));
    });

    test('SWDKLLJ (JR) sesuai jenis: motor 35.000, mobil 143.000; denda hanya bila lewat masa PKB', () {
      for (var i = 0; i < 60; i++) {
        final bill = pkbBill('N', '${100 + i * 37}', 'AB', now: now);
        expect(bill.jrPokok, bill.isMotor ? 35000 : 143000);
        final late = bill.masaPkb.isBefore(now);
        expect(bill.pkbDenda > 0, late);
        expect(bill.jrDenda > 0, late);
      }
    });
  });

  group('review', () {
    test('monthsLate: bulan belum penuh tidak dihitung', () {
      expect(monthsLate(DateTime(2026, 8, 31), DateTime(2026, 9, 30)), 0);
      expect(monthsLate(DateTime(2026, 8, 31), DateTime(2026, 10, 1)), 1);
    });

    test('maskMiddle menyamarkan NIK & HP', () {
      expect(maskMiddle('3578019999990001', 4, 4), '3578********0001');
      expect(maskMiddle('081200000000', 4, 4), '0812****0000');
      expect(maskMiddle('123', 4, 4), '123');
    });

    test('tunggakan PBB bisa sampai 10 tahun (maks 11 periode), tak pernah lebih', () {
      var maxSeen = 0;
      for (var i = 0; i < 400; i++) {
        final n = pbbBill('Kota Kediri', (357100000000000000 + i * 15485863).toString(), now: DateTime(2026, 10, 15)).periods.length;
        expect(n, lessThanOrEqualTo(11));
        if (n > maxSeen) maxSeen = n;
      }
      expect(maxSeen, greaterThan(6));
    });
  });
}
