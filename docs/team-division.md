# Team Division (5 Members) — FinQuest

This document defines a balanced 5-person task split for the **FinQuest** monorepo (`app/`, `docs/`, `server/`). Every team member owns **both technical/logic responsibilities and specific UI screens**, with strict file ownership to prevent Git merge conflicts.

---

## 1. Team Scope Summary

| Member | Main Scope |
| :--- | :--- |
| **Member 1** | `server/`, `LoginScreen`, `RegisterScreen`, wallet feature (`models/wallet.dart`, `screens/wallet/`, `ProfileWalletSummaryCard`)|
| **Member 2** | `providers/game_rules.dart`, `models/equipment_item.dart`, `api_endpoints.dart`, core models, `providers/game_store.dart`, `NewsService`, `QuestScreen`, unit/widget tests |
| **Member 3** | `main.dart`, `app_theme.dart`, formatters/validators, `MainNavigationScreen`, `ArenaScreen`, `HeroAvatar`, `HpBar`, `ResponsiveBody` |
| **Member 4** | `HistoryScreen`, `TransactionDetailScreen`, `TransactionEditScreen`, responsiveness & keyboard overflow testing |
| **Member 5** | `NotificationService` (20:00 WIB), `ProfileScreen`, `BudgetSettingsSheet`, `AvatarShopSheet` |

---

## 2. Detailed Responsibilities & File Ownership

### Member 1 — Backend (Express.js + MySQL), SQLite, Sync, Auth UI, Wallet (`FR16`) & Release
Owns the Express.js + MySQL server, local SQLite persistence, secure authentication, cloud backup/restore, the optional Auth UI screens, the multi-wallet (`FR16`) feature, and final release packaging.

* **Screens / UI Built:**
  * **`LoginScreen` (`app/lib/screens/auth/login_screen.dart`):** Standalone email & password page with inline validation, visibility toggle, loading spinner, and link to Register (`pushReplacement`).
  * **`RegisterScreen` (`app/lib/screens/auth/register_screen.dart`):** Standalone Hero Name, Email, Password, and Confirm Password page with link to Login (`pushReplacement`).
  * **`CloudSyncCard` (`app/lib/screens/profile/widgets/cloud_sync_card.dart`):** Embedded card in Profile/Settings showing guest *"Masuk"* and *"Daftar Akun"* CTAs or authenticated account info with **"Cadangkan ke Server"**, **"Pulihkan dari Server"** (with overwrite confirmation dialog), and **"Keluar"** buttons.
  * **`WalletListScreen` & Wallet Widgets (`app/lib/screens/wallet/`):** Manage up to 10 wallets/accounts (`WalletCard`, `WalletFormSheet`, `WalletStylePickers`, `WalletPickerSheet`) with name, initial balance, icon, preset color, and *"Sertakan di Saldo Utama"* toggle.
  * **`ProfileWalletSummaryCard` (`app/lib/screens/profile/widgets/profile_wallet_summary_card.dart`):** Summary card on `ProfileScreen` showing total *Saldo Utama* and wallet count with quick access to `WalletListScreen`.
* **Backend, Data & Release Scope:**
  * Build the **Express.js + MySQL** REST API (`server/`) per `docs/architecture/api-contracts.md` (`register`, `login`, `me`, `logout`, `sync/backup`, `sync/restore`) using `bcryptjs` and JWT Bearer tokens, including **`schema_version: 3`** wallet & `wallet_id` validation (backward compatible with v1/v2).
  * Write `server/database/schema.sql` (`users` and `user_backups` tables).
  * Build `DatabaseHelper` (`sqflite` v4) with `wallets` table, `transactions.wallet_id` FK & index, atomic `db.transaction(...)` writes, default seeding (including *"Dompet Utama"*, 3 starter items `armor_tunic`, `headgear_bandana`, `weapon_wooden_shield`, and monster descriptions), dynamic wallet balance calculation, and JSON export/import (`schema_version: 3` with v1/v2 backward-compatibility fallback).
  * Implement `TokenStorage`, `AuthApiService`, and `SyncApiService` (`app/lib/services/{token_storage,auth_api_service,sync_api_service}.dart`).
  * Integrate source wallet selection and display across Arena (`InlineTransactionForm`), `TabPageHeader`, and History (`HistoryScreen`, `TransactionDetailScreen`, `TransactionEditScreen`).
  * Configure Android release signing, `--obfuscate --split-debug-info` APK/AAB build, launcher icon, minimal manifest permissions, and root `README.md`.
