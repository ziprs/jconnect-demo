# JConnect Demo — Menu Utama, Lainnya, Pengaturan & Pajak (rancangan)

Tanggal 15 Okt 2026 · Status: keputusan user di chat (semua opsi rekomendasi) · Sumber tampilan: screenshot app JConnect
produksi dari user (Menu Utama, popup Lainnya, Pengaturan, Pajak) + Figma `J-Connect` halaman "-> Sprint 2" section PAJAK
(`57330:80244`, dibaca via Chrome view-only karena API 429).

## Keputusan user
1. **Pajak**: PBB + PKB bisa dicoba sampai resi; 9 sub-menu lain "segera hadir".
2. **Ubah menu** (Menu Utama): berfungsi — pilih s/d 8 menu Beranda; kembali ke susunan awal tiap login/reset demo.
3. **Pengaturan**: inti saja — Profil & Info Rekening (data fiktif Prita), sakelar Notifikasi/Pintasan, Bahasa IND/ENG
   (sakelar saja, teks tetap Indonesia), Keluar → Login. Item lain "segera hadir".
4. **Popup Lainnya** (navbar kanan bawah): e-Statement, Info Kurs & Suku Bunga, Lokasi, Hubungi Prita = "segera hadir";
   Pengaturan berfungsi. (Kurs/alamat cabang butuh data resmi — tidak dikarang.)

## 1. Menu Utama (tombol "Lainnya" di grid Beranda)
- Judul "Menu Utama", kanan atas tombol pil "Ubah" (mode ubah → "Simpan").
- Teks: "Sesuaikan pilihan Anda sampai dengan 8 menu yang akan tampil diberanda Anda."
- Baris menu Beranda saat ini (grid 4 kolom). Mode ubah: ikon ⊖ di menu Beranda (lepas), ⊕ di menu kategori (tambah,
  maks 8 → toast "Maksimal 8 menu"). Simpan → Beranda ikut berubah. Menu "Lainnya" selalu terakhir di Beranda.
- Pencarian "Temukan Menu" + tombol ≡ (ganti tampilan grid ↔ daftar).
- Kategori (kartu putih, grid 4 kolom, ikon warna kategori):
  Pemindahan Dana (ungu): Transfer, Cardless · Pembayaran (emas): Pajak, Pendidikan, BPJS, Multifinance, PDAM, PLN,
  Telco, TV Berlangganan, Kesehatan, Tiket Kereta, VA Lainnya · Isi Ulang (hijau): e-Wallet, Uang Elektronik ·
  Pembelian (merah marun): Pulsa, Paket Data, PLN Prabayar · Syariah (abu): Ziswaf, Emas · Gaya Hidup (biru; tambahan demo
  agar Tiket Wisata bisa dipasang lagi ke Beranda).
- Menu tanpa alur demo → "segera hadir".

## 2. Popup "Lainnya" (navbar kanan bawah)
Kartu putih melayang di atas navbar kanan: e-Statement, Info Kurs & Suku Bunga, Lokasi, Hubungi Prita, Pengaturan
(ikon garis, pemisah tipis). Tap di luar menutup.

## 3. Pengaturan
Header: foto (avatar Prita), nama, email & HP fiktif. Bagian:
- Akun: Bahasa (IND + bendera ID/UK, sakelar), Profil ›, Sinkronisasi Akun ›
- Keamanan: Ubah Password ›, Ubah MPIN ›
- Info Lainnya: Info Rekening ›, Notifikasi (sakelar on), Pintasan (sakelar off), Proxy Manajemen ›, Kategori Pengeluaran ›,
  Sanggahan Transaksi ›, Tema ›, Bantuan ›, Tanya Jawab ›, Privasi & Kebijakan ›
- Tombol "Keluar" (konfirmasi) → Login. Kaki: "Versi 1.8.0 · Demo".
- Profil: data fiktif (nama, NIK tersamar, email, HP tersamar, alamat Kota Batu). Info Rekening: daftar rekening demo.
- Sakelar & bahasa kembali default saat reset demo.

## 4. Pajak
Menu (screenshot produksi): grid PBB, PKB, PDL, Uji Kir, Retribusi Parkir, Retribusi Pasar, Retribusi Sampah,
Retribusi Pariwisata, Retribusi e-Setoran, Retribusi IMB, MPN (ikon abu 3D). "Pembayaran Terakhir" (Atur, bintang):
contoh NOP fiktif + riwayat pajak sesi ini; tap → isi otomatis.

### PBB (Figma)
Daftar Wilayah PBB (cari + daftar kab/kota Jatim) → form PBB: Rekening Sumber, No Objek Pajak (NOP 18 digit) → Lanjut →
"Silahkan pilih periode pajak yang akan anda bayar": periode (tahun berjalan + tunggakan s/d 10 tahun) bercentang, bisa
dibuka: Pokok Pajak, Denda, Total Pajak → Konfirmasi (Rekening Sumber, Nominal, Jenis Transaksi PBB, Waktu, No Objek Pajak,
Nama, Kelurahan, Wilayah, Jumlah Tunggakan, Tahun Pajak, Periode Bayar, Rincian Tagihan per periode, Biaya Admin Rp 3.500,
Total Bayar) → MPIN → Resi "Pembayaran PBB" (+ Kode Pengesahan). Data tagihan fiktif & deterministik per NOP.

### PKB (Figma)
Daftar PKB: e-Samsat Jatim, SIGNAL (segera) → e-Samsat Jatim: Input Nomor Polisi, Pembaharuan Status (segera) →
form: Sumber Rekening, NOPOL A/B/C (mis. L 381 H), Nomor Mesin, NIK (16), Nomor HP, Email, kotak "Petunjuk pembayaran"
→ Konfirmasi (NIK, HP, Email; Identitas Kendaraan: No Polisi, Nama Pemilik, Nomor Mesin, Jenis, Merk, Warna, Type, Tahun
Pembuatan, Tanggal Masa PKB; Rincian Pembayaran: PKB Pokok, PKB Denda, PKB Bunga, Progresif, JR Pokok, JR Denda, Parkir
Pokok, PNBP, Biaya Admin Rp 1.000; Total) → MPIN → Resi "Pembayaran PKB", subjudul "<pemilik> - E Samsat Jatim".
Kaki resi: "Struk ini adalah bukti pembayaran yang sah. Untuk keluhan dan info lebih lanjut hubungi Call Center Bank Jatim
14044" + "Terima kasih sudah menggunakan mobile banking Bank Jatim". Angka rincian fiktif tapi konsisten (total = jumlah).

## Teknis
Pakai alur BillDraft yang ada (konfirmasi generik `/bill/confirm`, `/bill/mpin`, resi). Domain murni `lib/domain/tax.dart`
+ test. Menu Beranda & pengaturan disimpan di `DemoStore` (ikut `reset`). Uji: unit + widget; cek visual di emulator rilis.
