# User Flow — FinQuest: Pahlawan Finansial (v6.0)

This document describes the screen-to-screen navigation flows (*User Flow*) for all five core MVP features of **FinQuest: Pahlawan Finansial**, built on an **SQLite Offline-First** architecture with **Optional MySQL Cloud Sync**.

> **Language convention:** Documentation and technical identifiers are in English, while exact in-app UI labels (buttons, SnackBars, dialogs) are quoted in Indonesian per `PRD.md` v6.0.

---

## 1. Main Navigation Overview

The application uses an **Offline-First Guest Mode** approach: upon launch, the user lands directly on the **Arena** screen without being forced to register or log in. Primary navigation uses a Material 3 `NavigationBar` at the bottom of the screen with 3 main tabs (kept alive with `IndexedStack`; returning to the app triggers the daily rollover check):

1. **Arena** (`ArenaScreen`) — Log savings/expenses and battle *Monster Boros*.
2. **Quest & Berita** (`QuestScreen`) — Daily financial literacy mission reading business news (NewsAPI) to claim attack buffs.
3. **Toko & Profil** (`ProfileScreen`) — Hero statistics, inline equipment shop, and daily spending limits, with a unified header whose Settings icon opens **Pengaturan** (`SettingsScreen`).

**Pengaturan** (`SettingsScreen`) is pushed from the Settings icon on **Toko & Profil** or from the avatar menu in **Arena**, **Riwayat**, and **Quest**. It contains display theme settings (**Sistem / Terang / Gelap**), the 20:00 WIB daily reminder toggle, and optional account & cloud backup/restore.

**Riwayat / History** (`HistoryScreen`) is not a bottom tab: it is pushed from **Toko & Profil** via *"Lihat Semua >"* to browse the latest 100 transactions, view details, edit, and delete (with *Undo*).

---

## 2. Global User Flow Diagram (Mermaid)

The following diagram illustrates the end-to-end user journey from app launch across all five MVP features (F1–F5):

```mermaid
flowchart TD
    %% Styling
    classDef screen fill:#e8f5e9,stroke:#2f6b3f,stroke-width:2px,color:#1b4332
    classDef sheet fill:#fff8e1,stroke:#f59e0b,stroke-width:2px,color:#78350f
    classDef action fill:#e3f2fd,stroke:#1976d2,stroke-width:1.5px,color:#0d47a1

    Start((Launch App)) --> Init["Load Local SQLite\n(finquest.db) & Daily Rollover"]:::action
    Init --> Nav["Bottom Navigation Bar\n(Default: Arena)"]:::screen

    %% F1: Arena
    Nav --> Arena["F1: Arena (Log & Battle)"]:::screen
    Arena -->|"Enter amount +\nTap 'Catat Tabungan'"| SaveAct(["Attack Monster,\n+Gold / +EXP / +Hero HP"]):::action
    SaveAct --> CheckWin{"Monster HP = 0?"}
    CheckWin -->|"Yes"| WinDialog["Victory Dialog\n(+50 Gold, +50 EXP)"]:::sheet
    WinDialog --> Arena
    CheckWin -->|"No"| Arena

    Arena -->|"Enter amount & category +\nTap 'Catat Pengeluaran'"| CheckBudget{"Exceeds\ndaily limit?"}
    CheckBudget -->|"No"| SafeExp(["Logged Normally +\nRemaining Limit SnackBar"]):::action
    SafeExp --> Arena
    CheckBudget -->|"Yes"| Penalty(["Hero HP Decreases,\nMonster Heals"]):::action
    Penalty --> CheckHP{"Hero HP = 0?"}
    CheckHP -->|"Yes"| LevelDown["Level-Down Dialog\n(Hero HP Refilled)"]:::sheet
    LevelDown --> Arena
    CheckHP -->|"No"| Arena

    %% F3: History & Full CRUD
    Profile -->|"Tap 'Lihat Semua >'"| History["F3: History (Riwayat)"]:::screen
    History -->|"Tap transaction item"| Detail["Transaction Detail"]:::screen
    Detail -->|"Tap 'Ubah'"| Edit["Edit Transaction Form"]:::screen
    Edit -->|"Tap 'Simpan'"| History
    Detail -->|"Tap 'Hapus'"| ConfirmDel["Delete Confirmation Dialog"]:::sheet
    ConfirmDel -->|"Confirm Delete"| Deleted(["Return to History +\nSnackBar 'Urungkan' (Undo)"]):::action
    Deleted -.->|"Tap 'Urungkan'"| RestoreTx(["Re-insert Record\ninto SQLite"]):::action
    RestoreTx -.-> History

    %% F4: Daily Quest
    Nav --> Quest["F4: Daily Quest (News)"]:::screen
    Quest -->|"Tap news card"| Reader["Article Reader Bottom Sheet\n(Scroll to the End)"]:::sheet
    Reader -->|"Read to the end +\nTap 'Klaim Buff'"| Buff(["+50 Attack Buff\n(Max 3/day, cap +150)"]):::action
    Buff --> Quest
    Quest -->|"Tap 'Main Sekarang'"| Slash["Tebas Godaan\n(60-second mini-game)"]:::screen
    Slash -->|"First round of the day,\n5+ correct cards"| Buff

    %% F2 & F5: Profile
    Nav --> Profile["F2 & F5: Profile & Settings"]:::screen
    Profile -->|"Tap 'Atur Batas Harian'"| BudgetSheet["Daily Budget Bottom Sheet\n(5 Categories)"]:::sheet
    BudgetSheet -->|"Tap 'Simpan'"| Profile
    Profile -->|"Toggle 20:00 WIB Reminder"| NotifDialog["Permission Explanation &\nAndroid System Dialog"]:::sheet
    NotifDialog --> Profile
    Profile -->|"Tap 'Masuk / Daftar' (Optional)"| Auth["Login / Register Screen"]:::screen
    Auth -->|"Success (Store Token)"| Profile
    Profile -->|"Tap 'Cadangkan' / 'Pulihkan'"| Sync(["Manual JSON Sync\nto/from MySQL Server"]):::action
    Sync --> Profile
```

