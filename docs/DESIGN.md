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
| `goldBadge` | `#FFF3D1` | `#9A5B00` | Pill badge Koin Emas (`$ 50`, `$ 15 Gold`) & harga item |
| `xpBadge` | `#E3F2FD` | `#1565C0` | Pill badge XP (`0 XP`) & ikon proteksi tameng |
| `buffBadge` | `#FFF4CC` | `#A15C00` | Pill badge `+40 Buff ATK` / `+50 Buff ATK` & ikon petir |
| `monsterStageBg` | `#141318` | `#FFFFFF` | Panggung gelap membulat (`radius: 16`) tempat ilustrasi Monster |
| `buttonDisabled` | `#E0DCE6` | `#8E8A99` | Tombol `Kurang` saat Gold belum mencukupi harga item (komponen nonaktif, dikecualikan dari WCAG 1.4.3) |
| `savingAction` | `#2E7D32` | `#FFFFFF` | Tombol utama **Catat Tabungan** |
| `damageBadge` | `#C62828` | `#FFFFFF` | Pill umpan balik `Hero -N HP` di panggung monster |

### 2.3 Dark Mode Tokens
| Token | Hex | Penggunaan |
| :--- | :--- | :--- |
| `primaryDark` | `#B39DDB` | Aksen utama pada mode gelap |
| `appBarDark` | `#311B92` | AppBar mode gelap |
| `scaffoldDark` | `#121117` | Latar utama mode gelap |
| `surfaceCardDark` | `#1E1C26` | Permukaan kartu mode gelap |
| `surfaceInputDark` | `#2A2735` | Latar input field mode gelap |
| `textSecondaryDark` | `#B3AEC2` | Subjudul & label sekunder mode gelap |
| `outlineDark` | `#3A3649` | Garis tepi halus mode gelap |

`GameColors.dark()` memakai varian terang dari warna semantik agar tetap terbaca di kartu gelap: `heroHp` `#66BB6A`/`#A5D6A7`, `monsterHp` `#EF5350`/`#FF8A80`, `goldBadge` `#3D3014`/`#FFD54F`, `xpBadge` `#162B45`/`#90CAF9`, `buffBadge` `#3D2E12`/`#FFCA28`, `savingAction` `#66BB6A`/`#121117`, `damageBadge` `#FF8A80`/`#121117`.

### 2.4 Kontras WCAG (terverifikasi `app/test/design_system_test.dart`)
Semua pasangan teks berikut wajib `>= 4.5:1` di Light **dan** Dark mode; test otomatis gagal jika token diubah di bawah ambang ini.

| Pasangan (teks / latar) | Light | Dark |
| :--- | :--- | :--- |
| `onPrimary` / `primary` | 8.02 | 7.84 |
| `goldBadge` text / fill | 4.91 | 9.12 |
| `buffBadge` text / fill | 4.71 | 8.59 |
| `xpBadge` text / fill | 5.03 | 8.19 |
| `savingAction` text / fill | 5.13 | 7.94 |
| `damageBadge` text / fill | 5.62 | 8.23 |
| `textSecondary` / `surfaceCard` | 4.96 | 7.80 |

> **Revisi v6.1:** `goldBadge` (`#D98200`, 2.66:1) dan `buffBadge` (`#C77700`, 3.14:1) diturunkan kecerahannya, serta tombol **Catat Tabungan** tidak lagi memakai teks putih di atas `heroHp` fill `#4CAF50` (2.78:1). Status tidak pernah disampaikan dengan warna saja: chip kategori memakai tanda centang, banner overage memakai ikon peringatan + teks.

---

## 3. Tipografi (`Plus Jakarta Sans`)
Menggunakan font *sans-serif* geometris modern (**`Plus Jakarta Sans`**) di seluruh layar dengan dukungan `FontFeature.tabularFigures()` pada seluruh nominal Rupiah, HP, Gold, XP, dan timer.

