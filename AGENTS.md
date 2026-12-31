# AGENTS.md

## Section 1: Agent Operational Workflow

### 1.1 Startup Workflow

Before writing code:

1. Confirm the working directory is the `FinQuest/` monorepo root (`pwd` / `Get-Location`).
2. Review recent history, active branch, and remaining work with `git status`, `git log --oneline -5`, and `docs/implementation-gap.md`.
3. Verify the mobile baseline in `app/`:
   - `flutter pub get`
   - `flutter analyze`
   - `flutter test`
4. When `server/package.json` is present and backend files are in scope, verify `server/` dependencies and syntax (`npm --prefix server install` and server tests/checks).
5. If baseline verification fails, fix the baseline before adding new work.

The monorepo runs natively (Flutter SDK on Android Emulator or physical Android device, plus optional local Node.js + MySQL on the laptop). Docker is not required for standard development.

### 1.2 Working Rules

1. Work on one feature (`F1`–`F6` / `FR1`–`FR15`) at a time.
2. Respect the 5-member file ownership boundaries in `docs/team-division.md`; coordinate before editing shared files (`app/lib/providers/game_store.dart`, `app/lib/core/theme/app_theme.dart`, `app/pubspec.yaml`).
3. Do not mark work complete merely because code was written.
4. Keep changes strictly inside the requested scope.
5. Do not silently weaken analyzer lints, SQLite `CHECK`/FK constraints, or verification rules.
6. Put durable product, schema, and design decisions in `docs/`, not only in chat.

### 1.3 Required Artifacts

1. `docs/`: the authoritative requirements, design system, architecture, and team-ownership specification set.
2. `app/`: Flutter offline-first mobile application (`finquest`).
3. `server/`: optional Express.js + MySQL REST API for cloud account and manual backup/restore.
4. `README.md`: root monorepo setup, run, verification, and Android release guide.

### 1.4 Definition Of Done

A change is complete only when:

1. The behavior satisfies the matching acceptance criteria in `docs/requirements/fr.md` and targets in `docs/requirements/nfr.md`.
2. `flutter analyze` reports **0 errors and 0 warnings**, and `flutter test` passes in `app/`.
3. Offline-first features operate with zero unhandled errors in airplane mode, and UI changes satisfy Light/Dark mode and WCAG contrast rules in `docs/DESIGN.md`.
4. If `server/` or sync payloads are touched, endpoints conform to `docs/architecture/api-contracts.md` and pass auth, validation, and happy-path checks.
5. Matching `docs/` entries (and `README.md` if setup/commands changed) are updated in the same change.
6. After any code, configuration, test, or release change, check `docs/implementation-gap.md` to determine whether the change completes (or partially advances) a tracked task, file deliverable, or `FR`/`NFR` item, and update its status in `docs/implementation-gap.md` in the same change. Mark an item `[x]` / `DONE` only after its acceptance criteria and verification commands pass.

### 1.5 End Of Session

1. Check that `docs/` (including `docs/implementation-gap.md`) and `README.md` match the implemented code and verified completion states.
2. Record unresolved risks, known limitations, or technical debt in the relevant doc.
3. Commit with a scoped Conventional Commit message (`feat(app):`, `feat(server):`, `fix(app):`, `docs:`).
4. Leave `app/` clean and verifiable via `flutter analyze` and `flutter test` (and `server/` runnable when present).

## Section 2: Stack And Architecture

### 2.1 Stack

- **Mobile (`app/`):** Flutter (Dart SDK `^3.13.4`), Material 3, Android primary (`applicationId`: `id.ac.telkomuniversity.finquest`).
- **State management:** `ChangeNotifier` + `provider` ONLY (single centralized `GameStore`).
- **Primary database:** Local SQLite (`finquest.db`) via `sqflite` + `path` (100% offline-first).
- **Mobile services & utilities:** `http`, `intl` (`id_ID`), `flutter_secure_storage`, `flutter_local_notifications`, `timezone` (`Asia/Jakarta`), `cached_network_image`.
- **Optional Sync Backend (`server/`):** Node.js + Express.js, MySQL 8+ (`mysql2`), `bcryptjs`, `jsonwebtoken`, `dotenv`, `cors`.
- **External API:** Optional NewsAPI (`GET /v2/top-headlines?category=business&country=us`) for Daily Mission (`Quest`) when `NEWS_API_KEY` is set; otherwise bundled FinQuest articles (`finquest_articles.dart`).
- **Forbidden packages and patterns:** `bloc`, `riverpod`, `get`, `mobx`, multiple `ChangeNotifier` classes, global mutable state, `firebase_*`, `cloud_firestore`, `hive`, `isar`, `drift`, `shared_preferences`.