* **File Ownership:**
  * `server/**`
  * `app/lib/models/wallet.dart`
  * `app/lib/services/{database_helper,token_storage,auth_api_service,sync_api_service}.dart`
  * `app/lib/screens/auth/**`
  * `app/lib/screens/wallet/**`
  * `app/lib/screens/profile/widgets/{cloud_sync_card,cloud_sync_guest_section,cloud_sync_connected_section,profile_wallet_summary_card}.dart`
  * `app/android/**` (signing, Gradle, manifest)
  * `README.md`
* **FR / NFR Coverage:** `FR12`, `FR13`, `FR14`, `FR16`, `NFR3`, `NFR9`, plus offline persistence for `FR1–FR9`, `FR15`.

---

### Member 2 — Game Mechanics, External API (NewsAPI) & Quest UI
Owns the RPG battle/budget math, centralized state management (`GameStore`), external NewsAPI integration, unit tests, and the entire **Quest** tab UI.

* **Screens / UI Built:**
  * **`QuestScreen` (`app/lib/screens/quest/quest_screen.dart`):** Daily Mission tab displaying daily quota header (`0/3 artikel`), active buff chip, `FutureBuilder` list (loading, empty, and offline/API error states with **"Coba Lagi"**).
  * **`NewsCard` (`app/lib/screens/quest/widgets/news_card.dart`):** Article card using `CachedNetworkImage` (`memCacheHeight: 180`), title, source, formatted date, and *"Sudah diklaim"* badge.
  * **`ArticleReaderSheet` (`app/lib/screens/quest/widgets/article_reader_sheet.dart`):** Modal bottom sheet showing article summary and a 10-second `Timer.periodic` countdown before enabling **"Klaim Buff"**.
* **Logic & API Scope:**
  * Implement all pure RPG and Budget Survival formulas in `game_rules.dart` (saving damage + `equipmentBonusAtk`, `newOverage`, `shieldPercent` mitigation, monster heal, level-down at 0 HP, +25 HP daily regen, victory bonus) and static equipment catalog in `equipment_item.dart` (`EquipmentCatalog`).
  * Create core Dart models (`equipment_item`, `monster`, `game_state`, `transaction_item`, `claimed_article`, `news_article`, `budget`, `game_results`).
  * Implement **`GameStore extends ChangeNotifier`** (`app/lib/providers/game_store.dart`) with `context.select`-friendly copy-on-change publishing, `checkDailyRollover()`, `switchMonster()`, `updateHeroName()`, `purchaseEquipment()`, and `equipItem()`.
  * Implement `news_service.dart` (NewsAPI HTTP GET + Indonesian fallback articles).
  * Write automated unit tests (`game_rules_test.dart`, `widget_test.dart`).
* **File Ownership:**
  * `app/lib/models/{equipment_item,monster,game_state,transaction_item,claimed_article,news_article,budget,game_results}.dart`
  * `app/lib/services/news_service.dart`
  * `app/lib/providers/{game_rules,game_store}.dart`
  * `app/lib/screens/quest/**`
  * `app/test/{game_rules_test,widget_test}.dart`
* **FR / NFR Coverage:** Core logic for `FR1–FR4`, `FR15`, full `FR10–FR11`, `NFR7`.

---

### Member 3 — Design System, Navigation Shell & Arena UI
Owns visual consistency (`docs/DESIGN.md`), shared UI components, app entry/navigation, and the entire **Arena** tab UI.

