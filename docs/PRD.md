# Product Requirement Document (PRD) — v6.0 (SQLite Offline-First + Optional Express/MySQL Sync)

## FinQuest: Pahlawan Finansial (Mobile Application)

> **Revision summary (v5.2 → v6.0):**
>
> * **Offline-First Guest Mode (SQLite):** Replaced Firebase Auth/Firestore with local **SQLite (`sqflite`)** as the primary database. Users open the app directly into the Arena and use all core features offline without creating an account.
> * **Optional Cloud Backup/Restore (Express.js + MySQL):** Account registration/login is optional (accessed from Profile). Authenticated users store their Bearer token in `flutter_secure_storage` and trigger manual **Cadangkan (Backup)** and **Pulihkan (Restore)** to/from the team's local **Express.js + MySQL** server.
> * **Monorepo Layout:** Organized into a single repository (`FinQuest/`) containing `app/` (Flutter), `docs/` (PRD, Design, Requirements, Architecture, Team Division), and `server/` (Express.js REST API + MySQL).

---

## 1. Document Index

| Document | Scope |
| :--- | :--- |
| `README.md` | Root guide: how to run `app/` and `server/`, folder overview, team division |
| `docs/PRD.md` (this file) | Product overview, AI guardrails, monorepo structure, game math |
| `docs/DESIGN.md` | Clean Material 3 Gamified Finance palette (Royal Purple / Soft Lavender), typography, & `GameColors` |
| `docs/team-division.md` | Detailed 5-person role assignment, file ownership, Git branches, & weekly milestones |
| `docs/requirements/fr.md` | Functional requirements (`FR1–FR15`) and acceptance criteria |
| `docs/requirements/nfr.md` | Non-functional requirements (`NFR1–NFR9`), security/performance checklist, verification commands |
| `docs/architecture/erd.md` | Local SQLite schema (`finquest.db`) and Server MySQL schema |
| `docs/architecture/api-contracts.md` | Express REST API contracts (Auth, Backup/Restore) and NewsAPI integration |
| `docs/architecture/sequence-diagrams.md` | End-to-end Mermaid sequence diagrams |

---

## 2. Product Overview

* **App Name:** FinQuest: Pahlawan Finansial
* **Platform:** Flutter (Android primary) + Optional Express.js/MySQL local backend
* **Academic Context:** Pengembangan Aplikasi Bergerak (BBK4DBB3) Tugas Besar P13–P15.
* **Target Users & Problem:** University students and young adults (18–25) who struggle to log daily expenses consistently and stick to spending limits.
* **Core Concept (*Budget Survival*):** Saving damages "Monster Boros" and heals the hero; spending **beyond self-set daily limits** hurts the hero (level-down at 0 HP) and heals the monster; reading finance news grants attack buffs.

### Core Features (MVP — 5 Features)

| # | Feature | Mode | Summary |
| :--- | :--- | :--- | :--- |
| F1 | **Arena (Log + Battle)** | Offline (SQLite) | Log savings/expenses by category; monster battle; hero HP & level-down |
| F2 | **Daily Budget & Reminder** | Offline (SQLite) | Per-category daily limits, progress bars, +25 HP/day regen, 20:00 WIB reminder |
| F3 | **History & Full CRUD** | Offline (SQLite) | List, detail, edit, and delete (with confirmation + *Urungkan* undo) |
| F4 | **Daily Mission (News)** | Online / Offline Fallback | Complete up to 3 daily steps (read articles to the end or play the *Tebas Godaan* mini-game) for +50 Buff ATK, a daily chest, and streak bonuses; live search & Indonesian fallback |
| F5 | **Account & Cloud Sync** | Offline Mock / Optional Express | Local offline mock auth & JSON snapshot Backup/Restore in Profile (ready for Express + MySQL) |
| F6 | **Avatar Shop & Layered Hero** | Offline (SQLite) | Spend Gold in Profile on 9 equipment items (`armor`, `headgear`, `weapon`) with Bonus ATK & Shield% |
| F7 | **Wallets (Dompet / Rekening)** | Offline (SQLite) | Manage up to 10 wallets with initial balance, icon, color, and *Saldo Utama* toggle; select source wallet when logging savings/expenses |

### Low-Fidelity Wireframes