### 2.2 Monorepo & Layered P12 Architecture

```text
app/lib/
  main.dart                 app bootstrap, locale init, Provider & AppTheme wiring
  core/
    constants/              api_endpoints.dart
    theme/                  app_theme.dart (AppColors, AppTheme, GameColors)
  utils/                    formatters.dart, validators.dart
  models/                   immutable domain models (copyWith, toMap/fromMap, EquipmentCatalog)
  providers/                game_rules.dart (pure formulas), game_store.dart (single ChangeNotifier)
  services/                 database_helper, token_storage, auth_api_service,
                            sync_api_service, news_service, notification_service
  screens/                  main_navigation_screen, arena/, history/, quest/, profile/
  widgets/                  hero_avatar.dart, hp_bar.dart, responsive_body.dart, skeleton_box.dart, soft_card.dart, state_view.dart
app/test/                   game_rules_test.dart, game_store_test.dart, news_service_test.dart, quest_ui_test.dart, slash_session_test.dart, slash_game_ui_test.dart
server/
  database/schema.sql       MySQL DDL (users, user_backups)
  src/
    index.js                Express bootstrap & middleware
    config/db.js            mysql2 connection pool
    middleware/             auth.middleware.js (JWT Bearer verification)
    routes/                 auth.routes.js, sync.routes.js (/api/v1)
    controllers/            auth.controller.js, sync.controller.js
docs/                       PRD, DESIGN, team-division, requirements/, architecture/
```

Rules:

1. Enforce strict one-way P12 layering: **UI (`screens/`, `widgets/`) -> Store (`providers/game_store.dart`) -> Services (`services/`)**.
2. Only files inside `app/lib/services/*.dart` may import `sqflite`, `http`, `flutter_secure_storage`, `flutter_local_notifications`, or `timezone`.
3. Only `GameStore` calls `DatabaseHelper`, `AuthApiService`, `SyncApiService`, and `NotificationService`. Widgets never access SQLite, secure storage, or sync HTTP clients directly.
4. `QuestScreen` caches `NewsService.fetchFinancialNews()` in `initState()` (never inside `build()`) and claims rewards strictly via `GameStore.claimArticle()` and `GameStore.claimSlashGame()`.
5. All RPG battle, budget overage, daily regeneration, and financial health formulas live exclusively as pure functions in `app/lib/providers/game_rules.dart`.

### 2.3 Connectivity Modes, Auth Scope & Team Ownership

- **Offline-First Guest Mode (Default):** Launching the app transitions directly from the native Android launch splash to `MainNavigationScreen` on the `Arena` tab (using themed skeleton loading placeholders while async data loads) without requiring registration or login. Core features (`FR1`–`FR9`, `FR11` buff usage, `FR15` avatar shop) must work 100% offline.
- **Optional Cloud Account (`FR12`–`FR14`):** Login and registration are optional screens pushed from `ProfileScreen`.
- **Token handling:** Store the JWT Bearer token exclusively in `flutter_secure_storage` (`TokenStorage`). Logging out (`POST /api/v1/auth/logout`) clears the token and returns to Guest Mode while **preserving all local SQLite data**.
- **Server authorization:** Express controllers derive `user_id` strictly from the verified JWT Bearer token in `auth.middleware.js`—never trust a `user_id` sent in request bodies or query parameters.
- **5-member branch & file ownership (`docs/team-division.md`):**
  - Member 1 (`feat/server-auth-release`): `server/**`, `database_helper`, `token_storage`, `auth_api_service`, `sync_api_service`, `user_session`, `screens/auth/**`, `cloud_sync_card`, `app/android/**`, `README.md`.
  - Member 2 (`feat/game-logic-quest`): `game_rules`, `avatar_catalog`, `api_endpoints`, core models, `news_service`, `game_store`, `screens/quest/**`, `app/test/**`.
  - Member 3 (`feat/theme-arena-ui`): `main.dart`, `app_theme`, `formatters`, `validators`, `widgets/{hero_avatar,hp_bar,responsive_body}`, `main_navigation_screen`, `screens/arena/**`, `app/assets/images/**`.
  - Member 4 (`feat/history-crud-ui`): `screens/history/**`.
  - Member 5 (`feat/profile-budget-notif`): `notification_service`, `profile_screen`, `widgets/{avatar_shop_sheet,budget_settings_sheet}`.

