# JConnect Demo (Edukasi) — Konsep & Desain v1

Tanggal: 13 Okt 2026 · Status: **draf, menunggu review user**
Sumber desain: Figma `J-Connect` (key `<FIGMA_FILE_KEY>`), halaman **"-> Sprint 1"** (versi terbaru):
section DASHBOARD `53111:97093`, TRANSFER `55029:51061` (On Us `55029:55017`, BI-Fast `55029:51208`, Online `55029:53252`).
Ekspor PNG 2× ada di `figma/frames/`, lembar ringkas di `figma/sheets/`.

## 1. Tujuan & konteks

Divisi Dana Jasa Bank Jatim bekerja sama dengan Jatim Park dan mendapat stage untuk edukasi layanan perbankan.
Aplikasi ini adalah **tiruan JConnect Mobile untuk demo**. Pengunjung mencobanya di **HP milik bank** yang ada di stage
(bukan HP pengunjung, dan tidak lewat Play Store/App Store).

**Ukuran keberhasilan**
- Pengunjung awam bisa menyelesaikan satu transfer sendiri dalam < 1 menit tanpa dibantu dan tanpa macet.
- Terasa seperti aplikasi asli: tampilan setia ke Figma, motion halus (60 fps; 120 fps bila layar mendukung) di HP Android kelas menengah.
- Petugas bisa mengembalikan aplikasi ke kondisi awal untuk pengunjung berikutnya dalam 1 gerakan.

**Keputusan user (13 Okt)**
Flutter · skenario A (perangkat milik bank) · **HP saja** (tanpa layout tablet) · beranda lengkap, menu selain Transfer
→ "Fitur sedang dikembangkan" · v1 = Transfer **On Us** + **Off Us** dengan 4 metode (BI-FAST, Online, SKN, RTGS) ·
tema hijau default, merah & kuning emas menyusul (arsitektur tema siap ditukar) · pendekatan A (semua layar widget
Flutter + aset dari Figma) · daftar layar & katalog motion disetujui.

## 2. Batasan keamanan & etika (wajib)

- **Tanpa server, tanpa internet, tanpa koneksi ke core banking.** Semua data lokal dan fiktif.
- Nama aplikasi di HP: **"JConnect Demo"**. Ikon launcher diberi pita "DEMO". Label kecil **MODE DEMO** selalu tampil di atas layar.
  Tujuannya agar aplikasi ini tidak bisa disangka atau dipakai sebagai aplikasi asli.
- Tidak ada input data pribadi asli pengunjung. Login sudah terisi otomatis dan MPIN apa pun diterima.
- Nama di Figma yang memelesetkan tokoh nyata ("Jokowow", "Justin Biber", "Justin Timb Erlek") **diganti nama fiktif netral**.
  Nama bank lain (BCA, BJB, Mandiri, dll.) tetap dipakai, seperti di aplikasi asli.

## 3. Daftar layar v1

| # | Layar | Sumber Figma | Catatan |
|---|---|---|---|
| 1 | Splash | — (logo dari Figma) | Intro motion logo |
| 2 | Login dummy | section LOGIN | Username/password terisi, tinggal tekan Masuk |
| 3 | Beranda | `home new2` | Lengkap: sapaan, Poin Undian/Hadiah, 8 menu, Jenis Tabungan, Isi Ulang E-Wallet, Pinjaman, Deposito, Promo, menu bawah (Beranda · Soft Token · QRIS · Favorit · Lainnya) |
| 4 | Sheet "Fitur sedang dikembangkan" | — | Untuk SEMUA elemen yang bisa disentuh selain alur Transfer & Transaksi Terakhir |
| 5 | Transfer — Favorit / Daftar Transfer | `Transfer Favorit*`, `Transfer Faforit`, `Daftar Transfer*` | Tab Favorit & Daftar Transfer; tombol "Transfer ke Tujuan Baru"; pencarian berjalan. Layar "Atur" (ubah/hapus) → sheet "sedang dikembangkan" |
| 6 | Transfer Ke | `Transfer Antar Bank Jatim1..5`, `Transfer AntarBankLain1..6` | Rekening/Proxy (Proxy & Pindai QR → "sedang dikembangkan") · Antar Bank Jatim / Antar Bank Lain · Nama Bank (off us) · No Rekening · Rekening Sumber |
| 7 | Daftar Bank (off us) | `List bank` | Daftar + pencarian |
| 8 | Sheet Pilih Rekening Sumber | `Rekening Sumber` | 2 rekening (lihat §5) |
| 9 | Sheet Rekening Tujuan | `Frame 26088206/26088202` | Inisial, nama penerima, bank + nomor, "Pastikan nama penerima transfer benar" |
| 10 | Nominal | `Transfer AntarBank Jatim6/7`, `Lain7..10` | Off us: Metode Transfer + Tujuan Transaksi; nominal; berita |
| 11 | Sheet Metode Transfer | `Frame 26088069` | 4 metode, biaya & limit (nilai dari Figma) |
| 12 | Sheet Tujuan Transaksi | `Frame 26088075` | Investasi · Pemindahan Dana · Pembelian · Lainnya |
| 13 | Konfirmasi | `Konfirmasi AntarBank Jatim/Lain` | Off us menampilkan Biaya Admin & Total |
| 14 | MPIN | `MPIN` | 6 digit, apa pun diterima |
| 15 | Resi | `Resi ONUS`, `Resi Antar Bank lain` | Selalu **Berhasil** · Tambah ke Favorit · Simpan & Bagikan (hanya animasi + toast "Disimpan (demo)") |
| 16 | Transaksi Terakhir | `Transaksi terakhir*`, `Transfer` | Tab Semua/Pembelian/Pembayaran/Transfer; transfer baru muncul paling atas |
| 17 | Pop-up error edukatif | `pop-up` | Rekening tidak ditemukan · rekening sumber = tujuan · nominal < minimal · saldo tidak cukup · melebihi limit metode |

