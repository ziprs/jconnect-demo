# JConnect Demo v1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Aplikasi Flutter offline "JConnect Demo" yang meniru JConnect Mobile (beranda lengkap + Transfer On Us/Off Us) dengan motion halus, untuk stage edukasi Bank Jatim di Jatim Park.

**Architecture:** Satu app Flutter. Logika murni (`domain/`) untuk aturan transfer, `DemoStore` (ChangeNotifier via `provider`) untuk saldo/mutasi/favorit/pengaturan, layar per fitur di `features/`, widget motion reusable di `motion/`. Navigasi `go_router`. Semua warna lewat token `AppPalette`, sehingga tema bisa ditukar.

**Tech Stack:** Flutter 3.47.7 / Dart 3, provider, go_router, flutter_animate, animations, sensors_plus, audioplayers, intl.

**Spec:** `docs/superpowers/specs/2026-10-13-jconnect-demo-design.md`

## Global Constraints

- Offline penuh: tidak ada panggilan jaringan. Release Android tanpa izin INTERNET.
- Label "MODE DEMO" selalu terlihat di semua layar. Nama app di launcher: "JConnect Demo".
- Data fiktif saja. Nama pelesetan tokoh di Figma DIGANTI nama fiktif netral.
- Warna hanya dari `AppPalette` (tidak ada `Color(0x..)` di file layar). Primer hijau `#289672`.
- Font Plus Jakarta Sans lokal (`assets/fonts/`), bukan `google_fonts` runtime.
- Layout acuan lebar 375 pt; hanya potret; HP saja.
- Minimal nominal Rp10.000. On Us gratis. Off Us: BI-FAST Rp2.500 (limit/trx Rp250.000.000), Online Rp6.500 (Rp250.000.000), SKN Rp2.900 (Rp1.000.000.000), RTGS Rp30.000 (Rp10.000.000.000).
- MPIN 6 digit apa pun diterima. Semua transfer berakhir Berhasil.
- PIN panel petugas `2468`. Idle reset default 90 dtk (bisa dimatikan).
- Bahasa UI: Indonesia, persis seperti teks Figma.

## Review Focus

1. Nominal diketik dengan nol di depan, ditempel, atau berisi titik/koma → harus diparse sebagai digit saja dan tidak crash. (Task 2: `parseRupiahDigits`)
2. Nominal + biaya melebihi saldo sumber, padahal nominalnya sendiri cukup → harus ditolak "Saldo tidak cukup". (Task 2)
3. Rekening tujuan sama dengan rekening sumber milik nasabah sendiri (On Us) → pesan "Rekening Sumber dan Tujuan tidak boleh sama". (Task 2)
4. Pengunjung menekan tombol back/gesture di tengah alur (MPIN, Resi) → tidak boleh transfer ganda, dan Resi tidak bisa kembali ke MPIN. (Task 9: `go` ke resi mengganti stack; store menolak id transaksi yang sama)
5. Idle reset terpicu saat sheet/pop-up terbuka → semua route dan sheet ditutup, kembali ke Splash dengan data seed. (Task 10)

---

### Task 1: Scaffold, tema, font, shell aplikasi

**Files:**
- Create: `pubspec.yaml`, `lib/main.dart`, `lib/app.dart`, `lib/theme/app_palette.dart`, `lib/theme/app_theme.dart`, `lib/theme/text.dart`, `lib/widgets/demo_badge.dart`
- Test: `test/app_shell_test.dart`

**Interfaces:**
- Produces: `AppPalette` (fields `primary, primaryDark, onPrimary, bg, surface, text, textMuted, border, danger, gold, success`), `enum ThemeVariant { hijau, merah, emas }`, `AppPalette.of(ThemeVariant)`, `context.pal` extension, `AppText` styles (`h1, h2, title, body, bodyMuted, label, caption, amount`), `DemoBadge` widget, `JConnectDemoApp` root.

