import '../domain/models.dart';

/// Data awal demo. SEMUA FIKTIF. Nama pelesetan tokoh di Figma sengaja diganti.
class DemoSeed {
  static const customerName = 'Prita Maharani';

  /// Saldo awal tiap rekening — dikembalikan setiap login agar demo bisa dicoba tanpa batas.
  static const initialBalance = 1000000000;
  static const username = 'prita.maharani';

  static const accounts = <Account>[
    Account(
      id: 'simpeda',
      product: 'TABUNGAN SIMPEDA GOLD',
      shortName: 'SIMPEDA',
      number: '0123567891',
      holder: customerName,
      balance: initialBalance,
      cardAsset: 'assets/images/card_simpeda_gold.png',
    ),
    Account(
      id: 'siklus',
      product: 'TABUNGAN SIKLUS',
      shortName: 'SIKLUS',
      number: '0322078200',
      holder: customerName,
      balance: initialBalance,
      cardAsset: 'assets/images/card_siklus.png',
    ),
  ];

  static const bankJatim = Bank('JATIM', 'Bank Jatim');

  static const banks = <Bank>[
    bankJatim,
    Bank('BCA', 'Bank BCA'),
    Bank('BJB', 'Bank BJB'),
    Bank('MANDIRI', 'Bank Mandiri'),
    Bank('BRI', 'Bank BRI'),
    Bank('BNI', 'Bank BNI'),
    Bank('BSI', 'Bank Syariah Indonesia'),
    Bank('CIMB', 'Bank CIMB Niaga'),
    Bank('AMAR', 'Amar Bank'),
    Bank('MEGA', 'Bank Mega'),
  ];

  static List<Bank> get otherBanks => banks.where((b) => !b.isJatim).toList();

  static Bank bankByName(String name) => banks.firstWhere((b) => b.name == name, orElse: () => bankJatim);

  static Bank bankByCode(String code) => banks.firstWhere((b) => b.code == code, orElse: () => bankJatim);

  static const contacts = <Contact>[
    Contact(id: 'c1', name: 'Muhammad Nukman', bankCode: 'JATIM', number: '1234567888', favorite: true),
    Contact(id: 'c2', name: 'Rina Kartika', bankCode: 'JATIM', number: '0012345678', favorite: true),
    Contact(id: 'c3', name: 'Andi Pratama', bankCode: 'JATIM', number: '0092345678'),
    Contact(id: 'c4', name: 'Bagus Santoso', bankCode: 'BCA', number: '2121223434'),
    Contact(id: 'c5', name: 'Sri Wahyuningsih', bankCode: 'MANDIRI', number: '1410012345678'),
  ];

  static const fictionalNames = <String>[
    'Rizky Ramadhan',
    'Nur Aisyah Putri',
    'Dimas Saputra',
    'Fitri Handayani',
    'Yoga Prasetyo',
    'Wulan Sari',
    'Lestari Wulandari',
    'Arif Setiawan',
    'Maya Anggraini',
    'Fajar Nugroho',
    'Indah Permatasari',
    'Teguh Wibowo',
    'Ayu Kusumawati',
    'Reza Firmansyah',
    'Novi Rahmawati',
    'Bayu Aditya',
    'Citra Ramadhani',
    'Eko Purnomo',
    'Putri Ayuningtyas',
    'Galih Pamungkas',
  ];

  static const purposes = <String>['Investasi', 'Pemindahan Dana', 'Pembelian', 'Lainnya'];

  /// Seperti Figma: kartu kedua (SIKLUS) tampil dengan saldo tersembunyi.
  static const initiallyHiddenBalances = {'siklus'};

  static const poinUndian = 210;
  static const poinHadiah = 500;
}