### 2.4 Money & Game Math Rules

- **Integer Rupiah only:** Store, transport, and compute money strictly as whole Rupiah integers (`int` in Dart, `INTEGER` in SQLite, integer numbers in JSON). Never use `double`/`float` for currency.
- **Formatting:** Format all displayed currency with `formatRupiah()` (`Rp 50.000`, `id_ID` locale) and `FontFeature.tabularFigures()`.
- **Saving (`Catat Tabungan`):**
  - `baseDamage = max(1, amount ~/ 1000)`; `damage = isAdventureComplete ? 0 : baseDamage + attackBuff + equipmentBonusAtk` (`attackBuff` resets to `0` after real damage).
  - `gold += amount ~/ 1000`; `exp += 10 + (amount ~/ 5000)`; `level = 1 + exp ~/ 100`.
  - `heroHp = min(100, heroHp + max(1, amount ~/ 5000))`.
  - Monster defeat grants `+50 Gold` and `+50 EXP` in the same transaction.
- **Expense (`Catat Pengeluaran` — *New Overage Only*):**
  - `newOverage = max(0, spentBefore + amount - limit) - max(0, spentBefore - limit)`.
  - If `newOverage == 0`: zero penalty.
  - If `newOverage > 0`: `rawHpLost = max(1, newOverage ~/ 1000)`, mitigated by equipment `shieldPercent` (capped at `75%`, minimum `1` HP if `rawHpLost > 0`), and `monsterHeal = isAdventureComplete ? 0 : max(1, newOverage ~/ 2000)`.
- **Hero HP depletion (`hp <= 0`):** If `level > 1`, `level -= 1` and `exp = (level - 1) * 100`; if `level == 1`, `exp = 0`; refill `hp = 100`.
- **Daily rollover:** On calendar day advance (`todayKey()`), regenerate `+25 HP` per elapsed day (capped at `100`) and reset daily category spend counters; ignore backward device clock changes.
- **Quest buff & rewards:** Claim unlocks after scrolling the article to its end (no timer), `+50` attack buff and `+10 EXP` per unique article URL (once ever), max 3 claims/day (articles and game combined), active buff cap `+150`.
  - Without `NEWS_API_KEY`, Quest shows a daily edition of 4 out of 12 bundled articles. The edition date is part of the URL, so a returning article is claimable again.
  - A claim at the full buff cap is still allowed and grants `+15 Gold` instead of ATK.
  - The 3rd daily claim opens one chest (`ChestTier`): 60% *Biasa* (`20 Gold`, `20 EXP`), 30% *Langka* (`40`, `30`), 10% *Epik* (`80`, `50`). Chests are never purchasable and their odds are always disclosed.
  - Reading streak (consecutive days derived from `claimed_articles.claimed_date`) pays `+30 Gold` on day 3 and `+75 Gold` on every 7th day, once on the first claim of that day.
  - *Tebas Godaan* mini-game (`SlashSession`, `slashDeck`): 60 seconds, 3 phases; slash wants, pay for needs. The first round of the day with at least 5 correct cards counts as one daily claim and adds `10`-`30 Gold` by rank (C `10`, B `15`, A `20`, S `30`). Replays grant nothing. The claim is stored in `claimed_articles` under a dated game URL.
- **Non-retroactive CRUD:** Editing (`FR8`) or deleting (`FR9`) a transaction updates SQLite, History, Profile totals, and today's budget bars immediately, without recalculating past battle HP, EXP, or Gold outcomes.

## Section 3: Database And Domain Codes

### 3.1 Domain Codes & Enums