- [ ] Step 1: `flutter create --org id.bankjatim.demo --project-name jconnect_demo --platforms android,ios .` lalu tambahkan dependensi.
- [ ] Step 2: Tulis test: app memuat dan `find.text('MODE DEMO')` ada.
- [ ] Step 3: Implementasi palette (hijau terisi; merah `#B11016` dan emas `#C9A227` sebagai varian), ThemeData dengan fontFamily `PlusJakartaSans`, `DemoBadge` di `MaterialApp.builder` (pojok kanan atas, di bawah status bar, pil kecil semi-transparan).
- [ ] Step 4: `flutter test` PASS. Commit.

### Task 2: Domain — format Rupiah & aturan transfer (TDD)

**Files:**
- Create: `lib/domain/money.dart`, `lib/domain/models.dart`, `lib/domain/transfer_rules.dart`, `lib/data/demo_seed.dart`
- Test: `test/domain/money_test.dart`, `test/domain/transfer_rules_test.dart`

**Interfaces:**
- Produces:
  - `String formatRupiah(int v, {bool withPrefix = true})` → `"Rp 17.081.961"`; `int parseRupiahDigits(String s)` (ambil digit saja, kosong → 0, clamp ke 999.999.999.999).
  - `enum TransferKind { onUs, offUs }`, `enum TransferMethod { biFast, online, skn, rtgs }` + extension `label`, `fee`, `limitPerTrx`, `limitDaily`, `descLines` (teks Figma).
  - `class Account { id, product, number, holder, balance, cardAsset }`, `class Bank { code, name }`, `class Contact { id, name, bankCode, number, favorite }`, `class Txn { id, kind, method?, bankName, toName, toNumber, fromAccountId, amount, fee, purpose?, note, time, status }`.
  - `class TransferRules`: `static const minAmount = 10000`; `String? validateAccountNumber(String n)` (null = ok; <10 atau >16 digit atau awalan `000` → `'Nomor Rekening Tidak Ditemukan, Cek Kembali Nomor Rekening Anda'`); `String resolveName(String number, List<Contact> contacts)` (kontak dulu, else nama deterministik dari `fictionalNames` via hash digit); `int feeFor(TransferKind k, TransferMethod? m)`; `String? validateAmount({required int amount, required int balance, required TransferKind kind, TransferMethod? method})` → pesan `'Minimal Rp 10.000'`, `'Saldo tidak cukup'`, `'Melebihi limit per transaksi'`; `String? validateSameAccount(String toNumber, Bank bank, List<Account> own)` → `'Rekening Sumber dan Tujuan tidak boleh sama'` bila bank Jatim & nomor = salah satu rekening sendiri.
  - `DemoSeed.accounts`, `DemoSeed.contacts`, `DemoSeed.banks`, `DemoSeed.customerName = 'Prita Maharani'`, `DemoSeed.fictionalNames`.

- [ ] Step 1: Tulis test money: `formatRupiah(17081961) == 'Rp 17.081.961'`, `formatRupiah(0) == 'Rp 0'`, `parseRupiahDigits('Rp 0.050.000') == 50000`, `parseRupiahDigits('') == 0`, `parseRupiahDigits('12a,3') == 123`.
- [ ] Step 2: Tulis test rules: fee onUs 0; biFast 2500; skn 2900; rtgs 30000; `validateAmount(amount: 9999, ...)` → minimal; `validateAmount(amount: 15000000, balance: 15001000, kind: offUs, method: biFast)` → saldo tidak cukup (fee ikut dihitung); `validateAmount(amount: 260000000, balance: 999999999999, kind: offUs, method: online)` → limit; on us valid → null; `validateAccountNumber('123')` → pesan; `'0001234567'` → pesan; `'1234567888'` → null; `resolveName` sama untuk input sama dan dari daftar `fictionalNames`; nomor kontak → nama kontak; `validateSameAccount` untuk nomor rekening sendiri + bank Jatim → pesan.
- [ ] Step 3: Jalankan → FAIL. Implementasi. Jalankan → PASS. Commit.

### Task 3: DemoStore (TDD)

**Files:**
- Create: `lib/state/demo_store.dart`
- Test: `test/state/demo_store_test.dart`

