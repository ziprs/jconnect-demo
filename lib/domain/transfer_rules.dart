import '../data/demo_seed.dart';
import 'models.dart';

/// Aturan transfer — logika murni, tanpa Flutter, agar mudah diuji.
class TransferRules {
  static const minAmount = 10000;
  static const msgNotFound = 'Nomor Rekening Tidak Ditemukan, Cek Kembali Nomor Rekening Anda';
  static const msgMin = 'Minimal Rp 10.000';
  static const msgBalance = 'Saldo tidak cukup';
  static const msgLimit = 'Melebihi limit per transaksi';
  static const msgSame = 'Rekening Sumber dan Tujuan tidak boleh sama';

  static int feeFor(TransferKind kind, TransferMethod? method) =>
      kind == TransferKind.onUs ? 0 : (method ?? TransferMethod.biFast).fee;

  static String? validateAccountNumber(String n) {
    final d = n.trim();
    if (!RegExp(r'^[0-9]{10,16}$').hasMatch(d)) return msgNotFound;
    if (d.startsWith('000')) return msgNotFound;
    return null;
  }

  static String? validateAmount({
    required int amount,
    required int balance,
    required TransferKind kind,
    TransferMethod? method,
  }) {
    if (amount < minAmount) return msgMin;
    if (kind == TransferKind.offUs && amount > (method ?? TransferMethod.biFast).limitPerTrx) return msgLimit;
    if (amount + feeFor(kind, method) > balance) return msgBalance;
    return null;
  }

  static String? validateSameAccount(String toNumber, Bank bank, List<Account> own) {
    if (!bank.isJatim) return null;
    return own.any((a) => a.number == toNumber.trim()) ? msgSame : null;
  }

  /// Nama penerima: kontak tersimpan dulu, selain itu nama fiktif yang selalu
  /// sama untuk nomor yang sama.
  static String resolveName(String number, List<Contact> contacts) {
    for (final c in contacts) {
      if (c.number == number) return c.name;
    }
    var h = 0;
    for (var i = 0; i < number.length; i++) {
      h = (h * 31 + number.codeUnitAt(i)) & 0x7fffffff;
    }
    return DemoSeed.fictionalNames[h % DemoSeed.fictionalNames.length];
  }
}