## 4. Motion (disetujui 13 Okt)

Prinsip: motion menjelaskan alur. Durasi 200–600 ms. Setiap tombol mengecil sedikit saat disentuh dan memberi getaran halus (haptic).

| Momen | Motion |
|---|---|
| Splash | Logo JConnect terbentuk dengan sapuan diagonal hijau → header melebar menjadi header Login |
| Masuk Beranda | Header melengkung bertransisi mulus; ikon menu muncul berurutan dengan efek pegas; saldo bergulir naik (odometer) |
| Kartu tabungan | Carousel paralaks; kartu sedikit miring mengikuti kemiringan HP (sensor); kilau pada kartu GOLD |
| Mata saldo | Saldo dari blur menjadi jelas |
| Menu belum tersedia | Sheet naik dengan ilustrasi "sedang dibangun" yang bergerak; tutup dengan geser |
| Buka Transfer | Ikon Transfer membesar menjadi halaman Transfer (container transform) |
| Pilih bank/metode | Daftar muncul berurutan; centang teranimasi; biaya berganti dengan geser |
| Ketik nominal | Angka masuk bergulir; format Rupiah otomatis; tombol cepat Rp50rb / Rp100rb / Rp250rb / Rp500rb |
| MPIN | Titik terisi memantul → gembok terbuka → loading singkat (±1 dtk) |
| Resi | Struk keluar seperti dicetak; centang tergambar; konfeti hijau-emas; nominal bergulir; bunyi "ting" + getar sukses |
| Kembali ke Beranda | Saldo bergulir turun ke nilai baru; transaksi baru menyala sebentar di Transaksi Terakhir |
| Ganti tema (menyusul) | Warna menyebar melingkar dari titik sentuh |

## 5. Data demo (fiktif, lokal)

- **Nasabah:** Prita Maharani (dari header Figma).
- **Rekening sumber:** Tabungan SIMPEDA GOLD `1235 6789 1`, saldo Rp17.081.961 · Tabungan SIKLUS `0322 0782 00`, saldo Rp15.000.000.
- **Poin:** Undian 210 · Hadiah 500.
- **Favorit & Daftar Transfer:** ±5 kontak fiktif netral (sebagian Bank Jatim, sebagian bank lain), 2 di antaranya favorit.
- **Pencarian rekening tujuan:**
  - Nomor yang ada di daftar kontak → nama kontak.
  - Nomor baru dengan 10–16 digit → nama fiktif deterministik dari daftar nama (nomor yang sama selalu memberi nama yang sama).
  - Kurang dari 10 digit, atau nomor yang diawali `000` → pop-up "Nomor Rekening Tidak Ditemukan" (edukatif).
- **Bank tujuan (off us):** daftar dari Figma (BCA, BJB, Mandiri, Amar Bank, BNI Syariah, Bank Mega) ditambah bank besar lain (BRI, BNI, BSI, CIMB Niaga).
- **Metode off us:** BI-FAST (Rp2.500) · Online (Rp6.500) · SKN (Rp2.900) · RTGS (Rp30.000). Limit dan keterangan disalin dari Figma `Frame 26088069`. **On us gratis.**
- **Minimal nominal:** Rp10.000 (Figma). Saldo berkurang sebesar nominal + biaya. Data mutasi tersimpan di memori dan hilang saat reset.

## 6. Arsitektur teknis

