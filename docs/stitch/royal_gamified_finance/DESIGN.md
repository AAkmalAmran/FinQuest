---
name: Royal Gamified Finance
colors:
  surface: '#faf8fe'
  surface-dim: '#dbd9df'
  surface-bright: '#faf8fe'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f5f3f9'
  surface-container: '#efedf3'
  surface-container-high: '#e9e7ed'
  surface-container-highest: '#e3e2e7'
  on-surface: '#1b1b20'
  on-surface-variant: '#494453'
  inverse-surface: '#303035'
  inverse-on-surface: '#f2f0f6'
  outline: '#7b7484'
  outline-variant: '#cbc3d5'
  surface-tint: '#6c45c0'
  primary: '#461599'
  on-primary: '#ffffff'
  primary-container: '#5e35b1'
  on-primary-container: '#ceb8ff'
  inverse-primary: '#d1bcff'
  secondary: '#605d69'
  on-secondary: '#ffffff'
  secondary-container: '#e6e0ef'
  on-secondary-container: '#66636f'
  tertiary: '#5a2f00'
  on-tertiary: '#ffffff'
  tertiary-container: '#7b4200'
  on-tertiary-container: '#ffb371'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#eaddff'
  primary-fixed-dim: '#d1bcff'
  on-primary-fixed: '#24005b'
  on-primary-fixed-variant: '#5429a7'
  secondary-fixed: '#e6e0ef'
  secondary-fixed-dim: '#c9c4d3'
  on-secondary-fixed: '#1c1a25'
  on-secondary-fixed-variant: '#484551'
  tertiary-fixed: '#ffdcc2'
  tertiary-fixed-dim: '#ffb77a'
  on-tertiary-fixed: '#2e1500'
  on-tertiary-fixed-variant: '#6d3a00'
  background: '#faf8fe'
  on-background: '#1b1b20'
  surface-variant: '#e3e2e7'
  hero-hp: '#4CAF50'
  monster-hp: '#E53935'
  gold-badge: '#D98200'
  xp-badge: '#1565C0'
  buff-badge: '#C77700'
  monster-stage: '#141318'
typography:
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '700'
    lineHeight: 28px
  app-bar-title:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '700'
    lineHeight: 24px
  card-title:
    fontFamily: Plus Jakarta Sans
    fontSize: 17px
    fontWeight: '700'
    lineHeight: 24px
  item-title:
    fontFamily: Plus Jakarta Sans
    fontSize: 15px
    fontWeight: '700'
    lineHeight: 22px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 15px
    fontWeight: '400'
    lineHeight: 22px
  body-regular:
    fontFamily: Plus Jakarta Sans
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 20px
  pill-label:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
  caption-meta:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 14px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

# FinQuest: Pahlawan Finansial — Design System (`DESIGN.md`)

## 1. Filosofi Visual & Arah Desain
FinQuest mengusung gaya **Clean Material 3 Gamified Finance** yang memadukan antarmuka pencatatan keuangan modern yang bersih (*soft-elevated cards*, sudut membulat `16px–20px`, tipografi *sans-serif* yang tegas) dengan elemen *2D Chibi RPG* (*Hero* berlapis dan *Monster Boros*).
- **Atmosfer:** Terang, rapi, ramah pengguna, dan modern dengan dominasi warna ungu kerajaan (*Royal Purple*) dan latar belakang abu-lavender lembut (*Soft Lavender Tint*).
- **Kontras Status Gamifikasi:** Elemen status game menggunakan kode warna semantik yang kontras di atas kartu putih: Hijau untuk **HP Hero**, Merah untuk **HP Monster Boros**, Kuning Emas untuk **Koin Gold**, Biru untuk **XP**, dan Kuning-Oranye untuk **Buff ATK**.
- **Integrasi Aset 2D Chibi:** Karakter *Pahlawan Hemat* (layered PNG transparan) dan *Monster Boros* (PNG transparan) ditempatkan di dalam bingkai bundar atau panggung arena berlatar kontras agar ilustrasi tetap tajam dan menonjol.

---

## 2. Palet Warna (`ColorScheme` & `GameColors`)

### 2.1 Warna Utama & Permukaan (Light Mode — Default)
| Token | Hex | Penggunaan |
| :--- | :--- | :--- |
| `primary` (Royal Purple) | `#5E35B1` | AppBar utama, ikon aktif, tombol aksi utama, aksen teks link |
| `onPrimary` | `#FFFFFF` | Teks dan ikon di atas AppBar / tombol ungu |
| `primaryContainer` | `#EDE7F6` | Latar banner info, pill indikator tab aktif, lingkaran ikon |
| `onPrimaryContainer` | `#4527A0` | Teks dan ikon di dalam kontainer lavender |
| `scaffoldBackground` | `#F4F2F8` | Latar belakang utama layar (abu-lavender sangat lembut) |
| `surfaceCard` | `#FAF8FD` | Permukaan kartu utama (Hero, Monster, Form, Item Toko, Berita) |
| `surfaceInput` | `#EFEBF5` | Latar kolom input (`Nominal Uang`, `Catatan`, `Search Bar`) |
| `textPrimary` | `#1C1B22` | Judul kartu, nama item, headline berita, angka nominal |
| `textSecondary` | `#6E6A7C` | Subjudul, deskripsi item, ringkasan berita, tanggal |
| `outlineSubtle` | `#E2DCEB` | Garis tepi halus pada tombol sekunder & search bar |

