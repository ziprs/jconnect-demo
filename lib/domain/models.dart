enum TransferKind { onUs, offUs }

enum TransferMethod { biFast, online, skn, rtgs }

extension TransferMethodInfo on TransferMethod {
  String get label => switch (this) {
        TransferMethod.biFast => 'BI Fast',
        TransferMethod.online => 'Online Transfer',
        TransferMethod.skn => 'SKN',
        TransferMethod.rtgs => 'RTGS',
      };

  /// Label singkat untuk resi/konfirmasi.
  String get shortLabel => switch (this) {
        TransferMethod.biFast => 'BI-Fast',
        TransferMethod.online => 'Online',
        TransferMethod.skn => 'SKN',
        TransferMethod.rtgs => 'RTGS',
      };

  int get fee => switch (this) {
        TransferMethod.biFast => 2500,
        TransferMethod.online => 6500,
        TransferMethod.skn => 2900,
        TransferMethod.rtgs => 30000,
      };

  int get limitPerTrx => switch (this) {
        TransferMethod.biFast => 250000000,
        TransferMethod.online => 250000000,
        TransferMethod.skn => 1000000000,
        TransferMethod.rtgs => 10000000000,
      };

  int get limitDaily => switch (this) {
        TransferMethod.biFast => 500000000,
        TransferMethod.online => 1000000000,
        TransferMethod.skn => 10000000000,
        TransferMethod.rtgs => 10000000000,
      };

  /// Teks keterangan persis seperti sheet Metode Transfer di Figma.
  List<String> get descLines => switch (this) {
        TransferMethod.biFast => const ['Diterima Realtime 24/7'],
        TransferMethod.online => const ['Langsung diproses dan diterima'],
        TransferMethod.skn || TransferMethod.rtgs => const [
            'Tersedia Jam 06.30 - 16.30 WIB Pada Hari Kerja',
            'Transaksi diluar waktu tersebut akan diproses pada hari kerja',
          ],
      };
}

class Account {
  const Account({
    required this.id,
    required this.product,
    required this.shortName,
    required this.number,
    required this.holder,
    required this.balance,
    required this.cardAsset,
  });

  final String id;
  final String product; // "TABUNGAN SIMPEDA GOLD"
  final String shortName; // "SIMPEDA"
  final String number;
  final String holder;
  final int balance;
  final String cardAsset;

  Account copyWith({int? balance}) => Account(
        id: id,
        product: product,
        shortName: shortName,
        number: number,
        holder: holder,
        balance: balance ?? this.balance,
        cardAsset: cardAsset,
      );
}

class Bank {
  const Bank(this.code, this.name);
  final String code;
  final String name;
  bool get isJatim => code == 'JATIM';
}

class Contact {
  const Contact({required this.id, required this.name, required this.bankCode, required this.number, this.favorite = false});
  final String id;
  final String name;
  final String bankCode;
  final String number;
  final bool favorite;

  Contact copyWith({bool? favorite}) =>
      Contact(id: id, name: name, bankCode: bankCode, number: number, favorite: favorite ?? this.favorite);
}

class Txn {
  const Txn({
    required this.id,
    required this.kind,
    required this.method,
    required this.bankName,
    required this.toName,
    required this.toNumber,
    required this.fromAccountId,
    required this.amount,
    required this.fee,
    required this.purpose,
    required this.note,
    required this.time,
    required this.refNo,
    this.status = 'Berhasil',
  });

  final String id;
  final TransferKind kind;
  final TransferMethod? method;
  final String bankName;
  final String toName;
  final String toNumber;
  final String fromAccountId;
  final int amount;
  final int fee;
  final String? purpose;
  final String note;
  final DateTime time;
  final String refNo;
  final String status;

  int get total => amount + fee;
}