```text
ARENA (Default Start Screen)        QUEST & BERITA                TOKO & PROFIL
┌────────────────────────┐    ┌────────────────────────┐    ┌────────────────────────┐
│ [Avatar] Pahlawan Lv 3 │    │ Quest Harian (0/3)     │    │ [Avatar] Stats & ATK   │
│ HP Hero ████████░░ 100 │    │ [Cari berita/tips... ] │    │ Toko Equipment (Inline)│
│ ┌────────────────────┐ │    │ ┌────────────────────┐ │    │ Riwayat Terakhir (5)   │
│ │   (monster stage)  │ │    │ │ Berita Literasi    │ │    │ [Lihat Semua >]        │
│ │ Monster Kopi Susu  │ │    │ │        [+50 Buff]  │ │    │ Anggaran Harian (5 kat)│
│ │ HP ██████░░░ 210   │ │    │ └────────────────────┘ │    │ Pengingat Harian  [⏻]  │
│ └────────────────────┘ │    │ (scroll -> Klaim)      │    │ Akun & Cadangan (Mock) │
│ Pencatatan Keuangan    │    └────────────────────────┘    └────────────────────────┘
│ [Nominal Uang (Rp)   ] │
│ [Catatan / Alasan    ] │           [Arena | Quest & Berita | Toko & Profil]
│ [Kategori Chips      ] │
│ [Catat Tabungan][Keluar│
└────────────────────────┘
```

---

## 3. Strict Guardrails for AI Coding Assistants

1. **State Management (`ChangeNotifier` + `provider` ONLY — P12 architecture):** Use a single `GameStore extends ChangeNotifier` (`app/lib/providers/game_store.dart`). FORBIDDEN: `bloc`, `riverpod`, `get`, `mobx`, extra `ChangeNotifier` classes, or global mutable state. Read reactively via `context.select<GameStore, T>(...)` or `Selector` in `build()`; call actions via `context.read<GameStore>().method()` in callbacks. Keep local UI state (`TextEditingController`, `_isSubmitting`, tab index, `Timer`) in `StatefulWidget` + `setState()`.
2. **Storage & Backend Boundaries:**
   * Primary local DB: **`sqflite` + `path`** (`app/lib/services/database_helper.dart`).
   * Offline-first Sync Stub (`app/lib/services/sync_service.dart` — `MockSyncService`) exports/imports local JSON snapshots (`finquest_mock_cloud_backup.json`), ready to be swapped with Express.js + MySQL REST endpoints.
   * FORBIDDEN: `firebase_*`, `cloud_firestore`, `hive`, `isar`, `drift`, `shared_preferences`.
   * Only `app/lib/services/*.dart` may import `sqflite`, `http`, or `flutter_local_notifications`. **Only `GameStore`** calls `DatabaseHelper`, `SyncService`, and `NotificationService`.
3. **Atomic Write-Through (SQLite):** Every multi-table mutation (e.g., saving + monster HP + character stats) MUST run inside `db.transaction(...)`. Update SQLite first, then update in-memory state in `GameStore` (copy-on-change) and call `notifyListeners()`.
4. **Locked Dependencies:**
   * **Flutter (`app/pubspec.yaml`):** `flutter`, `provider`, `sqflite`, `path`, `http`, `intl`, `google_fonts`, `flutter_local_notifications`, `timezone`, `cached_network_image`.
   * **Express Server (`server/package.json`):** `express`, `mysql2`, `bcryptjs`, `jsonwebtoken`, `dotenv`, `cors`.
5. **Single Source of Theme & Game Math:**
   * All colors, light/dark `ThemeData`, and `GameColors` `ThemeExtension` live ONLY in `app/lib/core/theme/app_theme.dart` (per `docs/DESIGN.md`). Never hardcode `Color(0x...)` or `Colors.xyz` in widgets.
   * All game formulas live ONLY in `app/lib/providers/game_rules.dart`.
6. **Layout & Language:** Wrap every screen in `ResponsiveBody` (max width 600, centered). Every form screen/sheet must be scrollable (`SingleChildScrollView`; bottom sheets use `isScrollControlled: true` + `viewInsets.bottom`). Keep widgets ≤ ~150 lines. Code, comments, enums, and DB/JSON keys are **English**; all UI strings and API error messages are **Indonesian**.
7. **Secrets & Server URL:** Never hardcode API keys or server IPs. Inject via `--dart-define`:
   * `API_URL` (default `http://10.0.2.2:8000`)
   * `NEWS_API_KEY` (optional; Quest uses bundled articles without it)

### Install & Run Commands (Monorepo)

```bash
# 1. Run Express.js + MySQL backend (optional sync server)
cd server
npm install
cp .env.example .env   # fill DB_HOST, DB_USER, DB_PASS, DB_NAME, JWT_SECRET
npm run dev            # listens on port 8000

# 2. Install Flutter dependencies & run app (Android emulator)
cd ../app
flutter pub add provider sqflite path http intl flutter_secure_storage flutter_local_notifications timezone cached_network_image
flutter run \
  --dart-define=API_URL=http://10.0.2.2:8000 \
  --dart-define=NEWS_API_KEY=YOUR_KEY
```

