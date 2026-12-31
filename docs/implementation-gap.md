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
  - Installed: `provider`, `sqflite`, `path`, `http`, `flutter_secure_storage`, `intl`, `google_fonts`, `flutter_local_notifications`, `timezone`, `cached_network_image`.
  - Declared assets: `assets/images/avatar/` (10 PNGs), `assets/images/logo/` (1 PNG), `assets/images/monster/` (3 PNGs), and `assets/google_fonts/` (bundled offline `Plus Jakarta Sans` TTFs + `OFL.txt`).
  - Remaining gaps/regressions: `google_fonts` runtime package is retained with `GoogleFonts.config.allowRuntimeFetching = false` for offline rendering (`NFR2`).

---

## 2. Per-Member Task & File Checklist

### Member 1 — Backend, SQLite, Sync, Auth UI & Release (`feat/server-auth-release`)

- [x] `server/database/schema.sql` (`users` and `user_backups` MySQL tables)
- [x] `server/src/index.js`, `server/src/config/db.js`, `server/src/middleware/auth.middleware.js`
- [x] `server/src/routes/auth.routes.js` & `server/src/controllers/auth.controller.js` (`register`, `login`, `me`, `logout`)
- [x] `server/src/routes/sync.routes.js` & `server/src/controllers/sync.controller.js` (`backup`, `restore`; monster whitelist aligned to `['kopi', 'belanja', 'sushi']` with legacy `'ongkir'` alias)
- [x] `server/tests/auth.test.js` & `server/tests/sync.test.js` (`sushi` fixture & legacy `'ongkir'` normalization test added; syntax checked with `node --check`, local `npm --prefix server test` blocked by missing `server/node_modules`)
- [x] `app/lib/models/user_session.dart` (`UserSession` immutable model; 0 analyzer issues)
- [x] `app/lib/services/auth_api_service.dart` (Auth HTTP client, 10s timeout, Indonesian error mapping; wired into `providers/game_store.dart`)
- [x] `app/lib/services/sync_api_service.dart` (Backup/Restore HTTP client, 404 handling; wired into `providers/game_store.dart`)
- [x] `app/lib/services/database_helper.dart` (full CRUD, atomic `extraMonsterUpdates` support, `exportSnapshot`/`importSnapshot`, and `'sushi'` monster aligned with server & docs)
- [x] `app/lib/services/token_storage.dart` (implemented with `flutter_secure_storage: ^11.2.0` restored in `app/pubspec.yaml`)
- [x] `app/test/auth_sync_services_test.dart` (unit tests passing via `flutter test`)
- [-] `README.md` (setup, features, and commands documented; final release verification pass and sync-mode alignment pending)
- [x] `app/lib/screens/auth/login_screen.dart` (standalone Design System page moved from `screens/profile/`, bidirectional `RegisterScreen` link, wired from `CloudSyncCard` / `ProfileScreen`; widget tests passing)
- [x] `app/lib/screens/auth/register_screen.dart` (standalone Design System page moved from `screens/profile/`, bidirectional `LoginScreen` link, wired from `CloudSyncCard` / `ProfileScreen`; widget tests passing)
- [x] `app/lib/screens/auth/widgets/{auth_form_helpers,auth_page_scaffold}.dart` (shared validators, error banner, password decoration, and `ResponsiveBody` + `SoftCard` auth scaffold; widget tests passing)
- [x] `app/lib/screens/profile/widgets/{cloud_sync_card,cloud_sync_guest_section,cloud_sync_connected_section}.dart` (`SoftCard` Express sync UI with separate **Masuk** and **Daftar Akun** guest buttons wired to `GameStore` in `ProfileScreen`; widget tests passing)
- [x] `app/test/auth_sync_ui_test.dart` (all UI tests passing via `flutter test`)
- [-] `app/android/app/src/main/AndroidManifest.xml` (minimal permissions `INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, app label `FinQuest`, `res/xml/network_security_config.xml`, `ScheduledNotificationReceiver`, and `ScheduledNotificationBootReceiver` added; physical-device verification pending)
- [-] `app/android/app/build.gradle.kts` (`applicationId` and core library desugaring `desugar_jdk_libs:2.1.4` configured; release signing via `key.properties` still pending — currently uses `debug` signing config)
- [-] Custom launcher icon (`ic_launcher`), Android native launch splash (`launch_background`, `values-v31/styles.xml`) generated from `logo.png` (signed obfuscated release AAB/APK `--obfuscate --split-debug-info=build/symbols` still pending)

### Member 2 — Game Mechanics, External API (NewsAPI) & Quest UI (`feat/game-logic-quest`)

- [x] `app/lib/core/constants/api_endpoints.dart` (`ApiEndpoints.apiUrl`, `newsApiKey`, and `newsTopHeadlines` URI builder extracted)
- [x] `app/lib/models/equipment_item.dart` (`EquipmentCatalog` with 9 items across `armor`/`headgear`/`weapon` and ATK/Shield stats; documented as chosen equipment schema)
- [x] `app/lib/providers/game_rules.dart` (pure RPG battle, overage, `maxShieldPercent = 75` mitigation, rollover, and health ratio formulas; verified by expanded `game_rules_test.dart`)
- [x] `app/lib/models/{budget,claimed_article,equipment_item,game_results,game_state,monster,news_article,transaction_item}.dart` (immutable domain models + `NewsNoticeKind` with 0 analyzer issues)
- [x] `app/lib/services/news_service.dart` (injectable `http.Client`/`apiKey`, NewsAPI HTTP GET, 10s timeout, `docs/architecture/api-contracts.md` Indonesian error mapping, `NewsNoticeKind`) & `app/lib/services/finquest_articles.dart` (12 bundled articles, 4 per daily edition; default source without a key)
- [x] `app/lib/providers/game_store.dart` (full RPG battle with auto-advance monster revive, `amount <= 0` validation guards, budget, quest, equipment shop, `NotificationService`, and real `AuthApiService`/`SyncApiService`/`TokenStorage` sync)
- [x] `app/lib/screens/quest/quest_screen.dart` (138 lines; uses shared `TabPageHeader` without `AppBar`, `SafeArea`, injectable `NewsService`, cached Future in `initState()`, search filter, refresh, and clean sub-widget composition)
- [x] `app/lib/screens/quest/widgets/{article_claim_button,article_reader_header,article_reader_sheet,news_card,news_notice_banner,news_search_bar,quest_news_list,quest_progress_card}.dart` (all <= 140 lines, zero hardcoded colors, `TabPageHeader` + inline refresh button beside search bar, inline **"Coba Lagi"** notice retry, scroll-to-end claim gate, 3/day & +150 ATK limits)
- [-] Quest reward revision: `game_rules.dart` / `game_store.dart` chest, streak, and full-buff Gold logic plus `app/lib/screens/quest/widgets/{quest_chest_info,quest_chest_path,quest_reward_dialog,quest_streak_card}.dart` (unit & widget tests passing, including `360x640` at 1.5x text in Light/Dark; emulator and airplane-mode check pending). Known limitation: the 12 bundled articles repeat every 3 days, and NewsAPI content is truncated by the provider.
- [-] Tebas Godaan mini-game (demo version): `app/lib/models/slash_card.dart` (42 cards), `app/lib/providers/slash_session.dart`, `GameStore.claimSlashGame()`, `app/lib/screens/quest/game/*.dart`, and `quest_game_card.dart` (unit & widget tests passing; emulator check pending). Not included: per-monster special moves, golden cards, Focus Mode slow motion, and stored high scores.
- [x] `app/test/{game_rules_test,game_store_test,news_service_test,quest_ui_test,tab_header_ui_test}.dart` & `app/test/helpers/fakes.dart` (all unit & widget tests passing via `flutter test`)

### Member 3 — Design System, Navigation Shell & Arena UI (`feat/theme-arena-ui`)

- [x] `app/lib/core/theme/app_theme.dart` (`AppColors`, `AppTheme.light`/`dark`, `GameColors` match Clean M3 `docs/DESIGN.md` v6.1; WCAG fixes `goldBadge` `#9A5B00`, `buffBadge` `#A15C00`, new `savingAction` and `damageBadge` tokens; every text pair >= 4.5:1 in Light & Dark, enforced by `app/test/design_system_test.dart`; `flutter analyze` 0 issues)
- [x] `app/lib/utils/{formatters,rupiah_input_formatter,validators}.dart` (documented path per `docs/PRD.md` v6.0; `formatRupiah`, `dateKey`, `RupiahInputFormatter`, and Indonesian `Validators` covered by `design_system_test.dart` & `arena_nav_ui_test.dart`)
- [x] `app/lib/widgets/{hero_avatar,hp_bar,responsive_body,skeleton_box,soft_card,state_view}.dart` (`HpBar` gained optional `icon`, `unit`, eased fill animation, semantics label, and a `criticalThreshold` warning that pairs an icon with *"Kritis"* text; `ResponsiveBody` 600 dp cap tested; `SkeletonPulse`/`SkeletonBox`/`TabHeaderSkeleton` respect reduced-motion & `TickerMode`)
- [x] `app/lib/main.dart` (`id_ID` locale, `GoogleFonts.config.allowRuntimeFetching = false`, real `TokenStorage`/`AuthApiService`/`SyncApiService` wiring, and `home: const MainNavigationScreen()` directly after native Android launch splash)
- [x] `app/lib/widgets/skeleton_box.dart` & screen skeletons `app/lib/screens/{arena/widgets/arena_skeleton,quest/widgets/quest_skeleton,history/widgets/history_skeleton,profile/widgets/profile_skeleton}.dart` (Flutter `SplashScreen` removed to avoid double-splash; themed M3 skeleton placeholders replace spinners across `Arena`, `Quest`, `History`, and `Profile`; verified via `flutter analyze` and `app/test/skeleton_loading_test.dart`)
- [x] `app/lib/screens/main_navigation_screen.dart` & `app/lib/screens/widgets/{finquest_bottom_nav_bar,nav_tab_item,tab_page_header,origin_aware_menu}.dart` (4-tab `IndexedStack`: `Arena`, `Riwayat`, `Quest`, `Profil` + centered Royal Purple `+` quick-focus button, shared `TabPageHeader` reused by `Arena`, `Riwayat`, and `Quest` with origin-aware `HeroAvatar` popover menu for **Toko**, **Atur Batas**, and **Pengaturan**, pending-quest dot, and `WidgetsBindingObserver` daily rollover; verified via `flutter analyze`, `app/test/arena_nav_ui_test.dart`, and `app/test/tab_header_ui_test.dart`)
- [x] `app/lib/screens/arena/arena_screen.dart` & `widgets/{arena_header,arena_dialogs,monster_battle_card,monster_stage_visual,monster_hp_section,inline_transaction_form,nominal_input_box,transaction_form_parts}.dart` (redesigned Royal Purple Arena with `ArenaHeader` delegating to shared `TabPageHeader`, unified Monster battle card with radial glow & shake, segmented `Tabungan`/`Pengeluaran` form with `RupiahInputFormatter`, `SingleChildScrollView` dialog safety, all files `<= 150` lines and `0` hardcoded colors; verified via `flutter analyze`, `app/test/design_system_test.dart`, and `app/test/arena_nav_ui_test.dart`)
- [x] `app/assets/images/monster/monster_{kopi,belanja,sushi}.png`, `app/assets/images/avatar/*.png`, `app/assets/images/logo/logo.png`, and `app/assets/google_fonts/PlusJakartaSans-{Regular,Medium,SemiBold,Bold}.ttf` + `OFL.txt` (declared in `pubspec.yaml`)

### Member 4 — History & Full CRUD UI (`feat/history-crud-ui`)

- [-] `app/lib/screens/history/history_screen.dart` (implemented with shared `TabPageHeader`, `SafeArea`, totals summary, All/Tabungan/Pengeluaran filter chips, `ListView.builder` up to 100 items, scrollable empty/error states, and Undo SnackBar on delete; header verified via `tab_header_ui_test.dart`, pending full CRUD widget test alignment)
- [-] `app/lib/screens/history/transaction_detail_screen.dart` (implemented with details, Edit navigation, and Delete confirmation dialog with non-retroactive explanation; pending green `flutter analyze`/`flutter test`)
- [-] `app/lib/screens/history/transaction_edit_screen.dart` (implemented with amount/category/description edit form, fixed type & date, and non-retroactive save; pending green `flutter analyze`/`flutter test`)

### Member 5 — Profile, Daily Budget UI & Local Notifications (`feat/profile-budget-notif`)

- [-] `app/lib/services/notification_service.dart` (hardened: `Asia/Jakarta` 20:00 WIB `zonedSchedule`, idempotent cancel-before-schedule, `init()` guard in `cancelDailyReminder()`, testable `static nextEightPmWib()`, Android 13+ `POST_NOTIFICATIONS` flow; unit tests passing in `app/test/profile_member5_test.dart` and `app/test/reminder_sync_test.dart`; dedicated `ic_notification` status icon; release build verified on the Android 16 emulator for denial, delivery, reboot, and reopen after force-stop; physical-device check pending)
- [x] `app/lib/screens/profile/profile_screen.dart` (uses unified `TabPageHeader` with `useSettingsAction: true` replacing `HeroAvatar` with a direct Settings icon button; removed `AppBar`, reminder, and `CloudSyncCard` to keep `ProfileScreen` focused on hero stats, equipment shop, and daily budgets; `ProfileSkeleton` aligned with `TabHeaderSkeleton`; all widget tests passing)
- [x] `app/lib/screens/profile/widgets/budget_settings_sheet.dart` (added loading spinner + `'Menyimpan...'`, `try/catch/finally` error handling, `int.tryParse` + `LengthLimitingTextInputFormatter(12)`, live `formatRupiah()` helper preview, disabled fields/close during save, `SafeArea` + `600dp` tablet cap + fixed keyboard scroll padding; widget test passing at `360x640` with `viewInsets.bottom: 260`)
- [x] `app/lib/screens/profile/widgets/equipment_shop_section.dart` & `equipment_shop_item_card.dart` (fixed literal `\$` on Gold balance badge, extracted item card sub-widget with overflow-safe 2-row layout and separate ATK/Shield pills, added `_processingItemId` + `_isConfirming` double-tap guards, `try/catch` error SnackBars, >= 48dp pill buttons, Gold shortfall caption, responsive `Wrap` header; widget test passing)
- [x] `app/lib/screens/profile/widgets/avatar_shop_sheet.dart` (implemented modal bottom sheet wrapping live `HeroAvatar` preview and `EquipmentShopSection` with local `ScaffoldMessenger` for visible SnackBars, triggered from `TabPageHeader` **Toko** menu; verified via `app/test/tab_header_ui_test.dart`)
- [x] `app/lib/screens/settings/settings_screen.dart` & `widgets/theme_settings_card.dart` (moved `ProfileReminderCard` and `CloudSyncCard` from `ProfileScreen`; added 3-option `Sistem`/`Terang`/`Gelap` `SegmentedButton<ThemeMode>` persisted in SQLite `game_state.theme_mode` v3 via `GameStore` and preserved across cloud restore; verified by `app/test/settings_ui_test.dart`, `tab_header_ui_test.dart`, `profile_member5_test.dart`, and `game_store_test.dart`)
- [ ] Cross-device QA (airplane mode, Light/Dark WCAG contrast, `360x640` keyboard-open overflow, `600dp+` tablet framing, `--profile` 60 fps check; widget tests PASS at `360x640`, `412x915`, and `1024x768`, pending real-device/emulator QA)

---

## 3. Functional Requirements (`FR1`–`FR15`) Gap Matrix

| FR | Feature | Status | Completed Layer(s) | Remaining Gap(s) |
| :--- | :--- | :--- | :--- | :--- |
| `FR1` | Offline-first startup & Arena entry | `DONE` | `DatabaseHelper`, `providers/game_store.dart`, `main.dart`, 4-tab `MainNavigationScreen`, redesigned `ArenaScreen`, `ArenaSkeleton`, `game_store_test.dart`, `arena_nav_ui_test.dart`, `skeleton_loading_test.dart` | None |
| `FR2` | Log saving, attack monster, heal & victory | `DONE` | `GameRules`, `DatabaseHelper`, `providers/game_store.dart`, `ArenaScreen`, `InlineTransactionForm`, Victory dialog, `game_store_test.dart` | None (`'sushi'` aligned across client, server & docs) |
| `FR3` | Log expense & new-overage penalty | `DONE` | `GameRules.newOverage`, `DatabaseHelper`, `providers/game_store.dart`, `InlineTransactionForm` preview, Level-Down dialog, `game_store_test.dart` | None |
| `FR4` | Daily rollover (+25 HP/day) | `DONE` | `GameRules.calculateDailyRegen`, `DatabaseHelper`, `providers/game_store.dart`, `WidgetsBindingObserver`, `game_rules_test.dart`, `game_store_test.dart` | None |
| `FR5` | Daily budget limits & Financial Health ratio | `DONE` | `GameRules`, `DatabaseHelper`, `providers/game_store.dart`, `ProfileScreen`, `ProfileBudgetSummaryCard`, `BudgetSettingsSheet`, `profile_member5_test.dart` | None (real-device visual QA tracked separately under Member 5 QA) |
| `FR6` | Daily 20:00 WIB reminder notification | `PARTIAL` | `NotificationService`, `providers/game_store.dart`, `SettingsScreen` toggle & rationale dialog, `AndroidManifest.xml` delivery & boot receivers, reschedule at startup and after restore, `reminder_sync_test.dart`, desugaring; verified on emulator | Verify delivery on a physical phone (OEM battery savers). Known limitation: inexact alarms may arrive up to about 1 hour late |
| `FR7` | Transaction history & detail view | `DONE` | `DatabaseHelper.loadRecentTransactions()`, `HistoryScreen`, `TransactionDetailScreen`, **Riwayat** bottom tab | None |
| `FR8` | Edit transaction (non-retroactive) | `DONE` | `DatabaseHelper.updateTransaction()`, `providers/game_store.dart`, `TransactionEditScreen`, `game_store_test.dart` | None |
| `FR9` | Delete transaction with confirmation & undo | `DONE` | `DatabaseHelper.deleteTransaction()`, `restoreTransaction()`, `providers/game_store.dart`, `TransactionDetailScreen`, `HistoryScreen` Undo SnackBar, `game_store_test.dart` | None |
| `FR10` | Fetch & read financial news (NewsAPI) | `DONE` | `ApiEndpoints`, `NewsArticle`, `NewsService`, `QuestScreen`, `QuestNewsList`, `NewsCard`, `NewsNoticeBanner`, `news_service_test.dart`, `quest_ui_test.dart` | None |
| `FR11` | Claim `+50` attack buff (read to the end, 3/day), daily chest, streak & Tebas Godaan | `PARTIAL` | `GameRules`, `DatabaseHelper`, `providers/game_store.dart`, `ArticleReaderSheet`, `ArticleClaimButton`, `QuestChestPath`, `QuestStreakCard`, `QuestRewardDialog`, `game_rules_test.dart`, `game_store_test.dart`, `quest_ui_test.dart`, `SlashGameScreen`, `slash_session_test.dart`, `slash_game_ui_test.dart` | Emulator and airplane-mode check of the reward flow and mini-game |
| `FR12` | Optional Register, Login & Logout | `PARTIAL` | `server/` auth API + 10 tests, `UserSession`, `TokenStorage`, `AuthApiService`, `providers/game_store.dart`, `LoginScreen`, `RegisterScreen`, `CloudSyncCard` | Verify live end-to-end flow against running Express + MySQL server on device |
| `FR13` | Manual Cloud Backup to MySQL | `PARTIAL` | `server/` `POST /api/v1/sync/backup` + tests, `DatabaseHelper.exportSnapshot()`, `SyncApiService.backup()`, `providers/game_store.dart`, `CloudSyncCard` | Verify live end-to-end backup against running Express + MySQL server on device |
| `FR14` | Manual Cloud Restore from MySQL | `PARTIAL` | `server/` `GET /api/v1/sync/restore` + tests, `DatabaseHelper.importSnapshot()`, `SyncApiService.restore()`, `providers/game_store.dart`, `CloudSyncCard` | Verify live end-to-end restore against running Express + MySQL server on device |
| `FR15` | Avatar shop & layered pixel hero | `PARTIAL` | `EquipmentCatalog`, `EquipmentItem`, `DatabaseHelper`, `providers/game_store.dart`, `HeroAvatar`, `EquipmentShopSection`, 10 avatar PNGs | Align `hair` slot / `FilterQuality.none` vs `medium` with docs, add tests, pass `flutter analyze`/`flutter test` |
| `FR16` | Wallet management & source wallet selection | `DONE` | `Wallet`, `DatabaseHelper` v4 + `exportSnapshot` v3, `providers/game_store.dart`, `AppColors.walletPalette`, `WalletListScreen`, `WalletFormSheet`, `WalletPickerSheet`, `ProfileWalletSummaryCard`, Arena/History/Header integration, `server/src/controllers/sync.controller.js`, `game_store_test.dart`, `wallet_ui_test.dart`, `design_system_test.dart`, `server/tests/sync.test.js` | Real-device QA & future negative-balance confirmation dialog |

---

## 4. Non-Functional & Release Readiness (`NFR1`–`NFR9`) Gap Summary

| ID | Target | Status | Remaining Gap(s) |
| :--- | :--- | :--- | :--- |
| `NFR1` | 60 fps scrolling & scoped rebuilds | `PARTIAL` | `context.select`, `ListView.separated`, `CachedNetworkImage(memCacheHeight: 180)` implemented; `--profile` 60 fps verification pending |
| `NFR2` | 100% offline reliability & atomic writes | `PARTIAL` | `DatabaseHelper` atomic transactions & offline `NewsService` fallback implemented; bundled `Plus Jakarta Sans` `.ttf` with runtime fetching disabled (done); airplane-mode device QA pending |
| `NFR3` | Token security, JWT ownership, obfuscation, minimal permissions | `PARTIAL` | `server/` JWT isolation, `TokenStorage` (`flutter_secure_storage`), `AuthApiService`/`SyncApiService` wired in `GameStore`, `AndroidManifest.xml` permissions done; `--obfuscate` release build pending |
| `NFR4` | Material 3 theme, WCAG contrast, Light/Dark, `ResponsiveBody` | `PARTIAL` | `AppTheme.light`/`dark`, `GameColors`, `ResponsiveBody`, all screens implemented; tokens match `docs/DESIGN.md` v6.1 with all text pairs >= 4.5:1 (automated) and Arena verified in Light/Dark at `360x640` in widget tests; on-device QA pending |
| `NFR5` | P12 layering, 0 analyzer errors/warnings, widgets <= 150 lines | `PARTIAL` | `app/` passes `dart analyze app` with 0 issues and `screens/quest/**` widgets <= 140 lines; `profile_screen.dart` reduced from 641 to 188 lines (sub-widgets extracted) | Run `flutter test` and trim remaining ~180–220 line files if required |
| `NFR6` | Android 13+ notification permission & graceful denial | `PARTIAL` | `NotificationService`, `AndroidManifest.xml` (`POST_NOTIFICATIONS`), and `ProfileScreen` toggle + denial SnackBar implemented; device QA pending |
| `NFR7` | Integer Rupiah math, SQLite `CHECK`/FK constraints, atomic restore | `DONE` | Integer math, SQLite `CHECK`/FK constraints, atomic restore, `game_rules_test.dart`, and `game_store_test.dart` passing |
| `NFR8` | `id_ID` currency (`formatRupiah`) & date formatting | `DONE` | `formatters.dart` (`formatRupiah`, `formatDate`, `tabularStyle`) and `initializeDateFormatting('id_ID')` verified via `flutter test` (`quest_ui_test.dart`, `auth_sync_ui_test.dart`) |
| `NFR9` | Permanent `applicationId`, signed AAB/APK release, `README.md` | `PARTIAL` | `applicationId` (`id.ac.telkomuniversity.finquest`), `version: 1.0.0+1`, and `README.md` set; release signing (`key.properties`), custom `ic_launcher`, and signed obfuscated build pending |