* **Screens / UI Built:**
  * **`MainNavigationScreen` (`app/lib/screens/main_navigation_screen.dart`):** Material 3 **3-tab** `NavigationBar` (`Arena`, `Quest & Berita`, `Toko & Profil`) with `IndexedStack` and `WidgetsBindingObserver` triggering daily rollover on app resume.
  * **`ArenaScreen` (`app/lib/screens/arena/arena_screen.dart`):** Main battle screen combining hero stats, monster display (with monster switcher), end-of-adventure restart card, and inline transaction form, plus Victory and Level-Down dialogs.
  * **`MonsterBattleCard`, `InlineTransactionForm` (`app/lib/screens/arena/widgets/*`):** Battle card with `HeroBattleHud` (Lv, HP, EXP, ATK/Tameng/Buff chips), "VS" divider, `MonsterJourneyStrip`, `MonsterStageVisual` + `BattleFeedbackPill`, and `MonsterHpSection` (red HP bar + "Kalahkan dengan tabungan Rp X"). Inline transaction form with `TransactionModeToggle`, `NominalInputBox` (quick-add in both modes), `ExpenseDetailsSection` (`ExpenseCategoryChips` + `DailyBudgetMeter`), `WalletSelectorRow`, `TransactionNoteField`, `TransactionPreviewSection`/`TransactionPreviewBanner`, and `TransactionSubmitButton` (`transaction_form_parts.dart` is a barrel re-exporting shared parts). `arena_dialogs.dart` holds Victory and Level-Down dialogs, `monster_picker_sheet.dart` the monster switcher, and `arena_messages.dart` the SnackBar copy.
  * **Shared Widgets (`HeroAvatar`, `HpBar`, `SoftCard`, `StatPillBadge`, `ResponsiveBody`, `StateView`):** Circular layered `Stack` (`body_default` → `armor` → `headgear` → `weapon`), pill HP bar, soft-elevated cards (`18px` radius), and 600 dp max-width centered responsive wrapper.
* **Theme & Utilities Scope:**
  * Implement `app_theme.dart` (`AppColors`, `AppTheme.light`, `AppTheme.dark`, and `GameColors` `ThemeExtension`) strictly following Clean Material 3 tokens in `docs/DESIGN.md`.
  * Build `formatters.dart` (`formatRupiah`, `formatDate`, `dateKey`, `todayKey`, `tabularStyle`) and `validators.dart`.
  * Wire `main.dart` and commit monster + identical-canvas avatar sprite assets (`app/assets/images/monster/` & `app/assets/images/avatar/`) plus bundled offline `Plus Jakarta Sans` fonts (`app/assets/google_fonts/`, runtime fetching disabled).
  * Maintain `app/test/design_system_test.dart` (WCAG contrast of every `GameColors` text pair, formatters/validators, `HpBar`, `ResponsiveBody`, and Arena widgets at `360x640`).
* **File Ownership:**
  * `app/lib/main.dart`
  * `app/lib/core/theme/app_theme.dart`
  * `app/lib/utils/{formatters,rupiah_input_formatter,validators}.dart`
  * `app/lib/widgets/{hero_avatar,hp_bar,soft_card,responsive_body,state_view}.dart`
  * `app/lib/widgets/skeleton_box.dart`
  * `app/lib/screens/main_navigation_screen.dart`
  * `app/lib/screens/widgets/{finquest_bottom_nav_bar,nav_tab_item}.dart`
  * `app/lib/screens/arena/**`
  * `app/assets/images/**`, `app/assets/google_fonts/**`
  * `app/test/{design_system_test,arena_ui_test}.dart`
* **FR / NFR Coverage:** UI for `FR1–FR4`, `FR15` (HeroAvatar), `NFR2` (offline fonts), `NFR4`, `NFR5` (Arena file sizes), `NFR8`.

---

### Member 4 — History & Full Transaction CRUD UI
Owns the complete transaction history browsing, detail inspection, editing, and deletion-with-undo user experience.

* **Screens / UI Built:**
  * **`HistoryScreen` (`app/lib/screens/history/history_screen.dart`):** Latest 100 transactions rendered via `ListView.builder` (newest first), loading & empty states (*"Belum ada transaksi. Mulai catat di Arena!"*), and **"Urungkan"** (Undo) SnackBar after deletion.
  * **`TransactionDetailScreen` (`app/lib/screens/history/transaction_detail_screen.dart`):** Displays full transaction details, **"Ubah"** button, and **"Hapus"** button with confirmation dialog (safe fallback while popping after deletion).
  * **`TransactionEditScreen` (`app/lib/screens/history/transaction_edit_screen.dart`):** Scrollable edit form for amount, description, and category (expenses only), with read-only type/date and notice that battle effects are not recalculated.