```
jconnect-demo/
  lib/
    main.dart, app.dart          # MaterialApp + go_router + tema aktif
    theme/                       # AppPalette (token warna) + 3 varian: hijau (v1), merah, emas (stub)
    data/demo_seed.dart          # data awal (§5), konstan
    state/demo_store.dart        # ChangeNotifier: saldo, mutasi, favorit, pengaturan; reset()
    domain/transfer_rules.dart   # logika murni: validasi, biaya, limit, resolusi nama penerima
    features/
      splash/ login/ home/ coming_soon/ history/
      transfer/                  # layar 5–15, satu file per layar
      staff/                     # panel petugas
    motion/                      # widget motion reusable: Pressable, Odometer, Confetti,
                                 # ReceiptPrint, LockUnlock, StaggerIn, TiltCard
  assets/ (ikon SVG, gambar kartu, ilustrasi, logo — diekspor dari Figma; font Plus Jakarta Sans)
  test/  (unit: transfer_rules, demo_store · widget: alur on us & off us end-to-end)
```

- **Paket:** `go_router` (navigasi), `provider` (ChangeNotifier), `flutter_animate`, `animations` (container transform),
  `flutter_svg`, `sensors_plus` (kemiringan kartu), `audioplayers` (bunyi), `google_fonts` atau font lokal (offline → **font lokal**).
- **Tema:** semua warna lewat token `AppPalette` (primer `#289672`, teks `#2F2F32`/`#444444`, latar `#FAFCFF`, merah error `#B11016`,
  emas `#D3AD25`). Tidak ada warna yang di-hardcode di layar. Varian merah/emas cukup mengisi token baru.
- **Ukuran:** layout acuan 375 pt (Figma), diskalakan proporsional; hanya potret; HP saja.
- **Offline penuh:** tanpa izin internet di manifest Android (kecuali yang dibutuhkan mode debug).

### Panel petugas (tersembunyi)
- Cara buka: **tekan lama logo JConnect di Beranda selama 3 detik** → masukkan PIN petugas (default `2468`, bisa diganti di kode).
- Isi panel: **Reset demo** (saldo, mutasi, dan favorit kembali ke awal; kembali ke Splash) · suara on/off · pilihan tema
  (hanya Hijau aktif di v1) · **reset otomatis bila tidak disentuh N detik** (default 90 dtk, bisa dimatikan).

### Mode kios
Didokumentasikan di README, tanpa kode: Android **Screen Pinning**, iOS **Guided Access**.

## 7. Penanganan error
Semua error berupa pop-up gaya Figma (ikon merah + pesan + tombol OK); aplikasi tidak pernah crash ke layar kosong.
Ada `ErrorWidget.builder` khusus untuk build rilis: bila terjadi error tak terduga, tampil tombol "Kembali ke Beranda".

## 8. Pengujian
- **Unit:** `transfer_rules` (biaya per metode, minimal, limit, saldo kurang, sumber = tujuan, resolusi nama deterministik) dan
  `demo_store` (saldo berkurang benar, mutasi bertambah, reset mengembalikan seed).
- **Widget:** alur lengkap on us dan off us dari Beranda sampai Resi, lalu saldo di Beranda berubah.
- **Manual / visual:** di emulator Android dan simulator iOS 27; dibandingkan berdampingan dengan PNG Figma per layar.
- **Performa:** `flutter run --profile` + performance overlay; tidak ada frame > 16 ms di animasi utama.
- **Review kode:** subagen reviewer Fable 5.1 sebelum serah terima.

## 9. Build & distribusi
- **Android:** APK rilis (sideload ke HP demo).
- **iOS:** dari Xcode 27 ke iPhone demo. Dengan Apple ID gratis, sertifikat **kedaluwarsa tiap 7 hari** (harus dipasang ulang).
  Dengan akun Apple Developer ($99/th, pribadi atau Bank Jatim) masa berlakunya 1 tahun dan bisa lewat TestFlight.

## 10. Di luar cakupan v1
QRIS, Pembelian/Pembayaran, Gaya Hidup, Tarik Tunai, Proxy, Pindai QR, Atur Daftar Transfer, Soft Token, layout tablet,
tema merah & emas (hanya struktur token), resi Gagal/Dalam Proses.

## 11. Pertanyaan terbuka (tidak menghalangi mulai)
1. Biaya dan limit transfer di Figma bisa saja berbeda dari tarif resmi terkini. Perlu dicek ke Divisi Dana Jasa sebelum acara, karena pengunjung bisa menganggapnya angka resmi.
2. Tanggal acara dan jumlah serta jenis HP demo (Android/iPhone).
3. Akun Apple Developer yang dipakai untuk iPhone demo.
