import '../data/demo_seed.dart';

/// Domain Pembelian/Pembayaran — logika murni & data fiktif deterministik
/// (nomor yang sama selalu memberi nama/tagihan yang sama). Teks pesan dari Figma.

int _hash(String s) {
  var h = 0;
  for (var i = 0; i < s.length; i++) {
    h = (h * 31 + s.codeUnitAt(i)) & 0x7fffffff;
  }
  return h;
}

String _fictionalName(String key) => DemoSeed.fictionalNames[_hash(key) % DemoSeed.fictionalNames.length];

bool _digits(String s) => RegExp(r'^[0-9]+$').hasMatch(s);

// ───────────────────────── Operator & nomor HP ─────────────────────────

enum Operator { telkomsel, indosat, xl, axis, tri, smartfren }

extension OperatorInfo on Operator {
  String get label => switch (this) {
    Operator.telkomsel => 'Telkomsel',
    Operator.indosat => 'Indosat Ooredoo',
    Operator.xl => 'XL Axiata',
    Operator.axis => 'AXIS',
    Operator.tri => 'Tri',
    Operator.smartfren => 'Smartfren',
  };
}

const _prefixes = <Operator, List<String>>{
  Operator.telkomsel: ['0811', '0812', '0813', '0821', '0822', '0823', '0851', '0852', '0853'],
  Operator.indosat: ['0814', '0815', '0816', '0855', '0856', '0857', '0858'],
  Operator.xl: ['0817', '0818', '0819', '0859', '0877', '0878'],
  Operator.axis: ['0831', '0832', '0833', '0838'],
  Operator.tri: ['0895', '0896', '0897', '0898', '0899'],
  Operator.smartfren: ['0881', '0882', '0883', '0884', '0885', '0886', '0887', '0888', '0889'],
};

Operator? detectOperator(String phone) {
  if (phone.length < 4) return null;
  final p = phone.substring(0, 4);
  for (final e in _prefixes.entries) {
    if (e.value.contains(p)) return e.key;
  }
  return null;
}

const msgPhoneLength = 'Nomor Handphone Minimal 9, Maksimal 13 Numerik';
const msgPhoneNotFound = 'Nomor Handphone Tidak Ditemukan, Cek Kembali Nomor Handphone Anda';

String? validatePhone(String phone) {
  if (!_digits(phone) || phone.length < 9 || phone.length > 13) return msgPhoneLength;
  if (detectOperator(phone) == null) return msgPhoneNotFound;
  return null;
}

// ───────────────────────── Pulsa & Paket Data ─────────────────────────

const pulsaNominals = [15000, 20000, 25000, 75000, 100000, 200000];
const pulsaAdmin = 1500;
const paketAdmin = 3000;

class DataPackage {
  const DataPackage(this.name, this.price);
  final String name;
  final int price;
}

List<DataPackage> packagesFor(Operator o) => switch (o) {
  Operator.xl => const [
    DataPackage('XTRA Combo 5GB+5GB, 30 Hari', 59000),
    DataPackage('Xtra Hotrod Spesial 5GB, 7 Hari', 35000),
    DataPackage('Xtra Hotrod 10GB, 30 Hari', 65000),
    DataPackage('XTRA Combo 10GB+10GB, 30 Hari', 89000),
    DataPackage('XTRA Combo VIP 25GB+35GB, 30 Hari', 150000),
  ],
  Operator.telkomsel => const [
    DataPackage('Internet 3GB, 7 Hari', 25000),
    DataPackage('Internet OMG! 12GB, 30 Hari', 75000),
    DataPackage('Internet 25GB, 30 Hari', 100000),
    DataPackage('Combo Sakti 40GB, 30 Hari', 150000),
  ],
  Operator.indosat => const [
    DataPackage('Freedom Internet 5GB, 30 Hari', 35000),
    DataPackage('Freedom Internet 15GB, 30 Hari', 65000),
    DataPackage('Freedom Combo 30GB, 30 Hari', 100000),
  ],
  Operator.axis => const [
    DataPackage('Bronet 4GB, 30 Hari', 30000),
    DataPackage('Bronet 12GB, 30 Hari', 60000),
    DataPackage('Bronet 24GB, 60 Hari', 95000),
  ],
  Operator.tri => const [
    DataPackage('Happy 6GB, 7 Hari', 25000),
    DataPackage('Happy 18GB, 30 Hari', 70000),
    DataPackage('AlwaysOn 30GB, 30 Hari', 100000),
  ],
  Operator.smartfren => const [
    DataPackage('Unlimited Harian 7 Hari', 30000),
    DataPackage('Unlimited Nonstop 15GB, 28 Hari', 75000),
    DataPackage('Kuota 30GB, 28 Hari', 100000),
  ],
};