---

## 4. Project Architecture & Directory Tree (Monorepo)

Layered P12 architecture inside `app/`: **UI (`screens/`, `widgets/`) → Store (`state/game_store.dart`) → Local DB & Remote Services (`services/`)**.

```text
FinQuest/
├── README.md                               # Root guide: setup app & server, structure, task division
├── .gitignore                              # Global ignores (.vscode/, .DS_Store, .env)
├── docs/
│   ├── PRD.md                              # Master product & technical guardrails
│   ├── DESIGN.md                           # Visual design system & WCAG contrast rules
│   ├── team-division.md                    # 5-person task division, file ownership & branches
│   ├── requirements/
│   │   ├── fr.md                           # Functional requirements (FR1-FR15)
│   │   └── nfr.md                          # Non-functional requirements (NFR1-NFR9)
│   └── architecture/
│       ├── erd.md                          # SQLite & MySQL schemas
│       ├── api-contracts.md                # Express REST API & NewsAPI contracts
│       └── sequence-diagrams.md            # Mermaid execution flows
├── server/                                 # Optional Laptop REST API (Express.js + MySQL)
│   ├── package.json
│   ├── .env.example                        # PORT, DB_*, JWT_SECRET (never commit .env)
│   ├── .gitignore                          # node_modules/, .env
│   ├── database/
│   │   └── schema.sql                      # CREATE TABLE users & user_backups
│   └── src/
│       ├── index.js                        # Express app bootstrap & middleware
│       ├── config/
│       │   └── db.js                       # mysql2 connection pool
│       ├── middleware/
│       │   └── auth.middleware.js          # JWT Bearer verification
│       ├── routes/
│       │   ├── auth.routes.js              # /api/v1/auth/*
│       │   └── sync.routes.js              # /api/v1/sync/*
│       └── controllers/
│           ├── auth.controller.js
│           └── sync.controller.js
└── app/                                    # Flutter Mobile Application
    ├── android/
    ├── ios/
    ├── pubspec.yaml
    ├── .gitignore                          # Flutter ignores (build/, .dart_tool/, key.properties)
    ├── assets/google_fonts/                 # Bundled Plus Jakarta Sans TTFs (offline, SIL OFL)
    ├── assets/images/
    │   ├── logo/
    │   │   └── logo.png
    │   ├── monster/
    │   │   ├── monster_kopi.png
    │   │   ├── monster_belanja.png
    │   │   └── monster_sushi.png
    │   └── avatar/                         # Identical-canvas transparent 2D Chibi PNG layers
    │       ├── body_default.png
    │       ├── armor_*.png
    │       ├── headgear_*.png
    │       └── weapon_*.png
    ├── lib/
    │   ├── main.dart
    │   ├── core/
    │   │   └── theme/
    │   │       └── app_theme.dart          # AppColors, AppTheme (light/dark), GameColors
    │   ├── utils/
    │   │   ├── formatters.dart             # formatRupiah, formatDate, dateKey, todayKey
    │   │   ├── rupiah_input_formatter.dart # Live thousand-separator formatter & parseRupiahDigits()
    │   │   └── validators.dart             # Indonesian form validators
    │   ├── models/
    │   │   ├── equipment_item.dart         # EquipmentSlot, EquipmentItem, EquipmentCatalog
    │   │   ├── monster.dart
    │   │   ├── game_state.dart
    │   │   ├── transaction_item.dart
    │   │   ├── claimed_article.dart
    │   │   ├── news_article.dart
    │   │   ├── budget.dart
    │   │   └── game_results.dart
    │   ├── services/
    │   │   ├── database_helper.dart        # SQLite (sqflite) CRUD, atomic transactions, export/import
    │   │   ├── sync_service.dart           # SyncService interface & MockSyncService (offline JSON)
    │   │   ├── news_service.dart           # NewsAPI HTTP GET + Indonesian fallback articles
    │   │   └── notification_service.dart   # Daily 20:00 WIB local reminder
    │   ├── providers/
    │   │   ├── game_rules.dart             # Pure game math & equipment stat calculations
    │   │   └── game_store.dart             # Single ChangeNotifier store
    │   ├── screens/
    │   │   ├── main_navigation_screen.dart # App entry (no forced login), 4-tab bar + center '+'
    │   │   ├── widgets/
    │   │   │   ├── finquest_bottom_nav_bar.dart
    │   │   │   └── nav_tab_item.dart
    │   │   ├── arena/
    │   │   │   ├── arena_screen.dart
    │   │   │   └── widgets/
    │   │   │       ├── arena_header.dart
    │   │   │       ├── arena_dialogs.dart
    │   │   │       ├── monster_battle_card.dart
    │   │   │       ├── monster_stage_visual.dart
    │   │   │       ├── monster_hp_section.dart
    │   │   │       ├── inline_transaction_form.dart
    │   │   │       ├── nominal_input_box.dart
    │   │   │       └── transaction_form_parts.dart
    │   │   ├── history/                    # Pushed from Profile ("Lihat Semua >")
    │   │   │   ├── history_screen.dart
    │   │   │   ├── transaction_detail_screen.dart
    │   │   │   └── transaction_edit_screen.dart
    │   │   ├── quest/
    │   │   │   ├── quest_screen.dart
    │   │   │   ├── game/                   # Tebas Godaan mini-game (intro, battle, result)
    │   │   │   └── widgets/
    │   │   │       ├── news_card.dart
    │   │   │       └── article_reader_sheet.dart
    │   │   ├── auth/                       # Standalone optional auth pages
    │   │   │   ├── login_screen.dart
    │   │   │   ├── register_screen.dart
    │   │   │   └── widgets/
    │   │   │       ├── auth_form_helpers.dart
    │   │   │       └── auth_page_scaffold.dart
    │   │   └── profile/
    │   │       ├── profile_screen.dart
    │   │       └── widgets/
    │   │           ├── equipment_shop_section.dart
    │   │           ├── budget_settings_sheet.dart
    │   │           ├── cloud_sync_card.dart
    │   │           ├── cloud_sync_guest_section.dart
    │   │           └── cloud_sync_connected_section.dart
    │   └── widgets/
    │       ├── hero_avatar.dart            # Circular layered Stack with errorBuilder fallback
    │       ├── hp_bar.dart
    │       ├── soft_card.dart              # SoftCard & StatPillBadge (Clean M3)
    │       ├── responsive_body.dart
    │       ├── skeleton_box.dart           # Shared pulsing skeleton primitives & TabHeaderSkeleton
    │       └── state_view.dart             # AppLoadingView, AppEmptyView, AppErrorView
    └── test/
        ├── game_rules_test.dart
        ├── design_system_test.dart         # WCAG contrast, formatters, Arena widgets
        ├── arena_nav_ui_test.dart          # 4-tab navbar, '+' focus, redesigned Arena
        ├── skeleton_loading_test.dart      # Direct startup & Arena/Quest/History/Profile skeletons
        ├── slash_session_test.dart         # Tebas Godaan rules, balance, and ranks
        ├── slash_game_ui_test.dart         # Tebas Godaan screens, swipes, and rewards
        └── widget_test.dart
```

