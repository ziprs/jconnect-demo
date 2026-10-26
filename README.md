# JConnect Demo (Edukasi)

Aplikasi Flutter **offline** yang meniru JConnect Mobile untuk stage edukasi Bank Jatim (Divisi Dana Jasa) di Jatim Park.
Semua nama, nomor rekening, dan saldo **fiktif**. Aplikasi ini tidak terhubung ke server atau sistem Bank Jatim mana pun.

- Spec: `docs/superpowers/specs/2026-10-13-jconnect-demo-design.md`
- Rencana: `docs/superpowers/plans/2026-10-13-jconnect-demo-v1.md`
- Sumber desain: Figma `J-Connect` halaman "-> Sprint 1". Daftar aset ada di `assets/ASSETS.md`.

## Fitur
- Splash → Login (password terisi otomatis, cukup tekan **Login**) → Beranda lengkap.
- **Setiap login = sesi baru:** saldo tiap rekening kembali **Rp 1.000.000.000**, riwayat & favorit dikosongkan (juga setelah reset otomatis/idle).
- **Transfer:** "Pilih Jenis Transfer" (Antar Bank Jatim, BI-FAST, Online, SKN, RTGS; Terjadwal/Proxy/VA segera) → tujuan → penerima → nominal → konfirmasi → MPIN (6 digit apa pun) → resi.
- **Pembelian/Pembayaran:** Pulsa, Paket Data (operator terdeteksi dari nomor), E-Wallet (OVO/GoPay/DANA/ShopeePay/LinkAja), PLN Token (resi berisi token 20 digit) & Tagihan, PDAM (9 wilayah), BPJS Kesehatan. Menu **Lainnya** membuka **Menu Utama** berisi semua kategori.
- **QRIS:** tombol tengah navbar → Pindai QR (kamera disimulasikan; QR terdeteksi otomatis / sentuh bingkai) → nominal + tips → resi. "Bayar" menampilkan QR Bayar dengan hitung mundur (kode demo, tidak berlaku).
- **Tarik Tunai tanpa kartu:** Lainnya → Cardless → Tarik Tunai → resi berisi Kode Transaksi & Batas Waktu (+ QR).
- **Gaya Hidup → Tiket Wisata:** destinasi sekitar Batu (harga ILUSTRASI) → tanggal & jenis tiket → jumlah pengunjung → Form Pemesanan → resi e-tiket ber-QR. Pesawat/Hotel/Kereta/Kapal/Event segera.
- **Pajak** (grid Beranda / Menu Utama): **PBB** — Daftar Wilayah (38 kab/kota Jatim) → NOP 18 digit → pilih periode (tahun berjalan + tunggakan, denda 1%/bulan maks 24) → konfirmasi → resi + Kode Pengesahan; **PKB** — Daftar PKB → e-Samsat Jatim → Input Nomor Polisi (nopol Jatim L/M/N/P/S/W/AE/AG, tombol *Isi data contoh*) → konfirmasi (Identitas Kendaraan + Rincian Pembayaran) → resi. PDL, Uji Kir, Retribusi, MPN, SIGNAL: segera. Tagihan fiktif & tetap sama untuk nomor yang sama.
- **Menu Utama** (Lainnya di grid Beranda): grid per kategori seperti app produksi, cari menu, tombol ≡ (grid ↔ daftar), **Ubah** → pilih s/d 8 menu Beranda (kembali ke susunan awal tiap login/reset).
- **Lainnya** (navbar kanan bawah): popup e-Statement, Info Kurs & Suku Bunga, Lokasi, Hubungi Prita (segera) dan **Pengaturan** — Profil & Info Rekening (data fiktif), sakelar Bahasa IND/ENG (teks tetap Indonesia), Notifikasi, Pintasan, **Keluar** → Login.
- Transaksi Terakhir per kategori (Pembelian/Pembayaran/Transfer), Tambahkan ke Favorit.
- Menu lain menampilkan sheet "Fitur sedang dikembangkan".

### Nomor uji cepat
| Fitur | Contoh |
|---|---|
| Pulsa/Paket/E-Wallet | 081234567890 (Telkomsel), 087889172727 (XL) |
| PLN | 12345588612 (11–12 digit) |
| PDAM | wilayah apa pun + 12345678 |
| BPJS | 8888801234567890 (16 digit, awalan 88888); akhiran 0000 = "Tagihan sudah dibayar" |
| Transfer | 1234567888 (Bank Jatim), 2121223434 (BCA) |
| PBB | Kota Batu + 357901000200200021 (1 periode); NOP lain bisa punya tunggakan beberapa tahun |
| PKB | tombol *Isi data contoh* (L 381 H); nopol luar Jatim (mis. B) ditolak |

## Data demo
| Rekening | Nomor | Saldo awal |
|---|---|---|
| Tabungan SIMPEDA GOLD | 0123567891 | Rp1.000.000.000 |
| Tabungan SIKLUS | 0322078200 | Rp1.000.000.000 |

- Nomor tujuan **10–16 digit** selalu diterima. Penerimanya mendapat nama fiktif yang selalu sama untuk nomor yang sama.
- Nomor yang lebih pendek dari 10 digit atau diawali `000` memunculkan pop-up "Nomor Rekening Tidak Ditemukan" (contoh edukasi).
- Kontak tersimpan: Muhammad Nukman (Bank Jatim 1234567888), Bagus Santoso (BCA 2121223434), dan lain-lain.
- Biaya dan limit transfer disalin dari Figma. **Cek ke Divisi Dana Jasa sebelum acara**, karena pengunjung bisa menganggapnya tarif resmi.