/// Kode voucher fiktif untuk resi paket data / pulsa.
String voucherCode(String seed) {
  final h = _hash(seed);
  return '${1000000000 + h % 900000000}${(h ~/ 7) % 900 + 100}';
}

// ───────────────────────── PLN ─────────────────────────

const plnTokenNominals = [20000, 50000, 100000, 200000, 500000, 1000000, 5000000, 10000000, 50000000];
const plnTokenAdmin = 2500;
const plnBillAdmin = 1000;
const msgPlnShort = 'Nomor Pelanggan yang Anda Masukkan Kurang';
const msgPlnNotFound = 'ID Pelanggan Tidak Ditemukan, Cek Kembali ID Pelanggan Anda';

String? validatePlnId(String id) {
  if (!_digits(id) || id.length < 11) return msgPlnShort;
  if (id.length > 12 || id.startsWith('000')) return msgPlnNotFound;
  return null;
}

class PlnCustomer {
  const PlnCustomer(this.id, this.name, this.tariff);
  final String id;
  final String name;
  final String tariff;
}

const _tariffs = ['R1/900VA', 'R1/1300VA', 'R1/2200VA', 'R1/900VA'];

PlnCustomer plnCustomer(String id) => PlnCustomer(id, _fictionalName('pln$id'), _tariffs[_hash('t$id') % _tariffs.length]);

/// Token 20 digit fiktif, deterministik per (id, nominal, ref).
String plnToken(String id, int nominal, String ref) {
  final buf = StringBuffer();
  var h = _hash('$id|$nominal|$ref');
  for (var i = 0; i < 20; i++) {
    h = (h * 1103515245 + 12345) & 0x7fffffff;
    buf.write((h >> 8) % 10);
    if (i % 4 == 3 && i < 19) buf.write('-');
  }
  return buf.toString();
}

/// Perkiraan kWh (tarif fiktif Rp 1.352/kWh setelah PPJ), satu desimal.
double plnKwh(int nominal) => (nominal / 1352 * 10).roundToDouble() / 10;

String plnApprovalCode(String seed) {
  const hex = '0123456789ABCDEF';
  var h = _hash('ap$seed');
  final b = StringBuffer();
  for (var i = 0; i < 32; i++) {
    h = (h * 1103515245 + 12345) & 0x7fffffff;
    b.write(hex[(h >> 10) % 16]);
  }
  return b.toString();
}

class PlnBill {
  const PlnBill({required this.customer, required this.amount, required this.sheets, required this.periods, required this.standMeter});
  final PlnCustomer customer;
  final int amount;
  final int sheets;
  final List<String> periods; // mis. "09/26"
  final String standMeter;

  @override
  bool operator ==(Object other) =>
      other is PlnBill &&
      other.amount == amount &&
      other.sheets == sheets &&
      other.standMeter == standMeter &&
      other.periods.join() == periods.join();
  @override
  int get hashCode => Object.hash(amount, sheets, standMeter, periods.join());
}

PlnBill plnBill(String id, {DateTime? now}) {
  final h = _hash('bill$id');
  final sheets = h % 3 == 2 ? 2 : 1;
  final amount = (150 + h % 700) * 1000 * sheets;
  final n = now ?? DateTime.now();
  final periods = [
    for (var i = sheets; i >= 1; i--)
      () {
        final d = DateTime(n.year, n.month - i, 1);
        return '${d.month.toString().padLeft(2, '0')}/${(d.year % 100).toString().padLeft(2, '0')}';
      }(),
  ];
  final start = 10000000 + h % 80000000;
  final stand = '${start.toString().padLeft(8, '0')} - ${(start + 150 + h % 300).toString().padLeft(8, '0')}';
  return PlnBill(customer: plnCustomer(id), amount: amount, sheets: sheets, periods: periods, standMeter: stand);
}

