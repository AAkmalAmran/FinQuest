# FinQuest: Pahlawan Finansial

Aplikasi mobile pelacak keuangan berbasis RPG (*Budget Survival*) dengan arsitektur **offline-first (Flutter + SQLite)** dan dukungan **opsional cloud backup/restore (Express.js + MySQL)**.

Dikembangkan untuk Tugas Besar **Pengembangan Aplikasi Bergerak (BBK4DBB3)** P13–P15.

---

## Konsep & Fitur Utama

Pemain berperan sebagai **Pahlawan Hemat** yang melawan **Monster Boros** (*Monster Kopi Susu Mahal*, *Monster Belanja Impulsif*, *Monster Ongkir Makanan*):

| # | Fitur | Mode | Ringkasan |
| :--- | :--- | :--- | :--- |
| **F1** | **Arena (Log + Battle)** | Offline (SQLite) | Catat tabungan untuk menyerang monster & memulihkan HP; pengeluaran melebihi batas harian melukai Hero |
| **F2** | **Daily Budget & Reminder** | Offline (SQLite) | Batas pengeluaran harian per kategori (`food`, `transport`, `entertainment`, `shopping`, `other`), progres bar, regenerasi +25 HP/hari, dan pengingat 20:00 WIB |
| **F3** | **History & Full CRUD** | Offline (SQLite) | Daftar 100 transaksi terbaru, detail, edit, dan hapus dengan dialog konfirmasi + *Urungkan* (undo) |
| **F4** | **Daily Mission (Quest)** | Online (NewsAPI) | Baca hingga 3 berita bisnis/hari (timer 10 detik) untuk mendapatkan buff serangan `+50 ATK` (maks +150) |
| **F5** | **Account & Cloud Sync** | Opsional Online (Express + MySQL) | Daftar/masuk opsional dari Profil untuk mencadangkan (*Backup*) dan memulihkan (*Restore*) snapshot SQLite |
| **F6** | **Avatar Shop & Layered Hero** | Offline (SQLite) | Tukarkan `Gold` untuk membeli & memasang perlengkapan kosmetik (`hair`, `headgear`, `armor`, `weapon`) pada *layered pixel avatar* |

---

## Struktur Direktori (Monorepo)

```text
FinQuest/
├── README.md                          # Panduan utama proyek (file ini)
├── app/                               # Aplikasi mobile Flutter (Android utama)
├── server/                            # REST API opsional (Express.js + MySQL)
└── docs/                              # Dokumen spesifikasi & arsitektur
    ├── PRD.md                         # Product Requirement Document & AI Guardrails
    ├── DESIGN.md                      # Sistem desain Material 3, palette & kontras WCAG
    ├── team-division.md               # Pembagian tugas, kepemilikan file & branch Git
    ├── requirements/
    │   ├── fr.md                      # Functional Requirements (FR1–FR15)
    │   └── nfr.md                     # Non-Functional Requirements (NFR1–NFR9)
    └── architecture/
        ├── erd.md                     # Skema SQLite lokal (finquest.db) & MySQL server
        ├── api-contracts.md           # Kontrak REST API & integrasi NewsAPI
        └── sequence-diagrams.md       # Diagram alur eksekusi end-to-end
```

---

## Cara Menjalankan

### 1. Server Backend Opsional (`server/` — Express.js + MySQL)

Hanya diperlukan jika ingin menggunakan fitur **F5 (Akun & Cloud Sync)**. Aplikasi tetap berjalan penuh secara offline tanpa server.

```bash
cd server
npm install
cp .env.example .env   # Isi DB_HOST, DB_USER, DB_PASS, DB_NAME, JWT_SECRET
# Import skema database dari server/database/schema.sql ke MySQL
npm run dev            # Berjalan di http://localhost:8000
```

### 2. Aplikasi Flutter (`app/`)

Pastikan Flutter SDK sudah terinstal, lalu pasang dependensi yang dikunci di `docs/PRD.md`:

```bash
cd app
flutter pub add provider sqflite path http intl flutter_secure_storage flutter_local_notifications timezone cached_network_image
```

Jalankan aplikasi (Android Emulator menggunakan `10.0.2.2`, perangkat fisik gunakan IP Wi-Fi laptop):

```bash
flutter run \
  --dart-define=API_URL=http://10.0.2.2:8000 \
  --dart-define=NEWS_API_KEY=YOUR_NEWS_API_KEY
```

### 3. Verifikasi & Release Build

```bash
# Analisis statis & unit test
flutter analyze
flutter test

# Cek performa (profile mode)
flutter run --profile \
  --dart-define=API_URL=http://10.0.2.2:8000 \
  --dart-define=NEWS_API_KEY=YOUR_NEWS_API_KEY

# Build release AAB terobfuskasi
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols \
  --dart-define=API_URL=https://your-api-or-lan-ip \
  --dart-define=NEWS_API_KEY=YOUR_NEWS_API_KEY
```

---

## Pembagian Tugas Tim (5 Anggota)

Detail lengkap kepemilikan file, fase integrasi, dan aturan Git tersedia di [`docs/team-division.md`](docs/team-division.md).

| Anggota | Peran | Ruang Lingkup Utama | Branch |
| :--- | :--- | :--- | :--- |
| **Member 1** | Backend, Database, Sync, Auth UI & Release | `server/`, `DatabaseHelper`, `TokenStorage`, `AuthApiService`, `SyncApiService`, `LoginScreen`, `RegisterScreen`, `CloudSyncCard`, release Android | `feat/server-auth-release` |
| **Member 2** | Game Mechanics, NewsAPI & Quest UI | `game_rules.dart`, `avatar_catalog.dart`, core models, `GameStore`, `NewsService`, `QuestScreen`, unit test | `feat/game-logic-quest` |
| **Member 3** | Design System, Navigation & Arena UI | `main.dart`, `app_theme.dart`, formatters/validators, `MainNavigationScreen`, `ArenaScreen`, `HeroAvatar`, `HpBar`, `ResponsiveBody`, aset gambar | `feat/theme-arena-ui` |
| **Member 4** | History & Full CRUD UI | `HistoryScreen`, `TransactionDetailScreen`, `TransactionEditScreen`, uji responsivitas & keyboard overflow | `feat/history-crud-ui` |
| **Member 5** | Profile, Daily Budget & Notifications | `NotificationService` (20:00 WIB), `ProfileScreen`, `BudgetSettingsSheet`, `AvatarShopSheet`, QA lintas perangkat | `feat/profile-budget-notif` |

---

## Catatan Keamanan & Batasan

* **Autentikasi:** Token JWT disimpan hanya di `flutter_secure_storage`, dan server menentukan kepemilikan data murni dari token terverifikasi.
* **Penyimpanan Lokal Guest:** Menghapus instalasi aplikasi akan menghapus `finquest.db`. Gunakan fitur **Cadangkan ke Server** di tab Profil untuk menyimpan data lintas perangkat.
* **Known Limitation (`NEWS_API_KEY`):** Menyuplai `NEWS_API_KEY` melalui `--dart-define` menjaga key tidak masuk ke Git, tetapi nilai yang sudah dikompilasi tetap dapat diekstrak dari berkas APK (dicatat sebagai batasan yang diketahui untuk tinjauan keamanan P14).