---

## 3. Detailed User Flows by MVP Feature

### F1: Battle Arena (*Log & Battle*) — *Offline (SQLite)*
* **Saving Flow:**
  `[Arena] → enter Amount & Description (optional) → tap "Catat Tabungan" → validate amount > 0 → commit to SQLite → Monster HP decreases, Hero HP/Gold/EXP increase → show battle result SnackBar → (if Monster HP = 0) show Victory Dialog → advance to next monster or show "Mulai Petualangan Baru" card.`
* **Expense Flow (*Budget Survival*):**
  `[Arena] → enter Amount, select Category, & Description → preview remaining daily limit → tap "Catat Pengeluaran" → commit to SQLite → if within limit: show remaining budget SnackBar; if over limit: Hero HP decreases & Monster heals → (if Hero HP = 0) show Level-Down Dialog & refill Hero HP to 100.`

### F2: Daily Budget & Reminder — *Offline (SQLite)*
* **Edit Daily Limits Flow:**
  `[Profile] → review 5 category progress bars → tap "Atur Batas Harian" → (Budget Settings Bottom Sheet) → update limits (minimum Rp 1.000) → tap "Simpan" → persist to SQLite → return to [Profile] + confirmation SnackBar.`
* **Theme Mode Flow (*Sistem / Terang / Gelap*):**
  `[Profile header Settings icon or Avatar Menu → Pengaturan] → [Settings] → select "Sistem", "Terang", or "Gelap" in "Tema Tampilan" → persist theme_mode locally in SQLite → app theme updates immediately (device-local preference).`
* **Daily Reminder Flow (20:00 WIB):**
  `[Settings] → toggle "Pengingat Harian (20:00 WIB)" ON → (Permission Explanation Dialog) → tap "Izinkan" → (Android 13+ System Permission Dialog) → if granted: schedule daily 20:00 WIB reminder; if denied: keep toggle OFF + show info SnackBar while app remains fully usable.`

### F3: History & Full CRUD — *Offline (SQLite)*
* **View & Edit Flow (*Read & Update*):**
  `[History] → tap a transaction item → [Transaction Detail] → tap "Ubah" → [Edit Transaction Form] (modify amount/description/category) → tap "Simpan" → update SQLite & budget totals (without recalculating past battle effects) → return to [History] + "Transaksi diperbarui" SnackBar.`
* **Delete & Undo Flow (*Delete & Undo*):**
  `[History] → tap item → [Transaction Detail] → tap "Hapus" → (Delete Confirmation Dialog) → confirm → delete from SQLite → return to [History] + "Transaksi dihapus" SnackBar with "Urungkan" action → (optional) tap "Urungkan" to re-insert the exact record.`