// ───────────────────────── PDAM ─────────────────────────

const pdamRegions = [
  'PDAM Tirta Kanjuruhan Malang',
  'PDAM Kota Probolinggo',
  'Kota Surabaya',
  'Kota Mojokerto',
  'Kab. Lamongan',
  'Kab. Tuban',
  'Kab. Bangkalan',
  'Kab. Sampang',
  'Kab. Pacitan',
];
const pdamAdmin = 1000;
const msgPdamShort = 'ID Pelanggan yang Anda Masukkan Kurang';
const msgPdamNotFound = 'ID Pelanggan tidak ditemukan, cek kembali id pelanggan anda';

String? validatePdamId(String id) {
  if (!_digits(id) || id.length < 6) return msgPdamShort;
  if (id.length > 20 || id.startsWith('000')) return msgPdamNotFound;
  return null;
}

class PdamMonth {
  const PdamMonth({
    required this.period,
    required this.usageM3,
    required this.standStart,
    required this.standEnd,
    required this.k1,
    required this.k2,
    required this.k3,
    required this.denda,
    required this.usage,
  });
  final String period; // "05/2026"
  final int usageM3;
  final String standStart, standEnd;
  final int k1, k2, k3, denda, usage;
  int get total => k1 + k2 + k3 + denda + usage;
}

class PdamBill {
  const PdamBill({required this.region, required this.id, required this.name, required this.months});
  final String region, id, name;
  final List<PdamMonth> months;
  int get amount => months.fold(0, (s, m) => s + m.total);
}

PdamBill pdamBill(String region, String id, {DateTime? now}) {
  final h = _hash('pdam$region$id');
  final count = h % 4 == 0 ? 2 : 1;
  final n = now ?? DateTime.now();
  var stand = 100 + h % 800;
  final months = <PdamMonth>[];
  for (var i = count; i >= 1; i--) {
    final d = DateTime(n.year, n.month - i, 1);
    final m3 = 15 + (h ~/ (i * 7)) % 40;
    months.add(
      PdamMonth(
        period: '${d.month.toString().padLeft(2, '0')}/${d.year}',
        usageM3: m3,
        standStart: stand.toString().padLeft(8, '0'),
        standEnd: (stand + m3).toString().padLeft(8, '0'),
        k1: 0,
        k2: 0,
        k3: 0,
        denda: i > 1 ? 5000 : 0,
        usage: m3 * 2500 + 15000,
      ),
    );
    stand += m3;
  }
  return PdamBill(region: region, id: id, name: _fictionalName('pdam$id'), months: months);
}

// ───────────────────────── BPJS Kesehatan ─────────────────────────

const bpjsIuranPerPeserta = 51000;
const bpjsAdmin = 2500;
const msgBpjsInvalid = 'Nomor Virtual Account yang Anda Masukkan Salah';
const msgBpjsPaid = 'Tagihan sudah dibayar';

String? validateBpjsVa(String va) {
  if (!_digits(va) || va.length != 16 || !va.startsWith('88888')) return msgBpjsInvalid;
  if (va.endsWith('0000')) return msgBpjsPaid;
  return null;
}

class BpjsBill {
  const BpjsBill({required this.va, required this.name, required this.participants, required this.months});
  final String va, name;
  final int participants, months;
  int get perMonth => participants * bpjsIuranPerPeserta;
  int get total => perMonth * months;
}

BpjsBill bpjsBill(String va, int months) =>
    BpjsBill(va: va, name: _fictionalName('bpjs$va'), participants: 1 + _hash('p$va') % 5, months: months);

// ───────────────────────── E-Wallet ─────────────────────────

enum EWallet { ovo, gopay, dana, shopeepay, linkaja }

extension EWalletInfo on EWallet {
  String get label => switch (this) {
    EWallet.ovo => 'OVO',
    EWallet.gopay => 'GOPAY',
    EWallet.dana => 'DANA',
    EWallet.shopeepay => 'ShopeePay',
    EWallet.linkaja => 'LinkAja',
  };