**Interfaces:**
- Consumes: Task 2 models/seed/rules.
- Produces: `class DemoStore extends ChangeNotifier` dengan `accounts`, `contacts`, `txns` (terbaru di depan), `soundOn`, `idleResetSeconds` (0 = mati), `themeVariant`, `lastTxnId`, `balanceHidden`; method `Account accountById(String)`, `Txn commitTransfer(TransferDraft d)` (mengurangi saldo nominal+fee, menambah Txn status 'Berhasil', idempoten per `d.draftId` → memanggil dua kali mengembalikan Txn yang sama tanpa memotong saldo lagi), `void addFavorite(Contact c)`, `void toggleFavorite(String contactId)`, `void reset()`, `void toggleBalanceHidden()`, setter pengaturan. `class TransferDraft { draftId, kind, bank, toNumber, toName, fromAccountId, method?, amount, purpose?, note; int get fee; int get total }`.

- [ ] Step 1: Test: commit mengurangi saldo (amount+fee); txns bertambah di index 0; commit draft sama 2× → saldo hanya berkurang sekali; reset → saldo seed, txns kosong; addFavorite kontak baru muncul di contacts favorit; notifyListeners terpanggil.
- [ ] Step 2: FAIL → implementasi → PASS. Commit.

### Task 4: Motion kit

**Files:**
- Create: `lib/motion/pressable.dart`, `lib/motion/odometer.dart`, `lib/motion/stagger_in.dart`, `lib/motion/tilt_card.dart`, `lib/motion/confetti.dart`, `lib/motion/receipt_print.dart`, `lib/motion/lock_unlock.dart`, `lib/motion/check_draw.dart`, `lib/motion/sfx.dart`, `lib/widgets/coming_soon_sheet.dart`, `lib/widgets/jc_popup.dart`, `lib/widgets/jc_button.dart`, `lib/widgets/jc_app_bar.dart`, `lib/widgets/bottom_sheet_frame.dart`
- Test: `test/motion/motion_smoke_test.dart`

**Interfaces:**
- Produces: `Pressable({child, onTap, scale=0.96, haptic=true})`; `Odometer(value:int, style, duration, prefix='Rp ')` (menggulir per digit saat value berubah); `StaggerIn(index, child, delayStep=40ms)`; `TiltCard(child, maxTilt=0.06)` (sensors_plus accelerometer, aman bila sensor tak ada); `ConfettiBurst(controller)` (CustomPainter partikel hijau-emas, 1.4 s); `ReceiptPrint(child, play:bool)` (clip reveal dari atas + sedikit overshoot); `LockUnlock(progress:Animation)`; `CheckDraw(animation)`; `Sfx.success()`, `Sfx.tap()` (cek `soundOn`); `showComingSoon(BuildContext, String featureName)`; `showJcPopup(context, {icon: PopupIcon.alert|success, message, primaryLabel='OK', secondaryLabel?})`; `JcButton.primary/outline(label, onTap, enabled)`; `JcAppBar(title, onBack)`; `showJcSheet(context, child, title?)`.

- [ ] Step 1: Smoke test: tiap widget dirender di `MaterialApp` dan `pumpAndSettle` tanpa exception; `Odometer` 1000→2000 menampilkan `Rp 2.000` setelah settle; `showComingSoon` memunculkan teks "Fitur sedang dikembangkan".
- [ ] Step 2: Implementasi → PASS. Commit.

### Task 5: Splash & Login

**Files:** Create `lib/features/splash/splash_screen.dart`, `lib/features/login/login_screen.dart`, `lib/router.dart`; Test `test/features/splash_login_test.dart`

- Splash: latar hijau, logo putih terbentuk (sapuan diagonal + fade/scale) ±1.6 s, lalu `context.go('/login')`.
- Login: header hijau melengkung (Hero tag `jc-header`) + logo; field Username `prita.maharani` & Password `••••••••` terisi (read-only); tombol "Masuk" → loading 600 ms → `go('/home')`. Tautan "Lupa Password?", "Belum punya akun?" → coming soon.
- Test: splash berpindah ke login setelah pump 2 s; tap Masuk → HomeScreen tampil.

### Task 6: Beranda

**Files:** Create `lib/features/home/home_screen.dart`, `home_header.dart`, `poin_cards.dart`, `menu_grid.dart`, `savings_carousel.dart`, `section_ewallet.dart`, `section_pinjaman.dart`, `section_deposito.dart`, `section_promo.dart`, `jc_navbar.dart`, `fab_last_txn.dart`; Test `test/features/home_test.dart`

