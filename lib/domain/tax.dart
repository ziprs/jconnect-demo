import '../data/demo_seed.dart';

/// Domain Pajak (PBB & PKB e-Samsat Jatim) — logika murni, data fiktif deterministik
/// (nomor yang sama selalu memberi tagihan yang sama). Alur & label dari Figma "-> Sprint 2" section PAJAK.

int _hash(String s) {
  var h = 0;
  for (var i = 0; i < s.length; i++) {
    h = (h * 31 + s.codeUnitAt(i)) & 0x7fffffff;
  }
  return h;
}

int _round100(num v) => (v / 100).round() * 100;

/// Samarkan bagian tengah (mis. NIK/HP di resi): `3578********0001`.
String maskMiddle(String s, int head, int tail) =>
    s.length <= head + tail ? s : '${s.substring(0, head)}${'*' * (s.length - head - tail)}${s.substring(s.length - tail)}';

/// Bulan penuh yang lewat sejak [due] (0 bila belum lewat), maks 24 (denda UU HKPD: 1%/bulan, maks 24 bulan).
int monthsLate(DateTime due, DateTime now) {
  if (!now.isAfter(due)) return 0;
  var m = (now.year - due.year) * 12 + now.month - due.month;
  if (now.day < due.day) m -= 1;
  return m.clamp(0, 24);
}

// ───────────────────────── PBB ─────────────────────────

const pbbAdmin = 3500;
const msgNopLength = 'NOP harus 18 digit angka';
const msgNopNotFound = 'Nomor Objek Pajak Tidak Ditemukan, Cek Kembali NOP Anda';

/// 38 kabupaten/kota di Jawa Timur.
const pbbRegions = <String>[
  'Kota Surabaya',
  'Kota Malang',
  'Kota Batu',
  'Kota Kediri',
  'Kota Blitar',
  'Kota Madiun',
  'Kota Mojokerto',
  'Kota Pasuruan',
  'Kota Probolinggo',
  'Kab. Bangkalan',
  'Kab. Banyuwangi',
  'Kab. Blitar',
  'Kab. Bojonegoro',
  'Kab. Bondowoso',
  'Kab. Gresik',
  'Kab. Jember',
  'Kab. Jombang',
  'Kab. Kediri',
  'Kab. Lamongan',
  'Kab. Lumajang',
  'Kab. Madiun',
  'Kab. Magetan',
  'Kab. Malang',
  'Kab. Mojokerto',
  'Kab. Nganjuk',
  'Kab. Ngawi',
  'Kab. Pacitan',
  'Kab. Pamekasan',
  'Kab. Pasuruan',
  'Kab. Ponorogo',
  'Kab. Probolinggo',
  'Kab. Sampang',
  'Kab. Sidoarjo',
  'Kab. Situbondo',
  'Kab. Sumenep',
  'Kab. Trenggalek',
  'Kab. Tuban',
  'Kab. Tulungagung',
];

/// Contoh "Pembayaran Terakhir" di menu Pajak (NOP fiktif).
const pajakContohTerakhir = <(String, String)>[
  ('Kota Surabaya', '357817000100100010'),
  ('Kota Batu', '357901000200200020'),
  ('Kota Malang', '357302000300300030'),
];

const _kelurahan = <String>[
  'Kauman',
  'Kepatihan',
  'Sukorejo',
  'Kebonsari',
  'Tegalsari',
  'Kertosari',
  'Sumberejo',
  'Wonorejo',
  'Kedungdoro',
  'Sidomulyo',
];

String? validateNop(String nop) {
  if (!RegExp(r'^[0-9]{18}$').hasMatch(nop)) return msgNopLength;
  if (nop.startsWith('000')) return msgNopNotFound;
  return null;
}

class PbbPeriod {
  const PbbPeriod(this.year, this.pokok, this.denda);
  final int year;
  final int pokok;
  final int denda;
  int get total => pokok + denda;
}

class PbbBill {
  const PbbBill({required this.name, required this.kelurahan, required this.periods});
  final String name;
  final String kelurahan;

  /// Belum dibayar: tahun berjalan dulu, lalu tunggakan menurun.
  final List<PbbPeriod> periods;
}

PbbBill pbbBill(String region, String nop, {required DateTime now}) {
  final h = _hash(nop);
  // separuh NOP hanya tahun berjalan, sisanya punya tunggakan 1–10 tahun
  final count = h.isEven ? 1 : 2 + (h >> 3) % 10; // tahun berjalan + tunggakan s/d 10 tahun
  final base = ((h >> 4) % 400 + 30) * 1000;
  final periods = <PbbPeriod>[
    for (var k = 0; k < count; k++)
      () {
        final year = now.year - k;
        final pokok = _round100(base * (1 - 0.04 * k)).clamp(20000, 2500000);
        final denda = (pokok * monthsLate(DateTime(year, 8, 31), now) / 100).round();
        return PbbPeriod(year, pokok, denda);
      }(),
  ];
  return PbbBill(
    name: DemoSeed.fictionalNames[_hash('pbb$nop') % DemoSeed.fictionalNames.length],
    kelurahan: _kelurahan[(h >> 9) % _kelurahan.length],
    periods: periods,
  );
}

