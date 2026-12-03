# Implementation Gap Tracker — FinQuest

Single source of truth for tracking what is `DONE`, `PARTIAL`, or `PENDING` across the FinQuest monorepo (`server/`, `app/`, `docs/`).

## Status Rules

- `[ ]` **PENDING**: Not yet implemented (file missing, `.gitkeep` placeholder, 0-byte stub, or default Flutter template).
- `[-]` **PARTIAL**: Underlying layer (e.g. backend API, SQLite persistence, or HTTP client) is implemented, while `GameStore` wiring, UI, or final release verification is still pending.
- `[x]` **DONE**: Implemented and verified against `docs/requirements/fr.md`, `docs/requirements/nfr.md`, and the corresponding verification suite (`flutter analyze` with 0 errors/warnings, `flutter test`, or `npm --prefix server test`).

> Update this file in the same change whenever a task, deliverable file, or `FR`/`NFR` item changes status.

---

## 1. Shared Infrastructure & Monorepo Setup

- [x] **CI Workflows:** `.github/workflows/server-test.yml` and `.github/workflows/app-test.yml`.
- [x] **Express + MySQL Backend (`server/`):** Auth (`/api/v1/auth/*`) and Cloud Sync (`/api/v1/sync/*`) endpoints + 17 passing automated tests.
- [-] **Shared `app/pubspec.yaml` Dependencies & Assets:**
  - Installed: `sqflite`, `path`, `http`, `flutter_secure_storage`.
  - Pending locked packages (`docs/PRD.md`): `provider`, `intl`, `flutter_local_notifications`, `timezone`, `cached_network_image`.
  - Pending asset/font declarations: `assets/images/`, `assets/images/avatar/`, offline `Pixelify Sans` and `Plus Jakarta Sans` fonts.

---

## 2. Per-Member Task & File Checklist

### Member 1 — Backend, SQLite, Sync, Auth UI & Release (`feat/server-auth-release`)