- Sesuai Figma `home new2` (lihat `figma/frames/dash__home_new2__53111-106160.png`): header `header_bg.png` + logo + ikon laporan/notif + avatar + "Selamat Pagi/Siang/Sore/Malam," (berdasar jam) + nama; 2 kartu poin (Undian merah 210 + chevron, Hadiah hijau 500); grid 8 menu (StaggerIn + Pressable); "Jenis Tabungan" + tombol "+ Ajukan Tabungan"; carousel kartu (TiltCard, nomor/saldo/produk dirender Flutter di atas `card_*.png`, ikon mata → `toggleBalanceHidden` dengan blur); E-Wallet 4 tile; Pinjaman, Deposito, Promo carousel horizontal; navbar hijau dengan tombol QRIS bulat di tengah; FAB "Transaksi Terakhir" mengambang kanan bawah.
- Tap Transfer → `/transfer` dengan OpenContainer (container transform). FAB → `/history`. Semua elemen lain → `showComingSoon(nama)`.
- Logo JConnect: `onLongPress` 3 s (GestureDetector + Timer) → `/staff`.
- Saldo memakai `Odometer` dan berubah setelah transfer.
- Test: 8 label menu ada; tap "Pulsa" → coming soon; tap "Transfer" → layar Transfer; saldo tampil `Rp 17.081.961`.

### Task 7: Transfer — daftar, form tujuan, bank, sumber, penerima

**Files:** Create `lib/features/transfer/transfer_home_screen.dart`, `transfer_form_screen.dart`, `bank_list_screen.dart`, `source_account_sheet.dart`, `recipient_sheet.dart`, `transfer_flow.dart` (ChangeNotifier draft per alur); Test `test/features/transfer_form_test.dart`

- TransferHome: search "Temukan Rekening", tab Favorit / Daftar Transfer (indikator geser), daftar kontak dengan avatar inisial + bintang, empty state; "Atur" → coming soon; tombol "Transfer ke Tujuan Baru" → form. Tap kontak → form terisi.
- Form: radio Rekening / Proxy (Proxy → coming soon, kembali Rekening); "Transfer Ke": Antar Bank Jatim (+ tombol scan QR → coming soon) / Antar Bank Lain; bila Lain: "Nama Bank" → BankList; No Rekening (angka); Rekening Sumber → sheet; "Lanjut" aktif bila lengkap. Validasi (Task 2) → `showJcPopup`; same account → teks merah kecil di bawah field seperti Figma. Lanjut → `RecipientSheet` (inisial, nama, "Bank Jatim 1234567888", "Pastikan nama penerima transfer benar", Lanjut) → `/transfer/amount`.
- Test: nomor 3 digit → popup tidak ditemukan; nomor valid → recipient sheet menampilkan nama dari resolveName.

### Task 8: Nominal, metode, tujuan, konfirmasi, MPIN

**Files:** Create `amount_screen.dart`, `method_sheet.dart`, `purpose_sheet.dart`, `confirm_screen.dart`, `mpin_screen.dart`; Test `test/features/amount_confirm_test.dart`

- Amount: Off Us → "Metode Transfer" (sheet 4 kartu dengan teks Figma persis) + "Tujuan Transaksi" (Investasi/Pemindahan Dana/Pembelian/Lainnya); field "Masukkan Nominal" besar `Rp` + Odometer-style input + tombol hapus; chip cepat 50rb/100rb/250rb/500rb; "Minimal Rp10.000" merah bila kurang; Berita (maks 50 karakter); Lanjut.
- Confirm: kartu Rekening Sumber (gambar kartu mini + nomor tersamar + ikon mata), Nominal besar, Jenis Transaksi, Waktu, Nama Penerima, Bank Tujuan, No Rek Tujuan, (Off Us: Metode, Tujuan Transaksi, Biaya Admin), Total, Berita, tombol "Konfirmasi".
- MPIN: "Masukkan 6 Digit MPIN Anda", ilustrasi gembok (LockUnlock), 6 titik memantul, keypad bulat 1–9, 0, hapus, "Lupa MPIN?" → coming soon; setelah 6 digit → gembok terbuka → loading 900 ms → `store.commitTransfer` → `context.go('/transfer/receipt/<id>')`.
- Test: off us amount 5.000 → teks minimal; isi 6 digit MPIN → navigasi ke resi dan saldo berkurang.