### F4: Daily Quest (Financial Articles) — *Offline (optional NewsAPI)*
* **Read & Claim Buff Flow:**
  `[Quest] → load the daily FinQuest edition (or NewsAPI headlines when a key is set; on error: message + "Coba Lagi" button) → tap a news card → (Article Reader Bottom Sheet) → scroll to the end of the article → "Klaim Buff" button becomes enabled → tap "Klaim Buff" → save claim & rewards to SQLite → close sheet + show reward dialog.`
* **Tebas Godaan Flow:**
  `[Quest] → tap "Main Sekarang" → intro & rules → tap "Mulai" → swipe left to slash wants / right to pay for needs for 60 seconds → result with rank & traps → first eligible round of the day: save claim & show reward dialog → "Main Lagi" or "Kembali ke Quest".`

### F5: Account & Cloud Sync — *Optional Online (MySQL)*
* **Optional Authentication Flow:**
  `[Settings] → Account & Backup card → tap "Masuk" / "Daftar Akun" → [Login / Register Screen] → submit credentials to laptop REST API → store Bearer token in flutter_secure_storage → return to [Settings] (Backup & Restore buttons appear).`
* **Manual Backup & Restore Flow:**
  * **Backup:** `[Settings] → tap "Cadangkan ke Server" → export all SQLite tables to JSON → POST /api/v1/sync/backup → display last backup timestamp.`
  * **Restore:** `[Settings] → tap "Pulihkan dari Server" → (Overwrite Confirmation Dialog) → GET /api/v1/sync/restore → overwrite all SQLite tables in a single atomic transaction (preserving local theme_mode) → reload all tabs.`
  * **Logout:** `[Settings] → tap "Keluar" → revoke & clear local token (local SQLite data stays intact) → return to Guest Mode.`

---

## 4. Text Flow Summary (*ASCII Flow*)

This compact text summary can be copied directly into proposals or presentation slides:

```text
[Launch App] ──> [Arena (Default)]
  ├── Fill form + [Catat Tabungan] ──> Attack Monster (+Gold/EXP/HP) ──(Monster HP = 0)──> (Victory Dialog) ──> [Arena]
  └── Fill form + [Catat Pengeluaran] ──> Check Daily Limit ──(overage)──> Hero HP Loss ──(HP = 0)──> (Level-Down Dialog) ──> [Arena]

[Profile] ──Lihat Semua >──> [History] ──tap item──> [Detail] ──┬── Ubah ──> [Edit Form] ──Simpan──> [History]
                                                                └── Hapus ──> (Confirm Dialog) ──> [History] + SnackBar "Urungkan"

[Quest] ──tap article──> (Reader Bottom Sheet) ──scroll to end & Klaim Buff──> [Quest] (+50 Attack Buff)

[Profile] ──┬── [Atur Batas Harian] ──> (Budget Bottom Sheet) ──Simpan──> [Profile]
            ├── Toggle 20:00 WIB Reminder ──> (Permission Dialog) ──> [Profile]
            └── Account (Optional) ──> [Login / Register] ──> [Profile] ──> [Cadangkan] / [Pulihkan] (MySQL Server)
```

---

## 5. Screen-to-File Mapping

| Screen / UI Component | File Path (`app/lib/`) | Feature |
| :--- | :--- | :--- |
| Main Navigation (4-tab + `+`) | `screens/main_navigation_screen.dart` | Global |
| Battle Arena & Input Form | `screens/arena/arena_screen.dart` (+ `screens/arena/widgets/*`) | F1 |
| Transaction History List | `screens/history/history_screen.dart` | F3 |
| Transaction Detail | `screens/history/transaction_detail_screen.dart` | F3 |
| Edit Transaction | `screens/history/transaction_edit_screen.dart` | F3 |
| Daily Quest & Reader Sheet | `screens/quest/quest_screen.dart` | F4 |
| Tebas Godaan Mini-game | `screens/quest/game/slash_game_screen.dart` | F4 |
| Profile & Budgets | `screens/profile/profile_screen.dart` | F2, F5 |
| Settings (Theme, Reminder & Cloud Sync) | `screens/settings/settings_screen.dart` | F2, F5 |
| Login & Register (Optional) | `screens/auth/login_screen.dart`, `screens/auth/register_screen.dart` | F5 |