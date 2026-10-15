# Catatan Figma — Pembelian/Pembayaran (dibaca via Chrome, 14 Okt 2026)

API Figma terkena 429 (±18 Okt), jadi layar dibaca dari kanvas Figma di Chrome (view-only).
Halaman: "-> BIller PDAM, Pulsa, PLN - Sprint 2" (PULSA `57348:185468`, PDAM `57348:188037`, PLN `57348:191820`),
"-> Sprint 2" (BPJS `57330:98269`, EWALLET `57330:100297`, PAKET DATA `57330:103916`).

## Pola umum (semua biller)
Form (Rekening Sumber + ID/nomor) → pilih produk / inquiry → **Konfirmasi** (kartu Rekening Sumber, Nominal besar,
Jenis Transaksi, Waktu, detail biller, Biaya Admin, Total/Total Bayar, tombol Konfirmasi) → **MPIN** → **Resi**
(bankjatim, centang, "Berhasil", "Pembelian X"/"Pembayaran X", subjudul nomor – provider, Detail Transaksi
Waktu/No Ref, detail biller, Rekening Sumber ********67, Nama, Total, catatan kaki, Tambahkan ke Favorit, Simpan, Bagikan).
Ada daftar "Pembelian Terakhir"/"Bayar Lagi" (Atur + bintang).

## Pulsa
- Form: Rekening Sumber, Nomor Handphone (+ ikon kontak), hint "Minimal 9 , Maksimal 13 Numerik"; logo operator muncul di dalam field.
- Grid nominal 3 kolom: 15.000 · 20.000 · 25.000 · 75.000 · 100.000 · 200.000 (terpilih = garis hijau).
- Bar bawah: "Nominal Bayar Rp 26.500 / Biaya admin Rp 1.500" + Lanjut.
- Konfirmasi: Nominal, Jenis Transaksi "Pulsa", Waktu, Provider, Nomor Handphone, Total.
- Resi: "Pembelian Pulsa", "087889172727 – XL Axiata"; Provider, Nomor Handphone, Nomor Seri, Nominal;
  kaki: "Transaksi sudah termasuk PPN / Pulsa akan bertambah otomatis / Untuk Keluhan Hubungi Call Center Bank Jatim 14044".

## Paket Data
- Daftar paket (baris: nama paket kiri, harga hijau kanan), mis. "XTRA Combo 5GB+5GB, 30 Hari Rp 59.000",
  "Xtra Hotrod Spesial 5GB, 7 Hari Rp 35.000", "XTRA Combo VIP 25GB+35GB … Rp 150.000". Bar bawah Nominal + Lanjut.
- Konfirmasi: Jenis Transaksi "Paket Data", Provider, Nomor Handphone, Nama Paket, Kode Voucher, Biaya Admin Rp 3.000.

## PLN
- Menu "PLN Prabayar": cari, ubin Prabayar / Manual Advice, "Bayar Lagi".
- Prabayar: ID Pelanggan/No Meter (11/12 numerik); grid 20.000 · 50.000 · 100.000 · 200.000 · 500.000 · 1.000.000 ·
  5.000.000 · 10.000.000 · 50.000.000; Konfirmasi: No Meter, Nama, Tarif/Daya (R1/900VA), Biaya Admin Rp 2.500.
- Resi "Pembelian PLN" ("Rama – PLN Prabayar"): ID Pelanggan, No Meter, Kode Pengesahan PLN, Nama, Tarif/Daya,
  Jumlah KWH, **Stroom/Token 1234-1234-4956-0495-0596**, Nominal, Biaya Admin; kaki "Rincian tagihan ini dapat diakses
  di www.pln.co.id / Informasi Hubungi Contact Center : 123 / Atau Hubungi PLN Terdekat".
- Pascabayar: hanya ID Pelanggan → Konfirmasi: Jenis Transaksi "PLN Pascabayar", ID Pelanggan, Nama, Tarif/Daya,
  Rp Tag PLN, Total Lembar Tagihan, BL/TH, Stand Meter, Biaya Admin Rp 1.000, Total Bayar.
- Pop-up: "ID Pelanggan Tidak Ditemukan, Cek Kembali ID Pelanggan Anda", "Nomor Pelanggan yang Anda Masukkan Kurang", "Koneksi Terputus".

## PDAM
- Menu: Pilih Wilayah + "Pembayaran terakhir". Daftar Wilayah PDAM (cari "Temukan PDAM"): PDAM Tirta Kanjuruhan Malang,
  PDAM Kota Probolinggo, Kota Surabaya, Kota Mojokerto, Kab. Lamongan, Kab. Tuban, Kab. Bangkalan, Kab. Sampang, Kab. Pacitan.
- Form: Rekening Sumber, Pilih Wilayah, ID Pelanggan (0–20 numerik).
- Konfirmasi: Jenis Transaksi "PDAM", ID Pelanggan, Nama, Wilayah, Jumlah tagihan (n Bulan), kotak abu "Rincian Tagihan":
  Periode, Pemakaian (m3), Stand Awal, Stand Akhir, Tagihan TUSBUNG (K1), Tagihan Pasang Baru (K2), Tagihan PMI/PEMDA (K3), Denda, Tagihan;
  Biaya Admin Rp 1.000; Total.
- Pop-up: "ID Pelanggan tidak terdaftar pada area", "ID Pelanggan yang Anda Masukkan Kurang", "ID Pelanggan tidak ditemukan, cek kembali id pelanggan anda".

## BPJS
- Menu BPJS: ubin Kesehatan / Ketenagakerjaan, "Bayar Lagi".
- Form: Rekening Sumber, No Virtual Account, Jumlah Bulan (Periode) dropdown 01–12.
- Konfirmasi: Jenis Transaksi "BPJS Kesehatan", No Virtual Account, Nama, Jumlah Bulan (Periode), Total Peserta,
  Jumlah Iuran Bulan Ini (Rp 153.000 utk 3 peserta), Total Jumlah Iuran, Biaya Admin Rp 2.500, Total Bayar.
- Pop-up: "Nomor Virtual Account yang Anda Masukkan Salah", "Tagihan sudah dibayar". Resi juga punya varian Dalam Proses & Gagal.

## E-Wallet
- Menu "e-Wallet": ubin OVO · GOPAY · LinkAja · ShopeePay, "Bayar Lagi".
- Form: Rekening Sumber, Nomor Handphone; "Jumlah Isi Ulang" grid Rp 50.000 · 100.000 · 150.000 · 200.000 · 500.000 · 1.000.000;
  "Masukkan Nominal Lainnya" (Rp …); Lanjut.
- Konfirmasi: Jenis Transaksi (GOPAY), No Handphone, Nama, Biaya Admin, Total Bayar.
- Pop-up: "Nomor Handphone Tidak Ditemukan, Cek Kembali Nomor Handphone Anda".

## Menu Utama ("Lainnya")
"Menu Utama" + Ubah; "Sesuaikan Pilihan anda sampai dengan 8 menu yang akan tampil diberanda anda"; grid favorit;
cari "Temukan Menu"; kartu kategori (daftar ikon + label, pemisah tipis):
- Pemindahan Dana: Transfer, Cardless
- Pembayaran (ikon emas): Pajak, Pendidikan, BPJS, Asuransi, Multifinance, Kartu Kredit, PDAM, PLN Pascabayar, Telco, TV Berlangganan, Kesehatan, PGN
- Isi Ulang (ikon hijau): e-Wallet, Uang Electronik, Voucher Game
- Pembelian (ikon magenta): Pulsa, Paket Data, PLN Prabayar
- Syariah: Ziswaf · Gaya Hidup: Gaya Hidup