- `transactions.type`: `'saving'` (*Tabungan*), `'expense'` (*Pengeluaran*).
- `budgets.category` / `transactions.category`:
  - `'food'` (*Makanan & Minuman*, default limit `50000`)
  - `'transport'` (*Transportasi*, default limit `20000`)
  - `'entertainment'` (*Hiburan*, default limit `30000`)
  - `'shopping'` (*Belanja*, default limit `50000`)
  - `'other'` (*Lainnya*, default limit `30000`)
  - Minimum `daily_limit` is `1000`; `transactions.category` is `NULL` for `'saving'` and required for `'expense'`.
- `monsters.id` (ordered by `sort_order` `0`, `1`, `2`):
  - `'kopi'`: *Monster Kopi Susu Mahal* (`300` HP)
  - `'belanja'`: *Monster Belanja Impulsif* (`800` HP)
  - `'sushi'`: *Monster Sushi Mewah* (`1500` HP; legacy `'ongkir'` snapshots mapped on server sync)
- `AvatarSlot` & `game_state` cosmetic columns (`avatar_catalog.dart`):
  - Slots: `hair`, `headgear`, `armor`, `weapon`.
  - Columns: `equipped_hair` (default `'hair_default'`; `NULL` = bald hero), `equipped_headgear` (`NULL` = none), `equipped_armor` (`NULL` = starter outfit), `equipped_weapon` (`NULL` = none), `owned_items` (JSON array string, default `'["hair_default"]'`).
- Financial Health Ratio (`totalSaving / (totalSaving + totalExpense)`): `>= 0.70` *Sehat*, `0.40–0.69` *Waspada*, `< 0.40` *Boros*.

### 3.2 Keys, Schemas & Backup Portability

1. **Local SQLite (`finquest.db`):** Enable `PRAGMA foreign_keys = ON`. `game_state` enforces single-row `CHECK (id = 1)` and FK `current_monster_id -> monsters(id)`. `transactions.id` uses UUID v4 strings, enforces `CHECK ((type = 'expense' AND category IS NOT NULL) OR (type = 'saving' AND category IS NULL))`, and maintains indexes `idx_transactions_daily(date_key, category)` and `idx_transactions_date(date DESC)`.
2. **Server MySQL (`finquest_server`):** `users` (`BIGINT AUTO_INCREMENT`, unique `email`, `bcryptjs` `password_hash`) and `user_backups` (`user_id` `UNIQUE` + `ON DELETE CASCADE`, `payload_json` `LONGTEXT` storing the single latest snapshot per user).
3. **Backup schema compatibility:** Export cloud sync snapshots as `schema_version: 2` (`snake_case` keys per `docs/architecture/api-contracts.md`). When `DatabaseHelper.importBackup()` imports an older `schema_version: 1` snapshot missing avatar keys, fall back to `equipped_hair = 'hair_default'`, `equipped_headgear = null`, `equipped_armor = null`, `equipped_weapon = null`, and `owned_items = ['hair_default']`.

### 3.3 Atomic Transactions & Error Handling

1. **Atomic write-through:** Every multi-table SQLite mutation (saving attack, expense penalty, quest claim, avatar purchase, cloud restore) MUST run inside `db.transaction(...)`. Commit to SQLite first, then update immutable models in `GameStore` and call `notifyListeners()`.
2. **Safe cloud restore:** Require explicit user confirmation before overwriting local data. Replace all SQLite tables inside a single `db.transaction(...)`. If the server returns `404` (*"Belum ada cadangan di server."*), leave local SQLite untouched.
3. **Timeouts & Indonesian errors:** Enforce a 10-second timeout on all HTTP requests. Map network, timeout, auth (`401`), rate-limit (`429`), validation (`422`), and missing-key failures to clear Indonesian messages per `docs/architecture/api-contracts.md`; never leak raw stack traces or SQL errors to the UI or HTTP client.

## Section 4: Mobile UI & Design System

### 4.1 Structure