---

## 5. Core Game Rules (`app/lib/providers/game_rules.dart`)

All game math runs locally in Dart using integer Rupiah:

* **Monsters (fixed order):** `kopi` (*Monster Kopi Susu Mahal*, 300 HP) → `belanja` (*Monster Belanja Impulsif*, 800 HP) → `sushi` (*Monster Sushi Mewah*, 1500 HP).
* **Saving ("Catat Tabungan"):**
  * `baseDamage = max(1, amount ~/ 1000)`; `damage = isAdventureComplete ? 0 : baseDamage + attackBuff + equipmentBonusAtk` (quest `attackBuff` resets to 0 after real attack).
  * `gold += amount ~/ 1000`; `exp += 10 + (amount ~/ 5000)`; `level = 1 + exp ~/ 100`.
  * `heroHp = min(100, heroHp + max(1, amount ~/ 5000))`.
  * Defeating a monster grants `+50 Gold` and `+50 EXP`.
* **Expense ("Catat Pengeluaran") — *New Overage Only*:**
  * Default daily limits: `food: 50000`, `transport: 20000`, `entertainment: 30000`, `shopping: 50000`, `other: 30000` (min `1000`).
  * `newOverage = max(0, spentBefore + amount - limit) - max(0, spentBefore - limit)`.
  * If `newOverage == 0`: no penalty.
  * If `newOverage > 0`: `rawHpLost = max(1, newOverage ~/ 1000)`; `hpLost = max(1, (rawHpLost * (100 - min(75, shieldPercent)) / 100).round())`; `monsterHeal = isAdventureComplete ? 0 : max(1, newOverage ~/ 2000)`.