const _alnum = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Kode Pengesahan (NTPD) fiktif 16 karakter.
String pbbKodePengesahan(String nop, int year) {
  var h = _hash('ntpd$nop$year');
  final b = StringBuffer();
  for (var i = 0; i < 16; i++) {
    b.write(_alnum[h % 36]);
    h = (h * 1103515245 + 12345) & 0x7fffffff;
  }
  return b.toString();
}

// ───────────────────────── PKB (e-Samsat Jatim) ─────────────────────────

const pkbAdmin = 1000;
const msgNopolFormat = 'Format Nomor Polisi tidak sesuai';
const msgNopolNotJatim = 'Nomor Polisi bukan kendaraan wilayah Jawa Timur';
const msgNikLength = 'NIK harus 16 digit angka';
const msgEngineLength = 'Nomor Mesin harus 6–20 huruf/angka';
const msgEmail = 'Format email tidak sesuai';

/// Kode wilayah pelat nomor Jawa Timur.
const jatimPlateCodes = {'L', 'M', 'N', 'P', 'S', 'W', 'AE', 'AG'};

String? validateNopol(String a, String b, String c) {
  final A = a.trim().toUpperCase(), B = b.trim(), C = c.trim().toUpperCase();
  if (!RegExp(r'^[A-Z]{1,2}$').hasMatch(A) || !RegExp(r'^[0-9]{1,4}$').hasMatch(B) || !RegExp(r'^[A-Z]{0,3}$').hasMatch(C)) {
    return msgNopolFormat;
  }
  if (!jatimPlateCodes.contains(A)) return msgNopolNotJatim;
  return null;
}

String? validateNik(String nik) => RegExp(r'^[0-9]{16}$').hasMatch(nik) ? null : msgNikLength;

String? validateEngine(String s) => RegExp(r'^[A-Za-z0-9]{6,20}$').hasMatch(s) ? null : msgEngineLength;

String? validateEmail(String s) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s) ? null : msgEmail;

class PkbBill {
  const PkbBill({
    required this.nopol,
    required this.owner,
    required this.isMotor,
    required this.merk,
    required this.type,
    required this.warna,
    required this.tahun,
    required this.masaPkb,
    required this.pkbPokok,
    required this.pkbDenda,
    required this.jrPokok,
    required this.jrDenda,
  });

  final String nopol;
  final String owner;
  final bool isMotor;
  final String merk;
  final String type;
  final String warna;
  final int tahun;

  /// Tanggal masa (jatuh tempo) PKB.
  final DateTime masaPkb;
  final int pkbPokok;
  final int pkbDenda;
  final int jrPokok;
  final int jrDenda;

  int get pkbBunga => 0;
  int get progresif => 0;
  int get parkir => 0;
  int get pnbp => 0;
  String get jenis => isMotor ? 'Sepeda Motor' : 'Mobil Penumpang';
  int get nominal => pkbPokok + pkbDenda + pkbBunga + progresif + jrPokok + jrDenda + parkir + pnbp;
}

const _motor = <(String, String)>[
  ('Honda', 'Vario 125'),
  ('Honda', 'Beat'),
  ('Yamaha', 'NMAX 155'),
  ('Yamaha', 'Aerox 155'),
  ('Suzuki', 'Nex II'),
];
const _mobil = <(String, String)>[
  ('Toyota', 'Avanza 1.3 G'),
  ('Daihatsu', 'Xenia 1.3 R'),
  ('Honda', 'Brio Satya E'),
  ('Suzuki', 'Ertiga GL'),
];
const _warna = <String>['Hitam', 'Putih', 'Merah', 'Biru', 'Abu-abu', 'Silver'];

PkbBill pkbBill(String a, String b, String c, {required DateTime now}) {
  final nopol = [a.trim().toUpperCase(), b.trim(), c.trim().toUpperCase()].where((s) => s.isNotEmpty).join(' ');
  final h = _hash(nopol);
  final isMotor = h % 3 != 0;
  final (merk, type) = isMotor ? _motor[(h >> 2) % _motor.length] : _mobil[(h >> 2) % _mobil.length];
  final masa = DateTime(now.year, (h >> 5) % 12 + 1, (h >> 9) % 28 + 1);
  final late = masa.isBefore(now);
  final pokok = isMotor ? 120000 + (h >> 3) % 331 * 1000 : 1500000 + (h >> 3) % 201 * 10000;
  final m = monthsLate(masa, now);
  return PkbBill(
    nopol: nopol,
    owner: DemoSeed.fictionalNames[_hash('pkb$nopol') % DemoSeed.fictionalNames.length],
    isMotor: isMotor,
    merk: merk,
    type: type,
    warna: _warna[(h >> 7) % _warna.length],
    tahun: 2012 + (h >> 11) % 13,
    masaPkb: masa,
    pkbPokok: pokok,
    // lewat masa PKB: denda 1%/bulan (bagian bulan dihitung satu bulan), maks 24 bulan
    pkbDenda: late ? _round100(pokok * (m + 1).clamp(1, 24) / 100) : 0,
    jrPokok: isMotor ? 35000 : 143000,
    jrDenda: late ? (isMotor ? 32000 : 100000) : 0,
  );
}