```text
app/
  assets/images/
    logo/logo.png
    monster/monster_{kopi,belanja,sushi}.png
    avatar/{base_body,hair_*,headgear_*,armor_*,weapon_*}.png
  lib/
    core/theme/app_theme.dart       AppColors, AppTheme.light/dark, GameColors
    screens/
      main_navigation_screen.dart   4-tab M3 bar + center '+' button + IndexedStack + lifecycle observer
      widgets/                      finquest_bottom_nav_bar, nav_tab_item
      arena/                        arena_screen, arena_header, arena_dialogs, monster_battle_card,
                                    monster_stage_visual, monster_hp_section, inline_transaction_form,
                                    nominal_input_box, transaction_form_parts
      history/                      history_screen, transaction_detail_screen, transaction_edit_screen
      quest/                        quest_screen, news_card, article_reader_sheet, game/ (Tebas Godaan)
      auth/                         login_screen, register_screen, widgets/
      profile/                      profile_screen,
                                    avatar_shop_sheet, budget_settings_sheet, cloud_sync_card
    widgets/                        hero_avatar, hp_bar, responsive_body, skeleton_box
```

### 4.2 Rules

1. **Single source of theme:** All colors, light/dark `ThemeData`, pixel shapes (`4px` radius, `2px` solid `pixelBorder`, `0` elevation), and `GameColors` `ThemeExtension` live ONLY in `app/lib/core/theme/app_theme.dart` (`docs/DESIGN.md`). Never write `Color(0x...)` or `Colors.*` inside widget files.
2. **WCAG contrast & dual theme:** Verify every screen in both Light Mode (Parchment `#FAF6E8`) and Dark Mode (`ColorScheme.fromSeed` without pinning raw Forest `#2F6B3F`). Never place white text on Sage (`#7FB77E`), and never place Gold (`#F7C85C`) text or icons directly on white or Parchment surfaces. Never convey status by color alone; pair with icons or Indonesian text.
3. **Pixel RPG rendering:** Render monster sprites and `HeroAvatar` identical-canvas transparent PNG layers (`base_body` -> `armor` -> `hair` -> `headgear` -> `weapon`) with `filterQuality: FilterQuality.none`.
4. **Typography:** Use `Pixelify Sans` for headers, RPG HUD, `LV.` badges, and HP/EXP counters, and `Plus Jakarta Sans` for body copy, budgets, and forms (keep font rendering functional offline per `NFR2`).
5. **Scoped rebuilds:** Read `GameStore` in `build()` via `context.select<GameStore, T>(...)` or `Selector`; invoke mutations in callbacks via `context.read<GameStore>().method()`. Keep ephemeral form/timer state (`TextEditingController`, `_isSubmitting`, countdown `Timer`, tab index) in `StatefulWidget` + `setState()`, disposing controllers and timers in `dispose()`.
6. **Responsive & keyboard-safe layout:** Wrap every screen in `ResponsiveBody` (max width `600` dp, centered). Make every form screen/sheet scrollable (`SingleChildScrollView`; bottom sheets use `isScrollControlled: true` + `MediaQuery.viewInsetsOf(context).bottom`). Maintain touch targets `>= 48x48` dp and zero overflow at `360x640` dp and larger text scales.
7. **Component discipline & states:** Keep widget files `<= ~150` lines. Use `ListView.builder` for History and `CachedNetworkImage(memCacheHeight: 180)` for news thumbnails. Define Indonesian Loading, Empty, and Error (with *"Coba Lagi"*) states.
8. **Language split:** All user-facing UI strings, validators, dialogs, SnackBars, and API error messages are **Indonesian** (`id_ID`); all code identifiers, filenames, comments, DB columns, and JSON keys are **English**.

## Section 5: Testing And Verification

### 5.1 Flutter Mobile App (`app/`)

```bash
cd app
flutter pub get
flutter analyze
flutter test
```

Automated unit tests (`app/test/game_rules_test.dart`, `app/test/game_store_test.dart`) must cover saving damage/buff consumption, `newOverage` boundaries (under, exact, over, subsequent overage), Hero HP depletion at Lv 1 vs Lv > 1, `+25 HP` daily rollover, victory rewards, quest claim limits (`3/day`, unique URL, `+150` cap), avatar shop purchase/equip, and non-retroactive transaction edit/delete/undo.

### 5.2 Express Sync Server (`server/`)

```bash
cd server
npm install
npm test   # or endpoint smoke suite when configured
```

