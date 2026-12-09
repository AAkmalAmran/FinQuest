# Implementation Gap Tracker — FinQuest

Single source of truth for tracking what is `DONE`, `PARTIAL`, or `PENDING` across the FinQuest monorepo (`server/`, `app/`, `docs/`).

## Status Rules

- `[ ]` **PENDING**: Not yet implemented (file missing, `.gitkeep` placeholder, 0-byte stub, or default Flutter template).
- `[-]` **PARTIAL**: Underlying layer (e.g. backend API, SQLite persistence, or HTTP client) is implemented, while `GameStore` wiring, alignment, test/analyzer fixes, or final release verification is still pending.
- `[x]` **DONE**: Implemented and verified against `docs/requirements/fr.md`, `docs/requirements/nfr.md`, and the corresponding verification suite (`flutter analyze` with 0 errors/warnings, `flutter test`, or `npm --prefix server test`).

> Update this file in the same change whenever a task, deliverable file, or `FR`/`NFR` item changes status.

---

## 1. Shared Infrastructure & Monorepo Setup

- [x] **CI Workflows:** `.github/workflows/server-test.yml` and `.github/workflows/app-test.yml`.
- [x] **Express + MySQL Backend (`server/`):** Auth (`/api/v1/auth/*`) and Cloud Sync (`/api/v1/sync/*`) endpoints + 17/17 passing automated tests (`npm --prefix server test`).
- [-] **Shared `app/pubspec.yaml` Dependencies & Assets:**
  - Installed: `provider`, `sqflite`, `path`, `http`, `intl`, `google_fonts`, `flutter_local_notifications`, `timezone`, `cached_network_image`.
  - Declared assets: `assets/images/avatar/` (10 PNGs) and `assets/images/monster/` (3 PNGs).
  - Remaining gaps/regressions: `flutter_secure_storage` was dropped in PR #5 (breaking `token_storage.dart`), `google_fonts` is outside the locked offline dependency list in `docs/PRD.md`, and bundled offline `.ttf` fonts (`Pixelify Sans`, `Plus Jakarta Sans`) are still pending.

---

## 2. Per-Member Task & File Checklist

### Member 1 — Backend, SQLite, Sync, Auth UI & Release (`feat/server-auth-release`)

