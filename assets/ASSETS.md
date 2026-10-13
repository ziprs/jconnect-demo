# JConnect Demo — image assets manifest

Source: Figma file `<FIGMA_FILE_KEY>`, page "-> Sprint 1" (home frame `53111:106160`, transfer section `55029:51061`, login `55110:271537`/`55110:272045`, splash `52898:130324`), launcher from page "Icon Launcher".
All images are **@3x** (logical size = px / 3) unless noted. Use them via `Image.asset(..., width: <logical>)` or 3.0x resolution variants.
Scripts: `figma/scripts/` (`render.py` REST renders, `cards.py`, `postprocess.py`, `resi_pattern.py`, `login_bg.py`, `login_crops.py`, `font_instances.py`, `manifest_rows.py`).

> **Figma API note:** after the main batch the images endpoint returned HTTP 429 with `Retry-After: 398029` s (~4.6 days, `X-Figma-Rate-Limit-Type: low`). The login-screen icons marked **UPSCALED** were therefore cropped from the existing scale-2 render `figma/frames/login__Login__55110-271537.png` and upscaled x1.5. They look fine at phone size but are slightly softer than native renders; re-render from the listed node ids when the limit resets.

## Files

| File | Source node | Pixels | Logical (pt) | Note |
|---|---|---|---|---|
| `images/header_bg.png` | `53148:111790` | 1125x567 | 375x189 | green rect #289672 (bottom r=20) + leaf mask group; NO logo/avatar/text/poin cards |
| `images/logo_jconnect_white.png` | `53148:111821` | 420x97 | 140x32.3333 | white JConnect logo (vector group) |
| `images/avatar_nasabah.png` | `57199:43556` | 150x150 | 50x50 | photo, circular alpha crop applied |
| `images/ic_laporan.png` | `53148:111855` | 75x75 | 25x25 | white header icon (25pt) |
| `images/ic_notif.png` | `53148:111857` | 75x75 | 25x25 | white bell (25pt) |
| `images/ic_poin_undian.png` | `53148:111868` | 96x96 | 32x32 | red ticket icon |
| `images/ic_poin_hadiah.png` | `53148:111882` | 96x96 | 32x32 | green wallet icon |
| `images/ic_chevron_double_down.png` | `53148:111878` | 58x87 | 19.3333x29 | white double chevron (lottie still) in red poin bar |
| `images/menu_transfer.png` | `53111:106269` | 165x165 | 55x55 | blob #AE3EB2 + icon, inner shadow baked, no label |
| `images/menu_pulsa.png` | `53111:106275` | 165x165 | 55x55 | blob #B23E6B, no label |
| `images/menu_gaya_hidup.png` | `53111:106282` | 165x165 | 55x55 | blob #55ACEE, no label |
| `images/menu_pendidikan.png` | `53111:106288` | 165x165 | 55x55 | blob #D3AD25, no label |
| `images/menu_paket_data.png` | `53111:106296` | 165x165 | 55x55 | blob #B23E6B, no label |
| `images/menu_uang_elektronik.png` | `53111:106302` | 165x165 | 55x55 | blob #289672, no label |
| `images/menu_pajak.png` | `53111:106309` | 165x165 | 55x55 | blob #D3AD25, no label |
| `images/menu_lainnya.png` | `53111:106315` | 165x165 | 55x55 | blob #828282, no label |
| `images/card_simpeda_gold.png` | `53111:106333` | 729x459 | 243x153 | COMPOSITE: raw image fill + gold gradient overlay, r=10 mask; text/eye EXCLUDED |
| `images/card_siklus.png` | `53111:106334` | 729x459 | 243x153 | COMPOSITE: raw image fill + 2x white gradient (0.7), r=10 mask; text/dots/eye EXCLUDED; full card (unclipped) |
| `images/ewallet_ovo.png` | `I59957:324959;59957:324790` | 216x279 | 72x93 | baked label; shadow cropped off (draw 0,4 blur4 #000 10%); r=25 mask |
| `images/ewallet_gopay.png` | `I59957:324959;59957:324796` | 216x279 | 72x93 | baked label; shadow cropped; r=25 |
| `images/ewallet_dana.png` | `I59957:324959;59957:324803` | 216x279 | 72x93 | baked label; shadow cropped; r=25 |
| `images/ewallet_shopeepay.png` | `I59957:324959;59957:324806` | 216x279 | 72x93 | baked label; shadow cropped; r=25 |
| `images/pinjaman_1.png` | `53111:106383` | 672x300 | 224x100 | "Kredit Multiguna" baked; shadow cropped (draw 4,0 blur15 #CBCBCB 40%); r=25 |
| `images/pinjaman_2.png` | `53111:106388` | 672x300 | 224x100 | "Kredit Usaha Ringan" baked; r=25 (only 2 present) |
| `images/deposito_1.png` | `53111:106403` | 747x270 | 249x90 | whole card incl. text + 1px #B11016 border, r=16 |
| `images/deposito_2.png` | `53111:106410` | 987x270 | 329x90 | "Deposito Barokah" whole card (329pt wide), r=16 |
| `images/promo_1.png` | `53111:106428` | 435x594 | 145x198 | banner (r=8) + title/desc baked; banner shadow cropped to frame bounds |
| `images/promo_2.png` | `53111:106433` | 435x546 | 145x182 | banner + text baked |
| `images/promo_3.png` | `53111:106438` | 435x546 | 145x182 | banner + text baked (design duplicate of promo_2) |
| `images/fab_transaksi_terakhir.png` | `53111:106419` | 390x314 | 130x104.667 | logo + "Transaksi Terakhir" pill baked; render bounds start 11.3pt left of instance x |
| `images/nav_beranda.png` | `I53111:106420;12901:114926` | 72x72 | 24x24 | white icon, no label |
| `images/nav_soft_token.png` | `I53111:106420;12901:114930` | 75x72 | 25x24 | white icon |
| `images/nav_favorit.png` | `I53111:106420;12901:114935` | 72x72 | 24x24 | white icon |
| `images/nav_lainnya.png` | `I53111:106420;12901:114939` | 72x72 | 24x24 | white icon |
| `images/nav_qris.png` | `I53111:106420;12901:114943` | 108x108 | 36x36 | white QRIS scan icon (36pt) |
| `images/empty_state.png` | `I57199:51846;53143:111199` | 549x549 | 183x183 | folder+magnifier illustration, transparent |
| `images/mpin_lock.png` | `I57199:51469;52898:121136` | 705x705 | 235x235 | lock illustration; white bg removed (border flood + colour-to-alpha) |
| `images/alert_icon.png` | `I57199:51638;52919:11418` | 360x360 | 120x120 | red "!" circle; white bg removed |
| `images/success_check.png` | `55029:56006` | 360x360 | 120x120 | green check + confetti dots; white bg removed |
| `images/logo_bankjatim.png` | `55029:56005` | 714x141 | 238x47 | colour bankjatim logo (resi) |
| `images/resi_pattern.png` | `55029:55957 (TILE fill 770ff8e2)` | 507x442 | 169x147.333 | ONE TILE, 7% opacity baked, transparent; repeat at scale 3 over white paper |
| `images/ic_scan_qr.png` | `55029:55185` | 216x216 | 72x72 | green r=8 square + white QR icon |
| `images/ic_star_filled.png` | `55029:57259` | 50x48 | 16.6667x16 | #EFCA18 star |
| `images/ic_star_outline.png` | `55029:57269` | 56x54 | 18.6667x18 | outline star (stroke extends bounds) |
| `images/logo_jconnect_color.png` | `I55110:272045;55650:434320` | 522x471 | 174x157 | mark + "JConnect" + Powered by bankjatim, transparent |
| `images/logo_mark_color.png` | `I55110:272045;55650:434320;55628:429307` | 345x280 | 115x93.3333 | green+red mark only (alpha-bbox crop of logo render) |
| `images/login_bg.png` | `55110:271537 fill d53d4404` | 1146x2436 | 382x812 | raw IMAGE fill (FILL) of Login frame, flattened on white; no logo/card/text |
| `images/splash_bg.png` | `52898:130324 fill f3e0bc24` | 1146x2436 | 382x812 | raw fill of Splash (more saturated than login) + its white bottom fade (50%); no logo/OJK text |
| `images/ic_fingerprint.png` | `I55110:272045;55110:269357` | 192x192 | 64x64 | UPSCALED 2x->3x crop; green r=20 square + fingerprint |
| `images/quick_tarik_tunai.png` | `I55110:272045;55110:269378` | 126x126 | 42x42 | UPSCALED crop; squircle #AE3EB2, no label |
| `images/quick_ewallet.png` | `I55110:272045;55110:269384` | 126x126 | 42x42 | UPSCALED crop; squircle #F2994A, no label |
| `images/quick_qris.png` | `I55110:272045;55110:269390` | 126x126 | 42x42 | UPSCALED crop; squircle #289672, no label |
| `images/ic_lock_outline.png` | `I55110:272045;55110:269349` | 72x72 | 24x24 | UPSCALED crop; grey ink + alpha |
| `images/ic_eye_off.png` | `I55110:272045;55110:269352` | 72x72 | 24x24 | UPSCALED crop; grey ink + alpha |
| `images/ic_chevron_up.png` | `I55110:272045;56131:405968` | 159x87 | 53x29 | UPSCALED crop; dark+faded double chevron (lottie still) |
| `launcher/app_icon_1024.png` | `55717:94922 "Polos - 1024px"` | 1024x1024 | 1024x1024 | scale 1; "New" section icon has a baked NEW! badge, so plain variant used |

`navbar_bg.png` was **not** produced: the navbar is a plain rectangle (375x66pt, fill `#289672`, top radius 15) plus a separate QRIS circle (81pt diameter, fill `#289672`, 7pt white stroke, centred, top at navbar y-40). No notch/cut-out exists, so draw both in Flutter.

## Fonts (`assets/fonts/`)
- `PlusJakartaSans[wght].ttf` — the only file in google/fonts `ofl/plusjakartasans` (variable, wght 200–800) + `OFL.txt`.
- `PlusJakartaSans-{Regular,Medium,SemiBold,Bold,ExtraBold}.ttf` — static 400/500/600/700/800 instances generated with fontTools from the variable font (OFL allows this). Use these in `pubspec.yaml` with `weight:` entries (Flutter does not apply `weight:` to a variable font's axis automatically).
- "Total Poin" in poin cards uses **Raleway 500 8pt** in Figma (not bundled; Plus Jakarta Sans is an acceptable substitute).

## Colours
| Token | Value | Source |
|---|---|---|
| Header green / primary | `#289672` | header rect `53148:111791`, buttons, navbar |
| FAB / logo green | `#249672` | floating "Transaksi Terakhir" mark |
| Poin Undian red | `#B11016` (title text + bottom bar) | `53148:111871`, `53148:111876` |
| Poin Hadiah green | `#289672` | `53148:111892` |
| Navbar green | `#289672` | `I53111:106420;12901:114922` |
| Page bg / section containers | `#FAFCFF` | home frame |
| Text primary | `#2F2F32`; section titles `#444444`; placeholder `#828282`/`#C2C2C2` | |
| Deposito border / alert red | `#B11016` (1pt) | `53111:106403` |
| Star yellow | `#EFCA18` | `55029:57259` |
| Card text (gold & silver) | `#2F2F32` | card instances |

## Shadows
| Element | x, y, blur, colour |
|---|---|
| Section white containers (menu grid, Jenis Tabungan, …) | 0, 4, 8, `rgba(138,138,138,0.30)` |
| Poin cards | 4, 0, 15, `rgba(0,0,0,0.25)` |
| E-wallet tiles | 0, 4, 4, `rgba(0,0,0,0.10)` |
| Pinjaman banners | 4, 0, 15, `rgba(203,203,203,0.40)` |
| Promo banners | 4, 0, 15, `rgba(0,0,0,0.25)` |
| Menu blobs | INNER shadow 3, -3, 10, `rgba(0,0,0,0.25)` (baked into PNG) |
(Figma "blur" = radius value; Flutter `BoxShadow.blurRadius` ≈ same number.)

## Corner radii (pt)
Poin cards 15 (bottom bar 0/0/15/15) · Savings cards 10 · Menu blobs = "Super Squircle" vector 55x55 (shape baked, not a radius) · E-wallet tiles 25 · Section containers 0 (full-width) · Header bottom 20 · Primary buttons 25 (240x64, e.g. "Transfer ke Tujuan Baru", "Login") · Resi Simpan/Bagikan 20 (166x56) · "Ajukan …" outline pills 25 (0.5pt `#289672`) · Deposito 16 · Pinjaman 25 · Promo banner 8 · Navbar top 15 · Login card 35 · Password field 8 · Fingerprint button 20 (64x64) · Pop-up 20 · Lihat Saldo tab 20/0/0/20 (28x109, white, text `#289672` vertical) · Login bottom strip: white 80% opacity, top radius 35, 64pt tall.

## Typography (Plus Jakarta Sans unless noted)
| Text | Weight | Size / line height | Letter spacing |
|---|---|---|---|
| Greeting line 1 "Selamat Sore," | 600 | 14 / 16 | 0.5 |
| Greeting line 2 "Prita Maharani" | 700 | 16 / 20.16 | 0.5 |
| Section titles ("Jenis Tabungan", "Isi Ulang E-Wallet") | 700 | 16 / 20.16 | 0.5 (`#444444`) |
| Menu labels | 500 | 10 / 16 | 0.4 (`#2F2F32`) |
| "Ajukan Tabungan" pill | 700 | 10 / 12.6 | 0 |
| Poin title "Poin Undian" / value "210" | 700 | 12 / 16 | 0 |
| Card account number | 700 | 15 / 24 | 1.5 |
| Card product name | 700 | 12 / 15.12 | 1.2 |
| E-wallet tile label | 700 | 10 / 12.6 | 0 |
| Navbar labels | 700 | 11 / 16 | 0.5 (white) |
| Login greeting | 600 | 14 | — |
| Login button | 800 | 14 | — |
| Password placeholder / "Lupa Password ?" | 500 | 12 | — |

## Splash OJK footer text (exact, PJS 600 12pt, `#2F2F32`/black, centred)
"PT. Bank Pembangunan Daerah Jawa Timur Tbk. berizin dan diawasi oleh Otoritas Jasa Keuangan (OJK) serta merupakan peserta penjamin Lembaga Penjamin Simpanan (LPS)"
