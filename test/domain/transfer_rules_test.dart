import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/data/demo_seed.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/domain/transfer_rules.dart';

void main() {
  group('biaya', () {
    test('on us gratis, off us sesuai metode', () {
      expect(TransferRules.feeFor(TransferKind.onUs, null), 0);
      expect(TransferRules.feeFor(TransferKind.offUs, TransferMethod.biFast), 2500);
      expect(TransferRules.feeFor(TransferKind.offUs, TransferMethod.online), 6500);
      expect(TransferRules.feeFor(TransferKind.offUs, TransferMethod.skn), 2900);
      expect(TransferRules.feeFor(TransferKind.offUs, TransferMethod.rtgs), 30000);
    });
  });

  group('validateAmount', () {
    test('di bawah minimal ditolak', () {
      expect(TransferRules.validateAmount(amount: 9999, balance: 1000000, kind: TransferKind.onUs), 'Minimal Rp 10.000');
    });
    test('nominal + biaya melebihi saldo ditolak', () {
      expect(
        TransferRules.validateAmount(amount: 15000000, balance: 15001000, kind: TransferKind.offUs, method: TransferMethod.biFast),
        'Saldo tidak cukup',
      );
    });
    test('melebihi limit per transaksi metode ditolak', () {
      expect(
        TransferRules.validateAmount(amount: 260000000, balance: 999999999999, kind: TransferKind.offUs, method: TransferMethod.online),
        'Melebihi limit per transaksi',
      );
    });
    test('nominal valid lolos', () {
      expect(TransferRules.validateAmount(amount: 50000, balance: 17081961, kind: TransferKind.onUs), isNull);
      expect(TransferRules.validateAmount(amount: 10000, balance: 12500, kind: TransferKind.offUs, method: TransferMethod.biFast), isNull);
    });
  });

  group('validateAccountNumber', () {
    const notFound = 'Nomor Rekening Tidak Ditemukan, Cek Kembali Nomor Rekening Anda';
    test('terlalu pendek / panjang / awalan 000 ditolak', () {
      expect(TransferRules.validateAccountNumber('123'), notFound);
      expect(TransferRules.validateAccountNumber('12345678901234567'), notFound);
      expect(TransferRules.validateAccountNumber('0001234567'), notFound);
    });
    test('10–16 digit lolos', () {
      expect(TransferRules.validateAccountNumber('1234567888'), isNull);
      expect(TransferRules.validateAccountNumber('1234567890123456'), isNull);
    });
  });

  group('resolveName', () {
    test('nomor kontak memberi nama kontak', () {
      final c = DemoSeed.contacts.first;
      expect(TransferRules.resolveName(c.number, DemoSeed.contacts), c.name);
    });
    test('nomor baru deterministik dari daftar nama fiktif', () {
      final a = TransferRules.resolveName('5566778899', DemoSeed.contacts);
      final b = TransferRules.resolveName('5566778899', DemoSeed.contacts);
      expect(a, b);
      expect(DemoSeed.fictionalNames, contains(a));
    });
  });

  group('validateSameAccount', () {
    test('tujuan = rekening sendiri di Bank Jatim ditolak', () {
      final own = DemoSeed.accounts.first;
      expect(
        TransferRules.validateSameAccount(own.number, DemoSeed.bankJatim, DemoSeed.accounts),
        'Rekening Sumber dan Tujuan tidak boleh sama',
      );
    });
    test('nomor sama di bank lain tidak dianggap sama', () {
      final own = DemoSeed.accounts.first;
      final bca = DemoSeed.banks.firstWhere((b) => b.code == 'BCA');
      expect(TransferRules.validateSameAccount(own.number, bca, DemoSeed.accounts), isNull);
    });
  });

  test('tidak ada nama pelesetan tokoh dari Figma di data seed', () {
    final names = DemoSeed.contacts.map((c) => c.name.toLowerCase()).join(' ');
    for (final bad in ['jokowow', 'biber', 'timb erlek']) {
      expect(names.contains(bad), isFalse);
    }
  });
}