* **Quality Scope:**
  * Verify real-time UI reactivity across History and Profile totals via `context.select` after edit/delete/undo.
  * Perform keyboard-open overflow testing on small phones (360×640) and landscape mode across CRUD forms.
* **File Ownership:**
  * `app/lib/screens/history/**`
* **FR / NFR Coverage:** `FR7`, `FR8`, `FR9`, `NFR1`.

---

### Member 5 — Profile, Daily Budget UI & Local Notifications
Owns the **Profile** tab, daily budget configuration UI, 20:00 WIB local reminder notifications (including Android 13+ permission flow), and cross-device QA.

* **Screens / UI Built:**
  * **`ProfileScreen` (`app/lib/screens/profile/profile_screen.dart`):** Hero `64px` `HeroAvatar` preview, editable hero name, 3 stat columns (`Koin Emas`, `Bonus ATK`, `Proteksi Tameng`), inline `EquipmentShopSection`, per-category Daily Budget progress bars, Financial Health ratio, Daily Reminder `SwitchListTile`, and `CloudSyncCard`.
  * **`EquipmentShopSection` (`app/lib/screens/profile/widgets/equipment_shop_section.dart`):** Inline equipment shop with `ChoiceChip` slot filters (`Armor`, `Helm & Topi`, `Senjata`) and dynamic pill buttons (`Dipakai`, `Pasang`, `Beli`, `Kurang`).
  * **`BudgetSettingsSheet` (`app/lib/screens/profile/widgets/budget_settings_sheet.dart`):** Scrollable modal bottom sheet (`isScrollControlled: true` + `viewInsets.bottom`) to edit daily limits for all 5 categories with `>= Rp 1.000` validation.
* **Notification & QA Scope:**
  * Implement `NotificationService` (`flutter_local_notifications` + `timezone` `Asia/Jakarta` at 20:00 WIB, `AndroidScheduleMode.inexactAllowWhileIdle`, Android 13+ `POST_NOTIFICATIONS` runtime permission flow).
  * Coordinate notification manifest receivers & core library desugaring with Member 1.
  * Lead Light/Dark mode, airplane-mode offline reliability, and `flutter run --profile` jank verification across phone and tablet emulators.
* **File Ownership:**
  * `app/lib/services/notification_service.dart`
  * `app/lib/screens/profile/profile_screen.dart`
  * `app/lib/screens/profile/widgets/{equipment_shop_section,budget_settings_sheet,avatar_shop_sheet}.dart`
* **FR / NFR Coverage:** `FR5`, `FR6`, `FR15` (Shop UI), `NFR2`, `NFR6`.

---

## 3. Integration Order & Git Workflow

1. **Phase 1 — Foundation & P13 Deliverable (Week 1):**
   * **Member 2** & **Member 3** merge core models, `game_rules.dart`, `app_theme.dart`, and `ResponsiveBody` to `main` first.
   * All 5 members build their assigned screens with sample/placeholder state so every tab and route is navigable for the P13 review.
2. **Phase 2 — Core Features & P14 Deliverable (Weeks 2–4):**
   * **Member 1** finishes `server/` (Express + MySQL), `database_helper.dart`, Auth/Sync services, and Auth UI.
   * **Member 2** wires `GameStore` to `DatabaseHelper` and `NewsService`, and completes the Quest tab.
   * **Members 3, 4, 5** wire Arena, History CRUD, Profile/Budgets, and Local Notifications to `GameStore`.
3. **Phase 3 — QA, Release & P15 Deliverable (Weeks 5–6):**
   * Full end-to-end integration test (offline battle/CRUD + online Quest + optional Login → Backup → Reinstall/Clear → Restore).
   * **Member 5** runs QA & profile-mode checks; **Member 1** produces the signed obfuscated release APK/AAB and finalizes `README.md`.

### Daily Git Rules
* Work on your assigned feature branch and open a Pull Request to `main` only after `flutter analyze` reports **0 errors and 0 warnings**.
* Use scoped commit messages: `feat(app): ...`, `feat(server): ...`, `fix(app): ...`, or `docs: ...`.
* Do not edit files outside your ownership list without coordinating with the owner first (especially `game_store.dart` and `pubspec.yaml`).