## Panel petugas
- Cara buka: **tekan lama logo JConnect di Beranda ±3 detik**, lalu masukkan PIN **2468**.
- **Reset Demo**: saldo, riwayat, dan favorit kembali ke awal, lalu aplikasi kembali ke Splash.
- **Suara** on/off.
- **Reset otomatis**: aplikasi kembali ke awal bila tidak disentuh 60, 90 (default), atau 120 detik, atau fitur ini bisa dimatikan. Sebelum reset muncul hitung mundur 10 detik, dan sentuhan apa pun membatalkannya.
- PIN bisa diganti di `lib/features/staff/staff_screen.dart` (`StaffScreen.pin`).

## Mode kios (agar pengunjung tidak keluar dari aplikasi)
- **Android**: Setelan → Keamanan → *Penyematan aplikasi / App pinning* → aktifkan. Buka JConnect Demo → layar Terbaru → ikon aplikasi → *Sematkan*.
- **iPhone**: Setelan → Aksesibilitas → *Akses Terpandu / Guided Access* → aktifkan dan atur kode sandi. Buka JConnect Demo → tekan tombol samping 3× → Mulai.

## Menjalankan & build
```bash
flutter pub get
flutter test                                  # 120+ test (unit, widget, E2E)
flutter test integration_test/bill_demo_test.dart -d <device>   # alur nyata di emulator/HP
flutter run                                   # ke emulator/HP yang terhubung
flutter build apk --release                   # → build/app/outputs/flutter-apk/app-release.apk
```
- **Android**: salin APK ke HP demo lalu pasang (izinkan "sumber tidak dikenal"). Build rilis tidak meminta izin INTERNET.
- **iPhone**: buka `ios/Runner.xcworkspace` di Xcode → Signing & Capabilities → pilih Team. Dengan Apple ID gratis, aplikasi **kedaluwarsa tiap 7 hari** dan harus dipasang ulang. Dengan akun Apple Developer ($99/th), masa berlakunya 1 tahun dan bisa didistribusikan lewat TestFlight.

## Windows (Setup.exe / portable)
File .exe Flutter hanya bisa dibuat di Windows. Build berjalan otomatis di GitHub Actions (`.github/workflows/windows.yml`, server `windows-latest`) setiap kali ada push ke `main` atau `feat/windows`. Bisa juga dijalankan manual: tab Actions → *Build Windows* → *Run workflow*. Hasilnya ada di Artifacts **JConnect-Demo-Windows**:
- `JConnect-Demo-Setup-vX.Y.Z.exe`: installer **offline**, tanpa hak admin. Dipasang per pengguna di `%LOCALAPPDATA%\Programs\JConnect Demo`, lengkap dengan ikon Desktop dan Start Menu. Runtime VC++ sudah ikut di folder aplikasi, jadi tidak perlu instalasi lain.
- `JConnect-Demo-Portable-vX.Y.Z.zip`: tanpa instal. Ekstrak, lalu jalankan `JConnectDemo.exe`.

Perilaku di Windows (`lib/desktop/`, `windows/runner/main.cpp`):
- Aplikasi tampil **layar penuh tanpa bingkai jendela**. Latarnya hijau JConnect dengan "HP" 412×915 di tengah yang membesar mengikuti tinggi layar, lengkap dengan status bar tiruan (jam, sinyal, baterai). Untuk jendela biasa, pakai shortcut Start Menu *JConnect Demo (jendela biasa)* atau argumen `--windowed`.
- **Keyboard di layar**: muncul saat kolom isian aktif. Kolom nomor membuka papan angka, kolom teks membuka QWERTY. Tahan ⌫ untuk menghapus semua isi kolom. Keyboard fisik tetap bisa dipakai. Ini supaya monitor/laptop sentuh tanpa keyboard tetap bisa dipakai.
- Mouse bisa menggeser layar seperti jari, dan scrollbar disembunyikan.
- Hanya satu instans yang berjalan: klik ikon lagi akan memunculkan jendela yang sudah terbuka. Layar juga tidak meredup selama aplikasi terbuka.
- **Keluar**: Alt+F4, atau Panel Petugas → **Tutup Aplikasi** (tombol ini hanya ada di Windows).
- Uji tampilan desktop di Mac tanpa Windows: `flutter test test_tools/desktop_shot_test.dart --update-goldens` menghasilkan PNG 1920×1080 di `test_tools/shots/desktop_*.png`.

## Alat bantu
- `test_tools/shot_test.dart`: merender layar dengan font dan gambar asli ke PNG untuk dibandingkan dengan Figma, contohnya:
  `FLUTTER_ROOT=/opt/homebrew/share/flutter flutter test test_tools/shot_test.dart --update-goldens --dart-define=ROUTE=/home --dart-define=NAME=home`
- `tools/make_sfx.py`: membuat efek suara sendiri (bukan aset berlisensi). `tools/make_icon.py`: membuat ikon launcher dengan label DEMO.

## Struktur
```
lib/domain     aturan transfer murni (biaya, limit, validasi, nama penerima), format Rupiah
lib/data       data seed fiktif
lib/state      DemoStore (saldo, mutasi, favorit, pengaturan), TransferFlow, IdleWatcher, reset
lib/motion     Pressable, Odometer, StaggerIn, TiltCard, Confetti, CheckDraw, LockUnlock, ReceiptPrint, Sfx
lib/features   splash, login, home, transfer, receipt, history, staff
lib/desktop    mode Windows: bingkai HP, status bar tiruan, keyboard di layar
lib/theme      token warna (hijau aktif; merah & emas disiapkan) + tipografi Plus Jakarta Sans
```