- [x] `server/database/schema.sql` (`users` and `user_backups` MySQL tables)
- [x] `server/src/index.js`, `server/src/config/db.js`, `server/src/middleware/auth.middleware.js`
- [x] `server/src/routes/auth.routes.js` & `server/src/controllers/auth.controller.js` (`register`, `login`, `me`, `logout`)
- [x] `server/src/routes/sync.routes.js` & `server/src/controllers/sync.controller.js` (`backup`, `restore`)
- [x] `server/tests/auth.test.js` & `server/tests/sync.test.js` (17/17 passing via `npm --prefix server test`; MySQL integration mode supported via `TEST_WITH_MYSQL=1`)
- [x] `app/lib/models/user_session.dart` (`UserSession` immutable model; 0 analyzer issues)
- [x] `app/lib/services/auth_api_service.dart` (Auth HTTP client, 10s timeout, Indonesian error mapping; 0 analyzer issues; wiring into active `GameStore` pending)
- [x] `app/lib/services/sync_api_service.dart` (Backup/Restore HTTP client, 404 handling; 0 analyzer issues; wiring into active `GameStore` pending)
- [-] `app/lib/services/database_helper.dart` (rewritten in PR #5 with full CRUD, atomic mutations, and `exportSnapshot`/`importSnapshot`; downgraded from `[x]` due to breaking `app/lib/state/game_store.dart`, `'sushi'` vs `'ongkir'` divergence, and red `app/` analyzer/test baseline)
- [-] `app/lib/services/token_storage.dart` (implemented, downgraded from `[x]` because `flutter_secure_storage` was removed from `app/pubspec.yaml` causing 4 analyzer errors)
- [-] `app/test/auth_sync_services_test.dart` (unit tests written, 0 analyzer issues; pending passing `flutter test` run)
- [-] `README.md` (setup, features, and commands documented; final release verification pass and sync-mode alignment pending)
- [-] `app/lib/screens/profile/login_screen.dart` (UI implemented, 0 analyzer issues; currently unwired from `CloudSyncCard`/`ProfileScreen` and `flutter test` failing)
- [-] `app/lib/screens/profile/register_screen.dart` (UI implemented, 0 analyzer issues; currently unwired from `CloudSyncCard`/`ProfileScreen` and `flutter test` failing)
- [-] `app/lib/screens/profile/widgets/cloud_sync_card.dart` (mounted in `ProfileScreen`, but PR #5 switched it to `MockSyncService` local JSON simulation instead of real Express sync and broke `auth_sync_ui_test.dart`)
- [-] `app/test/auth_sync_ui_test.dart` (6 analyzer/compile errors due to `CloudSyncCard` constructor mismatch after PR #5)
- [-] `app/android/app/src/main/AndroidManifest.xml` (minimal permissions `INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, app label `FinQuest`, `res/xml/network_security_config.xml`, and `ScheduledNotificationBootReceiver` added; `ScheduledNotificationReceiver` and device verification pending)
- [-] `app/android/app/build.gradle.kts` (`applicationId` and core library desugaring `desugar_jdk_libs:2.1.4` configured; release signing via `key.properties` still pending — currently uses `debug` signing config)
- [ ] Custom launcher icon (`ic_launcher`) and signed obfuscated release AAB/APK (`--obfuscate --split-debug-info=build/symbols`)

### Member 2 — Game Mechanics, External API (NewsAPI) & Quest UI (`feat/game-logic-quest`)

- [ ] `app/lib/core/constants/api_endpoints.dart` (not created; `API_URL` and `NEWS_API_KEY` are inlined inside service files)
- [-] `app/lib/core/constants/avatar_catalog.dart` (implemented as `EquipmentCatalog` in `app/lib/models/equipment_item.dart` with 9 items across `armor`/`headgear`/`weapon` and ATK/Shield stats; `hair` slot omitted and path differs from spec)
- [-] `app/lib/core/constants/game_rules.dart` (implemented at `app/lib/providers/game_rules.dart` with all pure RPG battle, overage, shield, rollover, and health ratio formulas; path differs from spec and `flutter test` not yet green)
- [-] `app/lib/models/{budget,claimed_article,equipment_item,game_results,game_state,monster,news_article,transaction_item}.dart` (all core immutable models implemented with 0 analyzer issues; naming differs from `docs/team-division.md` and `flutter test` pending)
- [-] `app/lib/services/news_service.dart` (NewsAPI HTTP GET, 10s timeout, Indonesian error mapping, and local fallback articles implemented; pending `flutter test`)
- [-] `app/lib/state/game_store.dart` & `app/lib/providers/game_store.dart` (full RPG battle, budget, quest, equipment shop, and `NotificationService` logic implemented in `providers/game_store.dart`; duplicate broken `state/game_store.dart` causes 8 analyzer errors and `providers/game_store.dart` still uses `MockSyncService` instead of Express backend services)
- [-] `app/lib/screens/quest/quest_screen.dart` (implemented with cached `NewsService` Future in `initState()`, search, refresh, claim progress bar, and fallback notice; pending green `flutter analyze`/`flutter test`)
- [-] `app/lib/screens/quest/widgets/{news_card,article_reader_sheet}.dart` (implemented with `CachedNetworkImage(memCacheHeight: 180)`, 10s countdown timer, 3/day & +150 ATK limits; pending green `flutter analyze`/`flutter test`)
- [-] `app/test/{game_rules_test,game_store_test}.dart` (`game_rules_test.dart` and `widget_test.dart` created; `game_store_test.dart` still missing and `flutter test` suite currently failing)

### Member 3 — Design System, Navigation Shell & Arena UI (`feat/theme-arena-ui`)

- [-] `app/lib/core/theme/app_theme.dart` (`AppColors`, `AppTheme.light`, `AppTheme.dark`, `GameColors` implemented; deviates from `docs/DESIGN.md` Parchment/Forest pixel theme by using Royal Purple + `google_fonts` `Plus Jakarta Sans` without offline `Pixelify Sans` — code/docs alignment pending)
- [-] `app/lib/core/utils/{formatters,validators}.dart` (implemented at `app/lib/utils/{formatters,validators}.dart` with `formatRupiah`, `formatDate`, `formatShortDate`, `dateKey`, `todayKey`, `tabularStyle`, and Indonesian `Validators`; path differs from spec and `flutter test` pending)
- [-] `app/lib/widgets/{hero_avatar,hp_bar,responsive_body}.dart` (all 3 implemented plus `soft_card.dart` and `state_view.dart`; `HeroAvatar` uses `FilterQuality.medium` and 3 slots without `hair`; pending green `flutter test`)
- [-] `app/lib/main.dart` (`initializeDateFormatting('id_ID')`, `NotificationService.init()`, `ChangeNotifierProvider<GameStore>`, and `AppTheme.light`/`dark` wired; still injects `MockSyncService` instead of real backend services)
- [-] `app/lib/screens/main_navigation_screen.dart` (`NavigationBar`, `IndexedStack`, and `WidgetsBindingObserver` daily rollover wired; uses 3 tabs with History pushed from Profile instead of 4-tab layout in `docs/PRD.md`/`user-flow.md`)
- [-] `app/lib/screens/arena/arena_screen.dart` & `widgets/{hero_status_card,monster_battle_card,inline_transaction_form}.dart` (full Arena UI, Hero status, Monster battle card with switch/restart/shake animation, inline Saving/Expense form with live overage preview, Victory & Level-Down dialogs implemented; pending green `flutter analyze`/`flutter test` & file-size check)
- [-] `app/assets/images/monster/monster_{kopi,belanja,sushi}.png`, `app/assets/images/avatar/*.png`, and bundled offline fonts (3 monster PNGs and 10 avatar PNGs added; `monster_sushi.png` used instead of `monster_ongkir.png`, and bundled offline `.ttf` fonts are still missing)

### Member 4 — History & Full CRUD UI (`feat/history-crud-ui`)

- [-] `app/lib/screens/history/history_screen.dart` (implemented with totals summary, All/Tabungan/Pengeluaran filter chips, `ListView.separated` up to 100 items, empty/error states, and Undo SnackBar on delete; pending green `flutter analyze`/`flutter test` & navigation alignment)
- [-] `app/lib/screens/history/transaction_detail_screen.dart` (implemented with details, Edit navigation, and Delete confirmation dialog with non-retroactive explanation; pending green `flutter analyze`/`flutter test`)
- [-] `app/lib/screens/history/transaction_edit_screen.dart` (implemented with amount/category/description edit form, fixed type & date, and non-retroactive save; pending green `flutter analyze`/`flutter test`)

### Member 5 — Profile, Daily Budget UI & Local Notifications (`feat/profile-budget-notif`)

- [-] `app/lib/services/notification_service.dart` (implemented with `Asia/Jakarta` 20:00 WIB `zonedSchedule`, Android 13+ `POST_NOTIFICATIONS` permission request, and graceful denial fallback; pending device/test verification)
- [-] `app/lib/screens/profile/profile_screen.dart` (implemented with Hero card + edit name, `EquipmentShopSection`, recent 5 transactions + "Lihat Semua >", daily budget bars + Financial Health badge, 20:00 WIB reminder toggle + rationale dialog, and `CloudSyncCard`; currently 624 lines > ~150-line guideline, and `CloudSyncCard` uses mock sync)
- [-] `app/lib/screens/profile/widgets/budget_settings_sheet.dart` (implemented with keyboard-safe scrollable sheet, 5 categories, `>= 1000` validation, and atomic SQLite update; pending green `flutter analyze`/`flutter test`)
- [-] `app/lib/screens/profile/widgets/avatar_shop_sheet.dart` (implemented inline as `app/lib/screens/profile/widgets/equipment_shop_section.dart` with slot filter chips, Gold display, purchase confirmation dialog, and equip/unequip toggle; pending green `flutter analyze`/`flutter test`)
- [ ] Cross-device QA (airplane mode, Light/Dark WCAG contrast, `360x640` keyboard-open overflow, `600dp+` tablet framing, `--profile` 60 fps check)

---

## 3. Functional Requirements (`FR1`–`FR15`) Gap Matrix

| FR | Feature | Status | Completed Layer(s) | Remaining Gap(s) |
| :--- | :--- | :--- | :--- | :--- |
| `FR1` | Offline-first startup & Arena entry | `PARTIAL` | `DatabaseHelper`, `providers/game_store.dart`, `main.dart`, `MainNavigationScreen`, `ArenaScreen` | Fix 19 `flutter analyze` errors, resolve duplicate `state/game_store.dart`, align 3-tab vs 4-tab spec, pass `flutter test` |
| `FR2` | Log saving, attack monster, heal & victory | `PARTIAL` | `GameRules`, `DatabaseHelper`, `providers/game_store.dart`, `ArenaScreen`, `InlineTransactionForm`, Victory dialog | Align `'sushi'` vs `'ongkir'` monster ID/asset with docs, add `game_store_test.dart`, pass `flutter analyze`/`flutter test` |
| `FR3` | Log expense & new-overage penalty | `PARTIAL` | `GameRules.newOverage`, `DatabaseHelper`, `providers/game_store.dart`, `InlineTransactionForm` preview, Level-Down dialog | Add `game_store_test.dart` coverage and pass `flutter analyze`/`flutter test` |
| `FR4` | Daily rollover (+25 HP/day) | `PARTIAL` | `GameRules.calculateDailyRegen`, `DatabaseHelper`, `providers/game_store.dart`, `WidgetsBindingObserver` in `MainNavigationScreen` | Verify with `game_store_test.dart` and pass `flutter analyze`/`flutter test` |
| `FR5` | Daily budget limits & Financial Health ratio | `PARTIAL` | `GameRules`, `DatabaseHelper`, `providers/game_store.dart`, `ProfileScreen`, `BudgetSettingsSheet` | Split `ProfileScreen` (`624` lines > `~150` target) and pass `flutter analyze`/`flutter test` |
| `FR6` | Daily 20:00 WIB reminder notification | `PARTIAL` | `NotificationService`, `providers/game_store.dart`, `ProfileScreen` toggle & rationale dialog, `AndroidManifest.xml` boot receiver, desugaring | Add `ScheduledNotificationReceiver` if required and verify Android 13+ permission denial fallback on device |
| `FR7` | Transaction history & detail view | `PARTIAL` | `DatabaseHelper.loadRecentTransactions()`, `HistoryScreen`, `TransactionDetailScreen`, `ProfileScreen` shortcut | Align navigation (Profile push vs bottom tab) and pass `flutter analyze`/`flutter test` |
| `FR8` | Edit transaction (non-retroactive) | `PARTIAL` | `DatabaseHelper.updateTransaction()`, `providers/game_store.dart`, `TransactionEditScreen` | Add `game_store_test.dart` verification and pass `flutter analyze`/`flutter test` |
| `FR9` | Delete transaction with confirmation & undo | `PARTIAL` | `DatabaseHelper.deleteTransaction()`, `restoreTransaction()`, `providers/game_store.dart`, `TransactionDetailScreen`, `HistoryScreen` Undo SnackBar | Add `game_store_test.dart` verification and pass `flutter analyze`/`flutter test` |
| `FR10` | Fetch & read financial news (NewsAPI) | `PARTIAL` | `NewsArticle`, `NewsService` (with Indonesian fallback), `QuestScreen`, `NewsCard` | Extract `api_endpoints.dart` if required, add unit/widget tests, pass `flutter analyze`/`flutter test` |
| `FR11` | Claim `+50` attack buff (10s timer, 3/day) | `PARTIAL` | `DatabaseHelper`, `providers/game_store.dart`, `ArticleReaderSheet` 10s countdown & limits | Add `game_store_test.dart` coverage and pass `flutter analyze`/`flutter test` |
| `FR12` | Optional Register, Login & Logout | `PARTIAL` | `server/` auth API + 10 tests, `UserSession`, `TokenStorage`, `AuthApiService`, `LoginScreen`, `RegisterScreen`, `CloudSyncCard` | Restore `flutter_secure_storage`, wire `providers/game_store.dart` + `CloudSyncCard` to `AuthApiService` instead of `MockSyncService`, fix `auth_sync_ui_test.dart` |
| `FR13` | Manual Cloud Backup to MySQL | `PARTIAL` | `server/` `POST /api/v1/sync/backup` + tests, `DatabaseHelper.exportSnapshot()`, `SyncApiService.backup()`, `CloudSyncCard` | Wire `providers/game_store.dart` + `CloudSyncCard` to `SyncApiService` instead of `MockSyncService`, fix `auth_sync_ui_test.dart` |
| `FR14` | Manual Cloud Restore from MySQL | `PARTIAL` | `server/` `GET /api/v1/sync/restore` + tests, `DatabaseHelper.importSnapshot()`, `SyncApiService.restore()`, `CloudSyncCard` | Wire `providers/game_store.dart` + `CloudSyncCard` to `SyncApiService` instead of `MockSyncService`, fix `auth_sync_ui_test.dart` |
| `FR15` | Avatar shop & layered pixel hero | `PARTIAL` | `EquipmentCatalog`, `EquipmentItem`, `DatabaseHelper`, `providers/game_store.dart`, `HeroAvatar`, `EquipmentShopSection`, 10 avatar PNGs | Align `hair` slot / `FilterQuality.none` vs `medium` with docs, add tests, pass `flutter analyze`/`flutter test` |

---

## 4. Non-Functional & Release Readiness (`NFR1`–`NFR9`) Gap Summary

| ID | Target | Status | Remaining Gap(s) |
| :--- | :--- | :--- | :--- |
| `NFR1` | 60 fps scrolling & scoped rebuilds | `PARTIAL` | `context.select`, `ListView.separated`, `CachedNetworkImage(memCacheHeight: 180)` implemented; `--profile` 60 fps verification pending |
| `NFR2` | 100% offline reliability & atomic writes | `PARTIAL` | `DatabaseHelper` atomic transactions & offline `NewsService` fallback implemented; `google_fonts` runtime fetch vs bundled `.ttf` fonts and airplane-mode QA pending |
| `NFR3` | Token security, JWT ownership, obfuscation, minimal permissions | `PARTIAL` | `server/` JWT isolation, `AuthApiService`/`SyncApiService`, `AndroidManifest.xml` permissions done; `flutter_secure_storage` dropped in `pubspec.yaml`, `MockSyncService` active in UI, `--obfuscate` release build pending |
| `NFR4` | Material 3 theme, WCAG contrast, Light/Dark, `ResponsiveBody` | `PARTIAL` | `AppTheme.light`/`dark`, `GameColors`, `ResponsiveBody`, all screens implemented; Royal Purple + `google_fonts` deviates from `docs/DESIGN.md`, dual-theme & `360x640` QA pending |
| `NFR5` | P12 layering, 0 analyzer errors/warnings, widgets <= 150 lines | `PARTIAL` | `server/` passes; `app/` fails `flutter analyze` with 19 issues (18 errors, 1 info), duplicate `state/game_store.dart` exists, and several UI files (e.g., `profile_screen.dart` 624 lines) exceed `~150` lines |
| `NFR6` | Android 13+ notification permission & graceful denial | `PARTIAL` | `NotificationService`, `AndroidManifest.xml` (`POST_NOTIFICATIONS`), and `ProfileScreen` toggle + denial SnackBar implemented; device QA pending |
| `NFR7` | Integer Rupiah math, SQLite `CHECK`/FK constraints, atomic restore | `PARTIAL` | Integer math, SQLite `CHECK`/FK constraints, and atomic restore implemented; `game_store_test.dart` missing and `flutter test` failing |
| `NFR8` | `id_ID` currency (`formatRupiah`) & date formatting | `PARTIAL` | `formatters.dart` (`formatRupiah`, `formatDate`, `tabularStyle`) and `initializeDateFormatting('id_ID')` implemented across screens; `flutter test` verification pending |
| `NFR9` | Permanent `applicationId`, signed AAB/APK release, `README.md` | `PARTIAL` | `applicationId` (`id.ac.telkomuniversity.finquest`), `version: 1.0.0+1`, and `README.md` set; release signing (`key.properties`), custom `ic_launcher`, and signed obfuscated build pending |