  /// Gambar tile di beranda (null = belum ada aset; pakai ikon).
  String? get asset => switch (this) {
    EWallet.ovo => 'assets/images/ewallet_ovo.png',
    EWallet.gopay => 'assets/images/ewallet_gopay.png',
    EWallet.dana => 'assets/images/ewallet_dana.png',
    EWallet.shopeepay => 'assets/images/ewallet_shopeepay.png',
    EWallet.linkaja => null,
  };
}

const ewalletNominals = [50000, 100000, 150000, 200000, 500000, 1000000];
const ewalletAdmin = 1000;
const ewalletMin = 10000;
const ewalletMax = 10000000;
const msgEwalletMin = 'Minimal Rp 10.000';
const msgEwalletMax = 'Maksimal Rp 10.000.000';

String? validateEwalletAmount(int v) {
  if (v < ewalletMin) return msgEwalletMin;
  if (v > ewalletMax) return msgEwalletMax;
  return null;
}

String ewalletAccountName(EWallet w, String phone) => _fictionalName('${w.name}$phone');

// ───────────────────────── QRIS ─────────────────────────

class QrisMerchant {
  const QrisMerchant({
    required this.name,
    required this.city,
    required this.pan,
    required this.postal,
    required this.acquirer,
    required this.terminal,
  });
  final String name, city, pan, postal, acquirer, terminal;
}

/// Merchant fiktif sekitar Batu/Malang (+ contoh Figma "Apotik Farma").
const qrisMerchants = <QrisMerchant>[
  QrisMerchant(
    name: 'Kedai Kopi Lereng Arjuno',
    city: 'Kota Batu',
    pan: '936001141234567890',
    postal: '65311',
    acquirer: 'Bank Jatim',
    terminal: 'A01',
  ),
  QrisMerchant(
    name: 'Toko Oleh-Oleh Apel Manis',
    city: 'Kota Batu',
    pan: '936001142345678901',
    postal: '65314',
    acquirer: 'Bank Jatim',
    terminal: 'K02',
  ),
  QrisMerchant(
    name: 'Sate Kelinci Bu Tin',
    city: 'Kota Batu',
    pan: '936000142233445566',
    postal: '65313',
    acquirer: 'Bank BRI',
    terminal: 'T07',
  ),
  QrisMerchant(name: 'Apotik Farma', city: 'Malang', pan: '936000149929292929', postal: '65111', acquirer: 'Bank BCA', terminal: 'A01'),
  QrisMerchant(
    name: 'Bakso Kembang Arjosari',
    city: 'Malang',
    pan: '936001143344556677',
    postal: '65141',
    acquirer: 'Bank Jatim',
    terminal: 'B03',
  ),
];

QrisMerchant pickMerchant(int seed) => qrisMerchants[seed.abs() % qrisMerchants.length];

const msgQrisMin = 'Minimal Rp 1';

/// Payload QR "Bayar" (CPM) fiktif — hanya untuk tampilan demo, tidak bisa dipakai bertransaksi.
String cpmPayload(String accountNumber, int seq) =>
    'JCONNECT-DEMO|CPM|${accountNumber.substring(accountNumber.length - 4)}|$seq|TIDAK-BERLAKU';

// ───────────────────────── Tarik Tunai (Cardless) ─────────────────────────

const tarikNominals = [50000, 100000, 150000, 200000, 500000, 1000000];
const tarikMin = 50000;
const tarikMax = 3000000;
const msgTarikMultiple = 'Nominal harus kelipatan Rp 50.000';
const msgTarikMin = 'Minimal Rp 50.000';
const msgTarikMax = 'Maksimal Rp 3.000.000 per transaksi';

String? validateTarik(int v) {
  if (v < tarikMin) return msgTarikMin;
  if (v > tarikMax) return msgTarikMax;
  if (v % 50000 != 0) return msgTarikMultiple;
  return null;
}

/// Kode transaksi 6 digit fiktif.
String cardlessCode(String seed) => (100000 + _hash('cl$seed') % 900000).toString();