- [x] `server/database/schema.sql` (`users` and `user_backups` MySQL tables)
- [x] `server/src/index.js`, `server/src/config/db.js`, `server/src/middleware/auth.middleware.js`
- [x] `server/src/routes/auth.routes.js` & `server/src/controllers/auth.controller.js` (`register`, `login`, `me`, `logout`)
- [x] `server/src/routes/sync.routes.js` & `server/src/controllers/sync.controller.js` (`backup`, `restore`)
- [x] `server/tests/auth.test.js` & `server/tests/sync.test.js` (17/17 passing in-memory; MySQL integration mode supported via `TEST_WITH_MYSQL=1`)
- [x] `app/lib/models/user_session.dart` (`UserSession` immutable model)
- [x] `app/lib/services/database_helper.dart` (SQLite DDL, seed data, atomic `runInTransaction`, `exportBackup` v2, `importBackup` with v1 fallback)
- [x] `app/lib/services/token_storage.dart` (`FlutterSecureStorage` wrapper)
- [x] `app/lib/services/auth_api_service.dart` (Auth HTTP client, 10s timeout, Indonesian error mapping)
- [x] `app/lib/services/sync_api_service.dart` (Backup/Restore HTTP client, 404 handling)
- [x] `app/test/auth_sync_services_test.dart` (unit tests for `UserSession`, `AuthApiService`, `SyncApiService`)
- [-] `README.md` (initial setup and commands documented; final release verification pass pending Phase 3)
- [-] `app/lib/screens/profile/login_screen.dart` (UI & widget tests created, `flutter analyze` 0 issues; `flutter test` pending local run)
- [-] `app/lib/screens/profile/register_screen.dart` (UI & widget tests created, `flutter analyze` 0 issues; `flutter test` pending local run)
- [-] `app/lib/screens/profile/widgets/cloud_sync_card.dart` (UI & widget tests created, `flutter analyze` 0 issues; `flutter test` pending local run)
- [-] `app/test/auth_sync_ui_test.dart` (created, `flutter analyze` 0 issues; `flutter test` pending local run)
- [-] `app/android/app/src/main/AndroidManifest.xml` (minimal permissions `INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, app label `FinQuest`, and `res/xml/network_security_config.xml` added; notification receivers pending Member 5 coordination)
- [ ] `app/android/app/build.gradle.kts` (release signing via `key.properties`, core library desugaring for `flutter_local_notifications`)
- [ ] Custom launcher icon (`ic_launcher`) and signed obfuscated release AAB/APK (`--obfuscate --split-debug-info=build/symbols`)

### Member 2 — Game Mechanics, External API (NewsAPI) & Quest UI (`feat/game-logic-quest`)

- [ ] `app/lib/core/constants/api_endpoints.dart` (`API_URL` and `NEWS_API_KEY` via `--dart-define`)
- [ ] `app/lib/core/constants/avatar_catalog.dart` (static cosmetic gear catalog)
- [ ] `app/lib/core/constants/game_rules.dart` (pure RPG battle, overage, rollover, health ratio formulas)
- [ ] `app/lib/models/{avatar_item,monster,character,transaction_record,article,budget,game_results}.dart`
- [ ] `app/lib/services/news_service.dart` (NewsAPI HTTP GET + Indonesian error mapping)
- [-] `app/lib/state/game_store.dart` (preview/auth-sync `ChangeNotifier` wired to `DatabaseHelper`, `TokenStorage`, `AuthApiService`, `SyncApiService`; full RPG battle, budget, quest, avatar shop, and `NotificationService` wiring pending Member 2)
- [ ] `app/lib/screens/quest/quest_screen.dart`
- [ ] `app/lib/screens/quest/widgets/{news_card,article_reader_sheet}.dart`
- [ ] `app/test/{game_rules_test,game_store_test}.dart`

### Member 3 — Design System, Navigation Shell & Arena UI (`feat/theme-arena-ui`)

- [-] `app/lib/core/theme/app_theme.dart` (`AppColors`, `AppTheme.light`, `AppTheme.dark`, `GameColors` implemented; bundled `PixelifySans`/`PlusJakartaSans` font family wiring pending asset fonts)
- [ ] `app/lib/core/utils/{formatters,validators}.dart` (`formatRupiah`, `formatDate`, `dateKey`, `todayKey`, Indonesian validators)
- [ ] `app/lib/widgets/{hero_avatar,hp_bar,responsive_body}.dart`
- [-] `app/lib/main.dart` (wired with `AppTheme.light`/`dark`, `GameStore.init()`, and `MainNavigationScreen`; `id_ID` locale init and `ChangeNotifierProvider` pending Member 2/3 packages)
- [-] `app/lib/screens/main_navigation_screen.dart` (4-tab M3 `NavigationBar`, `IndexedStack`, and live `Profil` `CloudSyncCard` wired; `WidgetsBindingObserver` daily rollover and full Arena/History/Quest tabs pending Member 2/3/4)
- [ ] `app/lib/screens/arena/arena_screen.dart` & `widgets/{hero_status,monster_display,attack_form}.dart`
- [ ] `app/assets/images/monster_{kopi,belanja,ongkir}.png`, `app/assets/images/avatar/*.png`, and bundled offline fonts

### Member 4 — History & Full CRUD UI (`feat/history-crud-ui`)

- [ ] `app/lib/screens/history/history_screen.dart`
- [ ] `app/lib/screens/history/transaction_detail_screen.dart`
- [ ] `app/lib/screens/history/transaction_edit_screen.dart`

### Member 5 — Profile, Daily Budget UI & Local Notifications (`feat/profile-budget-notif`)

- [ ] `app/lib/services/notification_service.dart` (daily 20:00 WIB `Asia/Jakarta` reminder, Android 13+ `POST_NOTIFICATIONS` permission flow)
- [ ] `app/lib/screens/profile/profile_screen.dart`
- [ ] `app/lib/screens/profile/widgets/budget_settings_sheet.dart`
- [ ] `app/lib/screens/profile/widgets/avatar_shop_sheet.dart`
- [ ] Cross-device QA (airplane mode, Light/Dark WCAG contrast, `360x640` keyboard-open overflow, `600dp+` tablet framing, `--profile` 60 fps check)

---

## 3. Functional Requirements (`FR1`–`FR15`) Gap Matrix

| FR | Feature | Status | Completed Layer(s) | Remaining Gap(s) |
| :--- | :--- | :--- | :--- | :--- |
| `FR1` | Offline-first startup & Arena entry | `PARTIAL` | `DatabaseHelper` schema & default seed | `GameStore`, `main.dart`, `MainNavigationScreen`, `ArenaScreen` |
| `FR2` | Log saving, attack monster, heal & victory | `PARTIAL` | `DatabaseHelper` atomic transaction & monster/transaction tables | `GameRules`, `GameStore`, `ArenaScreen` & `AttackForm` |
| `FR3` | Log expense & new-overage penalty | `PARTIAL` | `DatabaseHelper` daily spend query & atomic writes | `GameRules.newOverage`, `GameStore`, `AttackForm`, Level-Down dialog |
| `FR4` | Daily rollover (+25 HP/day) | `PARTIAL` | `DatabaseHelper` `last_regen_date` persistence | `GameStore.checkDailyRollover()`, `WidgetsBindingObserver` in `MainNavigationScreen` |
| `FR5` | Daily budget limits & Financial Health ratio | `PARTIAL` | `DatabaseHelper` `budgets` & `getTransactionTotals()` | `GameRules`, `GameStore`, `ProfileScreen`, `BudgetSettingsSheet` |
| `FR6` | Daily 20:00 WIB reminder notification | `PENDING` | `reminder_enabled` column in `DatabaseHelper` | `NotificationService`, manifest receivers/desugaring, `ProfileScreen` toggle |
| `FR7` | Transaction history & detail view | `PARTIAL` | `DatabaseHelper.getRecentTransactions()` (latest 100) | `HistoryScreen`, `TransactionDetailScreen` |
| `FR8` | Edit transaction (non-retroactive) | `PARTIAL` | `DatabaseHelper.updateTransaction()` | `GameStore`, `TransactionEditScreen` |
| `FR9` | Delete transaction with confirmation & undo | `PARTIAL` | `DatabaseHelper.deleteTransaction()` & `insertTransaction()` | `GameStore`, `TransactionDetailScreen`, `HistoryScreen` Undo SnackBar |
| `FR10` | Fetch & read financial news (NewsAPI) | `PENDING` | — | `api_endpoints.dart`, `Article` model, `NewsService`, `QuestScreen`, `NewsCard` |
| `FR11` | Claim `+50` attack buff (10s timer, 3/day) | `PARTIAL` | `DatabaseHelper` `claimed_articles` & `attack_buff` persistence | `GameStore.claimArticle()`, `ArticleReaderSheet` countdown |
| `FR12` | Optional Register, Login & Logout | `PARTIAL` | `server/` auth API + tests, `UserSession`, `TokenStorage`, `AuthApiService`, `GameStore`, `LoginScreen`, `RegisterScreen`, `CloudSyncCard` | `ProfileScreen` integration & `flutter test` verification |
| `FR13` | Manual Cloud Backup to MySQL | `PARTIAL` | `server/` `POST /api/v1/sync/backup` + tests, `DatabaseHelper.exportBackup()`, `SyncApiService.backup()`, `GameStore`, `CloudSyncCard` | `ProfileScreen` integration & `flutter test` verification |
| `FR14` | Manual Cloud Restore from MySQL | `PARTIAL` | `server/` `GET /api/v1/sync/restore` + tests, `DatabaseHelper.importBackup()` (v1 fallback), `SyncApiService.restore()`, `GameStore`, `CloudSyncCard` | `ProfileScreen` integration & `flutter test` verification |
| `FR15` | Avatar shop & layered pixel hero | `PARTIAL` | `DatabaseHelper` cosmetic columns & seed (`hair_default`) | `avatar_catalog.dart`, `AvatarItem`, `GameStore`, `HeroAvatar`, `AvatarShopSheet`, avatar assets |

---

## 4. Non-Functional & Release Readiness (`NFR1`–`NFR9`) Gap Summary

| ID | Target | Status | Remaining Gap(s) |
| :--- | :--- | :--- | :--- |
| `NFR1` | 60 fps scrolling & scoped rebuilds | `PENDING` | UI lists, `CachedNetworkImage`, `context.select`, `--profile` verification |
| `NFR2` | 100% offline reliability & atomic writes | `PARTIAL` | `DatabaseHelper` atomic transactions ready; UI/Store offline walkthrough pending |
| `NFR3` | Token security, JWT ownership, obfuscation, minimal permissions | `PARTIAL` | `TokenStorage`, `server/` JWT isolation, `API_URL` `--dart-define` done; `AndroidManifest.xml`, `NEWS_API_KEY`, `--obfuscate` build pending |
| `NFR4` | Material 3 theme, WCAG contrast, Light/Dark, `ResponsiveBody` | `PENDING` | `AppTheme`, `ResponsiveBody`, all screens & dual-theme checks |
| `NFR5` | P12 layering, 0 analyzer errors/warnings, widgets <= 150 lines | `PARTIAL` | `app/` services/models pass `flutter analyze`; remaining app layers pending |
| `NFR6` | Android 13+ notification permission & graceful denial | `PENDING` | `NotificationService`, `AndroidManifest.xml`, `ProfileScreen` toggle |
| `NFR7` | Integer Rupiah math, SQLite `CHECK`/FK constraints, atomic restore | `PARTIAL` | SQLite `CHECK`/FK constraints & atomic restore implemented; `GameRules` & `game_store_test.dart` pending |
| `NFR8` | `id_ID` currency (`formatRupiah`) & date formatting | `PENDING` | `formatters.dart`, `initializeDateFormatting('id_ID')`, UI usage |
| `NFR9` | Permanent `applicationId`, signed AAB/APK release, `README.md` | `PARTIAL` | `applicationId` (`id.ac.telkomuniversity.finquest`) & `version: 1.0.0+1` set; release signing (`key.properties`), custom icon, and final build pending |