### Task 9: Resi & Transaksi Terakhir

**Files:** Create `lib/features/receipt/receipt_screen.dart`, `lib/features/history/history_screen.dart`; Test `test/features/receipt_history_test.dart`

- Resi: tombol X (→ `/home`), kertas putih dengan `resi_pattern.png`, `logo_bankjatim.png`, CheckDraw + ConfettiBurst, "Berhasil", "Transfer Antar Bank Jatim/Lain", "Prita Maharani - Bank Jatim"; Detail: Waktu, No Ref (salin → toast), Nama Penerima, Bank Tujuan, No Rek Tujuan, Metode; Rekening Sumber (tersamar), Nama, Berita; Total (Odometer). ReceiptPrint saat masuk; `Sfx.success()` + `HapticFeedback.heavyImpact`. Tombol "Tambahkan ke Favorit" (→ toggle, ikon bintang terisi), "Simpan" & "Bagikan" → toast "Resi disimpan (demo)" / "Fitur berbagi dinonaktifkan di mode demo". PopScope: back → `/home`.
- History: "Transaksi Terakhir", search, tab Semua/Pembelian/Pembayaran/Transfer, daftar Txn store (ikon transfer, judul, bank, nomor, tanggal, nominal, "Berhasil" hijau); txn terbaru menyala 1.2 s; empty state "Belum ada transaksi yang dilakukan".
- Test: resi menampilkan nominal & penerima; back dari resi menuju home; history menampilkan txn baru.

### Task 10: Panel petugas, idle reset, suara

**Files:** Create `lib/features/staff/staff_screen.dart`, `lib/state/idle_watcher.dart`; Modify `lib/app.dart`; Test `test/features/staff_idle_test.dart`

- Staff: PIN pad 4 digit (`2468`), panel: Reset demo (konfirmasi → `store.reset()` + `go('/')`), Suara on/off, Idle reset (Mati/60/90/120 dtk), Tema (Hijau aktif; Merah/Emas "segera").
- IdleWatcher: `Listener` di root membaca pointer apa pun; Timer per `idleResetSeconds`; saat habis (dan route bukan `/` atau `/login`): pop semua sheet/dialog via `navigatorKey.currentState.popUntil(isFirst)`, `store.reset()`, `router.go('/')`.
- Test (fake async): 90 dtk tanpa sentuh di /home → kembali ke splash & saldo seed; sentuhan me-reset timer.

### Task 11: Uji end-to-end

**Files:** Test `test/e2e_flow_test.dart`
- On Us: Beranda → Transfer → Tujuan Baru → Antar Bank Jatim → 1234567888 → sumber SIMPEDA GOLD → Lanjut → recipient → nominal 50.000 → Lanjut → Konfirmasi → MPIN 111111 → Resi "Berhasil" → X → saldo `Rp 17.031.961`.
- Off Us: ... Antar Bank Lain → BCA → 2121223434 → SIKLUS → BI-FAST → 100.000 → Pemindahan Dana → ... → saldo SIKLUS `Rp 14.897.500`.

### Task 12: Identitas app, build, verifikasi visual, review

- `flutter_launcher_icons` (dev) dengan `assets/launcher/app_icon_1024.png` + pita "DEMO"; label Android `JConnect Demo`, iOS `CFBundleDisplayName`. Lock portrait. Android release tanpa INTERNET (pastikan `main/AndroidManifest.xml` tidak memintanya).
- `flutter analyze` bersih, `flutter test` semua PASS.
- Jalankan di emulator Android (+ simulator iOS 27), screenshot tiap layar, bandingkan dengan PNG Figma; perbaiki selisih.
- `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`.
- Review seluruh kode oleh subagen Fable; perbaiki temuan; README (cara jalan, build, kios, panel petugas).