Every API route in `docs/architecture/api-contracts.md` (`POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `GET /api/v1/auth/me`, `POST /api/v1/auth/logout`, `POST /api/v1/sync/backup`, `GET /api/v1/sync/restore`) must be verified for: missing/invalid Bearer token (`401`), invalid payload (`422` with Indonesian `message`), missing backup (`404`), strict token-based `user_id` isolation across users, and the happy path (`200`/`201`/`204`).

### 5.3 Device, Offline & Performance QA

```bash
cd app
flutter run --profile \
  --dart-define=API_URL=http://10.0.2.2:8000 \
  --dart-define=NEWS_API_KEY=YOUR_NEWS_API_KEY
```

Verify airplane-mode offline operation (`FR1`–`FR9`, `FR15`), Android 13+ `POST_NOTIFICATIONS` permission denial fallback (`FR6`), Light/Dark themes, `360x640` dp keyboard-open forms, `600dp+` tablet framing, and smooth 60 fps scrolling in `--profile` mode (never benchmark in debug mode).

## Section 6: Environment, Secrets And Release

1. Never read, print, hardcode, or commit `server/.env`, `app/android/key.properties`, keystore files (`*.jks`, `*.keystore`), or real API keys.
2. Record every required server variable (`PORT`, `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASS`, `DB_NAME`, `JWT_SECRET`) in `server/.env.example`.
3. Inject mobile configuration exclusively via `--dart-define`:
   - `API_URL` (default `http://10.0.2.2:8000` on Android Emulator; laptop Wi-Fi IP on physical phone; HTTPS in production)
   - `NEWS_API_KEY` (NewsAPI key; keep the APK extraction caveat documented in `README.md` per `NFR3`)
4. Persist JWT Bearer tokens only in `flutter_secure_storage`.
5. Keep `AndroidManifest.xml` permissions minimal (`INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`); restrict cleartext HTTP allowance to local emulator/LAN demo configurations.
6. Build signed, obfuscated Android releases (`id.ac.telkomuniversity.finquest`, `1.0.0+1`) with:

```bash
cd app
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols \
  --dart-define=API_URL=https://your-api-or-lan-ip \
  --dart-define=NEWS_API_KEY=YOUR_NEWS_API_KEY
```

## Section 7: Coding Standards

1. Follow `package:flutter_lints/flutter.yaml` with zero errors and zero warnings; use explicit types, immutable models (`const` constructors, `copyWith`), and null-safe Dart.
2. Use two spaces for indentation in Dart, JavaScript, YAML, JSON, SQL, and Markdown.
3. Keep widget files concise (`<= ~150` lines) and extract focused sub-widgets.
4. Use scoped Conventional Commits (`feat(app):`, `feat(server):`, `fix(app):`, `fix(server):`, `test(app):`, `docs:`).
5. Do not add any package outside the locked dependency list in `docs/PRD.md` without asking first.
6. Stage files explicitly by path; never stage with `git add -A` or `git add .`.
7. No emojis in documentation or source comments.

## Section 8: Documentation

Update in the same change whenever requirements, contracts, design tokens, or ownership change:

- Product scope, AI guardrails, locked dependencies, and game math: `docs/PRD.md`.
- Brand palette, WCAG contrast table, typography, and `AppTheme`/`GameColors`: `docs/DESIGN.md`.
- 5-member roles, file ownership boundaries, and Git branches: `docs/team-division.md`.
- Implementation progress and remaining task/`FR`/`NFR` gap tracker: `docs/implementation-gap.md`.
- Functional requirements and acceptance criteria (`FR1`–`FR15`): `docs/requirements/fr.md`.
- Non-functional targets, security, performance, and verification commands (`NFR1`–`NFR9`): `docs/requirements/nfr.md`.
- Local SQLite (`finquest.db`) and Server MySQL (`finquest_server`) schemas and domain enums: `docs/architecture/erd.md`.
- Express REST contracts, backup payload (`schema_version`), and NewsAPI error mapping: `docs/architecture/api-contracts.md`.
- End-to-end execution flows: `docs/architecture/sequence-diagrams.md`.
- Screen navigation and user journeys: `docs/architecture/user-flow.md`.
- Root setup, run, and release instructions: `README.md`.

If code and docs disagree, treat it as a defect.
