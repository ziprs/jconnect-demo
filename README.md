# JConnect Demo (Edukasi)

Aplikasi Flutter **offline** yang meniru JConnect Mobile untuk stage edukasi Bank Jatim (Divisi Dana Jasa) di Jatim Park.
Semua nama, nomor rekening, dan saldo **fiktif**. Aplikasi ini tidak terhubung ke server atau sistem Bank Jatim mana pun.

- Spec: `docs/superpowers/specs/2026-10-13-jconnect-demo-design.md`
- Rencana: `docs/superpowers/plans/2026-10-13-jconnect-demo-v1.md`
- Sumber desain: Figma `J-Connect` halaman "-> Sprint 1". Daftar aset ada di `assets/ASSETS.md`.

## Isi v1
- Splash → Login (password terisi otomatis, cukup tekan **Login**) → Beranda lengkap.
- **Transfer On Us** (Antar Bank Jatim) dan **Off Us** (Antar Bank Lain: BI-FAST, Online, SKN, RTGS). Alurnya: tujuan → penerima → nominal → konfirmasi → MPIN (6 digit apa pun) → resi.
- Transaksi Terakhir, saldo berkurang dan bergulir, Tambahkan ke Favorit.
- Menu lain menampilkan sheet "Fitur sedang dikembangkan".

## Data demo
| Rekening | Nomor | Saldo awal |
|---|---|---|
| Tabungan SIMPEDA GOLD | 0123567891 | Rp17.081.961 |
| Tabungan SIKLUS | 0322078200 | Rp15.000.000 |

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
flutter test                                  # 60+ test (unit, widget, E2E)
flutter run                                   # ke emulator/HP yang terhubung
flutter build apk --release                   # → build/app/outputs/flutter-apk/app-release.apk
```
- **Android**: salin APK ke HP demo lalu pasang (izinkan "sumber tidak dikenal"). Build rilis tidak meminta izin INTERNET.
- **iPhone**: buka `ios/Runner.xcworkspace` di Xcode → Signing & Capabilities → pilih Team. Dengan Apple ID gratis, aplikasi **kedaluwarsa tiap 7 hari** dan harus dipasang ulang. Dengan akun Apple Developer ($99/th), masa berlakunya 1 tahun dan bisa didistribusikan lewat TestFlight.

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
lib/theme      token warna (hijau aktif; merah & emas disiapkan) + tipografi Plus Jakarta Sans
```