* **Hero HP Depletion (`hp <= 0`):** If `level > 1`, `level -= 1` and `exp = (level - 1) * 100`; if `level == 1`, `exp = 0`. Refill `hp = 100`.
* **Daily Rollover:** On new calendar day (`todayKey()`), regenerate `+25 HP` per elapsed day (capped at 100) and reset daily spent counters.
* **Daily Mission (Quest):** Max 3 claims/day (articles and game combined), claim unlocks after scrolling the article to its end, `+50` buff and `+10 EXP` per unique URL, max buff `+150` (a claim at the cap grants `+15 Gold` instead of ATK).
  * **Article source:** 12 original FinQuest articles bundled offline (`finquest_articles.dart`), 4 per daily edition in rotation; the edition date is part of the claim URL. NewsAPI headlines are used instead when `NEWS_API_KEY` is set. Full text is never scraped from publisher websites.
  * **Daily Chest:** The 3rd claim of the day opens one chest: 60% *Biasa* (`+20 Gold`, `+20 EXP`), 30% *Langka* (`+40 Gold`, `+30 EXP`), 10% *Epik* (`+80 Gold`, `+50 EXP`).
  * **Reading Streak:** Consecutive claim days, derived from `claimed_articles.claimed_date` without extra storage. Bonus `+30 Gold` on day 3 and `+75 Gold` on days 7, 14, 21, and so on, paid once on the first claim of that day. Missing a day only restarts the count.
  * **Tebas Godaan (mini-game):** A 60-second round in 3 phases. Swipe left (or *Tebas*) to reject a want, right (or *Bayar*) to pay for a need. Monster `240 HP`, Hero `100 HP`, wallet `Rp 250.000`; these are round-only values and never touch Arena HP or real transactions.
    * Correct slash: `10` damage, doubled from a 5-card combo. Slashing a need: `-20 HP`. Missed card: `-5 HP`. Paying for a want: monster `+20 HP` and the wallet shrinks.
    * Rank: S = win with at most 1 mistake, A = win, B = time up with more correct cards than mistakes, or wallet/Hero HP depleted with the monster at 50% HP or less and at least 80% accuracy, C = otherwise.
    * The first round of the day with at least 5 correct cards counts as one daily claim plus `30`/`20`/`15`/`10 Gold` for S/A/B/C. Replays grant nothing. High scores are not stored.
  * **Ethical limits:** Chests cannot be bought, are never empty, and disclose their odds in the app. Quest rewards never depend on transaction amounts.
* **Financial Health Ratio:** `totalSaving / (totalSaving + totalExpense)` → `>= 0.70` *Sehat*, `0.40–0.69` *Waspada*, `< 0.40` *Boros*.
* **Avatar Equipment Shop (Gold Sink):** 9 items across 3 slots (`armor`, `headgear`, `weapon`) in `equipment_item.dart` (`EquipmentCatalog`) granting `Bonus ATK` and `Proteksi Tameng %`. 3 starter items (`armor_tunic`, `headgear_bandana`, `weapon_wooden_shield`) are owned & equipped by default; buying requires `gold >= price` and deducts `gold` atomically.

---

## 6. AI Prompting Template (For Teammates)

```text
Context & Rules:
- Project: FinQuest monorepo (`app/` Flutter, `docs/` specs, `server/` Express.js + MySQL).
- Architecture: SQLite offline-first via `sqflite`, optional Express/MySQL REST sync via `http` + `flutter_secure_storage`, state management via `ChangeNotifier` + `provider`.
- Obey `docs/PRD.md`, `docs/DESIGN.md`, `docs/team-division.md`, `docs/requirements/fr.md`, `docs/architecture/erd.md`, and `docs/architecture/api-contracts.md`.
- STATE: Single `GameStore extends ChangeNotifier` (`app/lib/state/game_store.dart`). Use `context.select`/`Selector` in `build()`, `context.read` in callbacks. No Bloc/Riverpod/GetX/Firebase.
- BOUNDARIES: Only `app/lib/services/*` may import sqflite, http, flutter_secure_storage, or notifications. UI only talks to `GameStore`.
- THEME: Use `Theme.of(context).colorScheme` and `GameColors` from `app/lib/core/theme/app_theme.dart` only. No hardcoded colors. Support light & dark mode.
- LAYOUT: Wrap screens in `ResponsiveBody`; keep widgets <= 150 lines; Indonesian UI strings, English code/DB/JSON keys.
- Modify ONLY this file: [INSERT_FILE_PATH, e.g., app/lib/state/game_store.dart]
```

---

## 7. Team Division Summary

Detailed task ownership, file boundaries, and Git workflow for all **5 team members** are documented in `docs/team-division.md`.