### 2.2 Warna Semantik Gamifikasi (`GameColors` Extension)
| Token | Fill Hex | Text / Accent Hex | Penggunaan |
| :--- | :--- | :--- | :--- |
| `heroHp` | `#4CAF50` | `#2E7D32` | Progress bar HP Hero & indikator pemulihan HP |
| `monsterHp` | `#E53935` | `#D32F2F` | Judul Monster Boros & progress bar HP Monster |
| `goldBadge` | `#FFF3D1` | `#D98200` | Pill badge Koin Emas (`$ 50`, `$ 15 Gold`) & harga item |
| `xpBadge` | `#E3F2FD` | `#1565C0` | Pill badge XP (`0 XP`) & ikon proteksi tameng |
| `buffBadge` | `#FFF4CC` | `#C77700` | Pill badge `+40 Buff ATK` / `+50 Buff ATK` & ikon petir |
| `monsterStageBg` | `#141318` | `#FFFFFF` | Panggung gelap membulat (`radius: 16`) tempat ilustrasi Monster |
| `buttonDisabled` | `#E0DCE6` | `#8E8A99` | Tombol `Kurang` saat Gold belum mencukupi harga item |

### 2.3 Dark Mode Tokens
| Token | Hex | Penggunaan |
| :--- | :--- | :--- |
| `primaryDark` | `#B39DDB` | Aksen utama pada mode gelap |
| `appBarDark` | `#311B92` | AppBar mode gelap |
| `scaffoldDark` | `#121117` | Latar utama mode gelap |
| `surfaceCardDark` | `#1E1C26` | Permukaan kartu mode gelap |
| `surfaceInputDark` | `#2A2735` | Latar input field mode gelap |

---

## 3. Tipografi (`Plus Jakarta Sans` / `Inter`)
Menggunakan font *sans-serif* geometris modern (**`Plus Jakarta Sans`**) di seluruh layar dengan dukungan `FontFeature.tabularFigures()` pada seluruh nominal Rupiah, HP, Gold, XP, dan timer.

| Gaya Teks | Ukuran | Ketebalan | Penggunaan |
| :--- | :--- | :--- | :--- |
| `appBarTitle` | `18 sp` | Bold (700) | Judul AppBar (`FinQuest: Arena Pertarungan`, dll.) |
| `cardTitle` | `17 sp` | Bold (700) | Nama Hero, Nama Monster, Judul Section (`Toko Perlengkapan`) |
| `itemTitle` | `15 sp` | Bold (700) | Judul berita, nama equipment/item toko |
| `bodyRegular` | `13 sp` | Regular (400) | Subjudul, deskripsi item, ringkasan berita |
| `captionMeta` | `11–12 sp` | Medium (500) | Label stat (`Koin Emas`), tanggal berita, progres persentase |
| `pillLabel` | `12 sp` | SemiBold (600) | Teks di dalam badge (`$ 50`, `0 XP`, `+40 Buff ATK`, tombol) |

---

## 4. Bentuk, Elevasi & Komponen UI

### 4.1 Kartu & Elevasi (*Soft-Elevated Cards*)
- **Border Radius Kartu:** `18 px` (tanpa garis tepi hitam tebal).
- **Bayangan (*Elevation Shadow*):** Soft drop shadow `BoxShadow(color: Color(0x142A1B4D), blurRadius: 12, offset: Offset(0, 4))`.
- **Padding Internal Kartu:** `16 px` di semua sisi; jarak vertikal antar kartu `14 px`.

### 4.2 Komponen Spesifik
1. **AppBar:** Tinggi `56 px`, warna solid `#5E35B1`, judul putih rata tengah (atau rata kiri dengan ikon aksi putih di kanan seperti tombol tukar/refresh).
2. **Progress Bar (HP Hero & HP Monster):** Tinggi `10 px`, sudut membulat penuh (`BorderRadius.circular(999)`), trek latar abu-abu lembut (`#E6E2EE`), label teks di atas kiri dan rasio angka di atas kanan (`100 / 100 HP (100%)`).
3. **Hero Avatar Container:** Lingkaran berdiameter `52 px` (di Arena) dan `64 px` (di Toko & Profil) dengan latar `#EDE7F6` yang merender tumpukan `Stack` PNG transparan (`body_default`, `armor`, `headgear`, `weapon`).
4. **Monster Stage Container:** Kotak membulat (`BorderRadius.circular(16)`), tinggi `170 px`, latar `#141318` (gelap kontras) dengan ilustrasi `monster_*.png` di tengahnya, dilengkapi tombol pill `Ganti` di pojok kanan atas kartu.
5. **Input Field:** Sudut membulat `14 px`, latar `#EFEBF5`, tanpa garis batas luar, dilengkapi ikon abu-abu gelap di sisi kiri (`Nominal Uang (Rp)`, `Catatan / Alasan`).
6. **Bottom Navigation Bar:** 3 tab utama (`Arena`, `Quest & Berita`, `Toko & Profil`) dengan indikator kapsul lavender `#EDE7F6` pada tab yang aktif.