**Offline (NFR2):** Bobot `Regular` (400), `Medium` (500), `SemiBold` (600), dan `Bold` (700) dibundel sebagai `app/assets/google_fonts/PlusJakartaSans-*.ttf` (lisensi SIL OFL 1.1, `OFL.txt`). `main.dart` menyetel `GoogleFonts.config.allowRuntimeFetching = false`, sehingga `google_fonts` hanya memuat dari aset dan tidak pernah mengunduh font saat runtime.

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
3. **Hero Avatar Container:** Lingkaran berdiameter `52 px` (di Arena) dengan latar `#EDE7F6`; di kartu Toko & Profil avatar tampil `200 px` di tengah tanpa lingkaran (`showBackground: false`). Keduanya merender tumpukan `Stack` PNG transparan (`body_default`, `armor`, `headgear`, `weapon`). Karena aset bergaya ilustrasi *2D Chibi* (bukan *pixel art*), sprite Hero dan Monster dirender dengan `FilterQuality.medium` dan `errorBuilder` fallback ikon.
4. **Monster Stage Container:** Kotak membulat (`BorderRadius.circular(16)`), tinggi `170 px`, latar `#141318` (gelap kontras) dengan ilustrasi `monster_*.png` di tengahnya, dilengkapi tombol pill `Ganti` di pojok kanan atas kartu.
5. **Input Field:** Sudut membulat `14 px`, latar `#EFEBF5`, tanpa garis batas luar, dilengkapi ikon abu-abu gelap di sisi kiri (`Nominal Uang (Rp)`, `Catatan / Alasan`).
6. **Bottom Navigation Bar:** 3 tab utama (`Arena`, `Quest & Berita`, `Toko & Profil`) dengan indikator kapsul lavender `#EDE7F6` pada tab yang aktif. *Riwayat* dibuka dari Toko & Profil (*"Lihat Semua >"*), bukan tab terpisah.
7. **Touch Target & Layout:** Semua tombol minimal `48x48 dp` (pill `Ganti` 34 dp secara visual dengan `MaterialTapTargetSize.padded`). Setiap layar dibungkus `ResponsiveBody` (maks. `600 dp`, rata tengah) dan form Arena berada di dalam `SingleChildScrollView` agar aman saat keyboard terbuka di `360x640 dp`.
8. **HUD Pahlawan (`HeroBattleHud`, di dalam kartu pertarungan Arena):** Pill `Lv. N` (`primary`/`onPrimary` + ikon medali) dan nama Hero, bar *"HP Pahlawan"* (`heroHpFill`, ikon hati; label *"Kritis"* + ikon peringatan saat HP <= 25%), bar EXP `8 px` (*"EXP ke Lv. N+1"*, `xpBadge`), lalu chip `+N ATK` (`primaryContainer`), `Tameng N%` (`xpBadge`), dan `+N Buff` (`buffBadge`) atau *"Tanpa Buff"* (`surfaceInput`). Di bawahnya pemisah pill *"VS"* (`damageBadgeFill`/`onDamageBadge`).
   * **HP Monster (`MonsterHpSection`):** Bar *"HP Monster"* berwarna `monsterHpFill` (merah, bukan `primary`) dengan ikon hama, diikuti baris bendera *"Kalahkan dengan tabungan Rp X"* di mana `X = max(1, hp - attackBuff - equipmentBonusAtk) * 1000` (`MonsterHpSection.savingNeeded`, konsisten dengan rumus damage `GameRules`). Tombol akhir petualangan berlabel *"Mulai Petualangan Baru"* (`FR4`).
9. **Strip Perjalanan Monster:** 3 lingkaran (`24 px`, aktif `30 px`) terhubung garis 2 px: sudah kalah = `savingAction` + ikon centang, sedang dilawan = `primary` + ikon pedang, belum dilawan = `surfaceInput` + ikon gembok, diikuti label *"Monster N dari 3"*.
10. **Umpan Balik Pertarungan (`BattleFeedbackPill`):** Pill di atas panggung muncul dengan animasi *scale* `320 ms` (`easeOutBack`; nonaktif saat *reduce motion*). Serangan = `buffBadge`/`buffBadgeText` + ikon petir; damage Hero = `damageBadgeFill`/`onDamageBadge` + ikon hati patah (menggantikan teks putih di atas `monsterHpFill` yang hanya 4.23:1).
11. **Form Arena (alur sederhana):** Urutan atas ke bawah: toggle *Tabungan*/*Pengeluaran* -> pertanyaan *"Berapa yang kamu tabung?"* / *"Berapa yang kamu belanjakan?"* dengan kolom nominal besar dan 4 tombol cepat sejajar (`+5rb`, `+10rb`, `+25rb`, `+50rb`, target sentuh 48 dp) di kedua mode -> (khusus Pengeluaran) *"Untuk apa?"* berupa 5 `ChoiceChip` ikon + label yang terlihat semua (`Wrap`, tanpa sheet; terpilih = `primaryContainer`) dan `DailyBudgetMeter` *"Batas hari ini"* -> pilihan dompet -> catatan -> banner pratinjau -> tombol kirim. Meter memakai bar bertumpuk (terpakai = warna penuh, nominal yang sedang diketik = alpha 35%) dengan status ikon + teks: *"Aman"* (ikon centang, `heroHpText`), *"Hampir Habis"* (>= 80%, ikon jam pasir, `buffBadgeText`), *"Lewat Batas"* (> 100%, ikon peringatan, `monsterHpText`). Nominal di banner memakai spasi tak-putus agar `Rp 35.000` tidak terpotong baris. Trek progress Dark Mode `progressTrack` = `#4A4460` agar bar EXP 0% tetap terlihat.
12. **Badge Quest di Navigasi:** `Badge` `primary`/`onPrimary` pada ikon tab *Quest & Berita* menampilkan sisa klaim artikel hari ini (disembunyikan saat 0), dengan tooltip Indonesia.
13. **Palet Kartu Dompet (`AppColors.walletPalette`):** 8 preset warna kartu (`blue` `#1565C0`/`#0D47A1`, `green` `#2E7D32`/`#1B5E20`, `amber` `#B45309`/`#92400E`, `pink` `#C2185B`/`#880E4F`, `purple` `#7B1FA2`/`#5E35B1`, `cyan` `#0E7490`/`#155E75`, `slate` `#475569`/`#334155`, `teal` `#0F766E`/`#115E59`) dengan teks putih (`>= 4.5:1` di Light & Dark mode, terverifikasi oleh `app/test/design_system_test.dart`).
