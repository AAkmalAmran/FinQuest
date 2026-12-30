import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/budget.dart';
import 'package:finquest/models/game_state.dart';
import 'package:finquest/models/transaction_item.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/profile/profile_screen.dart';
import 'package:finquest/screens/profile/widgets/budget_settings_sheet.dart';
import 'package:finquest/screens/profile/widgets/equipment_shop_section.dart';
import 'package:finquest/services/notification_service.dart';
import 'package:finquest/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'helpers/fakes.dart';

Future<({GameStore store, FakeNotificationService notif})> _createStore({
  GameState? state,
  List<TransactionItem>? transactions,
}) async {
  final notif = FakeNotificationService();
  final store = GameStore(
    databaseHelper: FakeDatabaseHelper(
      initialGameState: state,
      initialTransactions: transactions,
    ),
    notificationService: notif,
    tokenStorage: FakeTokenStorage(),
    authApiService: FakeAuthApiService(),
    syncApiService: FakeSyncApiService(),
  );
  await store.init();
  return (store: store, notif: notif);
}

Widget _app(
  Widget child, {
  required GameStore store,
  ThemeData? theme,
}) {
  return ChangeNotifierProvider<GameStore>.value(
    value: store,
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: child,
    ),
  );
}

void _setScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID', null);
    tz.initializeTimeZones();
  });

  group('NotificationService 20:00 WIB scheduling', () {
    test('schedules same day before 20:00 WIB', () {
      final wib = tz.getLocation(NotificationService.timezoneName);
      final now = tz.TZDateTime(wib, 2026, 12, 29, 19, 59);
      final next = NotificationService.nextEightPmWib(now: now);
      expect(next.year, 2026);
      expect(next.month, 12);
      expect(next.day, 29);
      expect(next.hour, 20);
      expect(next.minute, 0);
      expect(next.location.name, 'Asia/Jakarta');
    });

    test('schedules next day at or after 20:00 WIB', () {
      final wib = tz.getLocation(NotificationService.timezoneName);
      final atEight = tz.TZDateTime(wib, 2026, 12, 29, 20, 0);
      final nextAt = NotificationService.nextEightPmWib(now: atEight);
      expect(nextAt.day, 30);
      expect(nextAt.hour, 20);

      // 13:30 UTC == 20:30 WIB
      final utcAfterEight = tz.TZDateTime.utc(2026, 12, 29, 13, 30);
      final nextUtc = NotificationService.nextEightPmWib(now: utcAfterEight);
      expect(nextUtc.day, 30);
      expect(nextUtc.hour, 20);
      expect(nextUtc.location.name, 'Asia/Jakarta');
    });
  });

  group('EquipmentShopSection', () {
    testWidgets('shows Gold without dollar sign, filters slots, and buys/equips', (
      tester,
    ) async {
      _setScreen(tester, const Size(412, 915));
      final ctx = await _createStore(
        state: GameState.initial(todayKey()).copyWith(gold: 200),
      );
      await tester.pumpWidget(
        _app(
          const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: EquipmentShopSection(),
            ),
          ),
          store: ctx.store,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('200 Gold'), findsOneWidget);
      expect(find.textContaining(r'$ 200'), findsNothing);
      expect(find.text('Zirah Ksatria Emas'), findsOneWidget);
      expect(find.text('Kurang 500 Gold lagi'), findsOneWidget);

      // Switch to weapon slot and buy Pedang Koin Perunggu (200 Gold).
      await tester.tap(find.text('Senjata'));
      await tester.pumpAndSettle();
      expect(find.text('Pedang Koin Perunggu'), findsOneWidget);

      await tester.tap(find.widgetWithText(OutlinedButton, 'Beli').first);
      await tester.pumpAndSettle();
      expect(find.text('Beli Equipment?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Beli'));
      await tester.pumpAndSettle();

      expect(ctx.store.gameState.gold, 0);
      expect(ctx.store.gameState.equippedWeapon, 'weapon_coin_sword');
      expect(find.text('0 Gold'), findsOneWidget);
      expect(
        find.text('Pedang Koin Perunggu berhasil dibeli dan dipasang!'),
        findsOneWidget,
      );

      // Unequip the newly bought weapon.
      await tester.tap(find.widgetWithText(FilledButton, 'Dipakai'));
      await tester.pumpAndSettle();
      expect(ctx.store.gameState.equippedWeapon, isNull);
      expect(find.text('Pedang Koin Perunggu dilepas.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('BudgetSettingsSheet', () {
    testWidgets('validates min Rp 1.000, updates budgets, and fits with keyboard', (
      tester,
    ) async {
      _setScreen(tester, const Size(360, 640));
      final ctx = await _createStore();
      bool? sheetResult;

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    sheetResult = await showModalBottomSheet<bool>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) =>
                          BudgetSettingsSheet(budgets: ctx.store.budgets),
                    );
                  },
                  child: const Text('Buka'),
                ),
              ),
            ),
          ),
          store: ctx.store,
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      // Simulate soft keyboard open.
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();

      final foodField = find.byType(TextFormField).first;
      // Live Rupiah preview updates as the user types.
      await tester.enterText(foodField, '75000');
      await tester.pump();
      expect(find.text('Batas harian: Rp 75.000'), findsOneWidget);

      // Invalid amount (< 1000) shows clear validation message.
      await tester.enterText(foodField, '500');
      await tester.pumpAndSettle();

      final sheetScrollable = find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.pumpAndSettle();
      final scrollableState = tester.state<ScrollableState>(sheetScrollable);
      scrollableState.position.jumpTo(
        scrollableState.position.maxScrollExtent,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan Batas Harian'));
      await tester.pumpAndSettle();
      expect(find.text('Minimal batas anggaran Rp 1.000.'), findsOneWidget);

      // Fix amount and save successfully.
      scrollableState.position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.enterText(foodField, '75000');
      await tester.pumpAndSettle();

      scrollableState.position.jumpTo(
        scrollableState.position.maxScrollExtent,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan Batas Harian'));
      await tester.pumpAndSettle();

      expect(sheetResult, isTrue);
      expect(ctx.store.budgetLimitFor(ExpenseCategory.food), 75000);
      expect(tester.takeException(), isNull);
    });
  });

  group('ProfileScreen responsive, theme, edit name & reminder', () {
    for (final entry in {
      'small-light': (size: const Size(360, 640), theme: AppTheme.light),
      'small-dark': (size: const Size(360, 640), theme: AppTheme.dark),
      'medium-light': (size: const Size(412, 915), theme: AppTheme.light),
      'tablet-dark': (size: const Size(1024, 768), theme: AppTheme.dark),
    }.entries) {
      testWidgets('renders cleanly at ${entry.key}', (tester) async {
        _setScreen(tester, entry.value.size);
        final ctx = await _createStore(
          state: GameState.initial(todayKey()).copyWith(
            level: 2,
            exp: 145,
            hp: 20,
            gold: 180,
          ),
          transactions: [
            TransactionItem(
              id: 'tx-1',
              description: 'Gaji Sampingan',
              amount: 100000,
              type: TransactionType.saving,
              category: null,
              date: DateTime(2026, 12, 29, 10, 0),
              dateKey: todayKey(),
            ),
            TransactionItem(
              id: 'tx-2',
              description: 'Kopi Susu',
              amount: 60000,
              type: TransactionType.expense,
              category: ExpenseCategory.food,
              date: DateTime(2026, 12, 29, 12, 0),
              dateKey: todayKey(),
            ),
          ],
        );

        await tester.pumpWidget(
          _app(const ProfileScreen(), store: ctx.store, theme: entry.value.theme),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppBar), findsNothing);
        expect(find.text('Toko & Profil'), findsOneWidget);
        expect(find.byTooltip('Pengaturan'), findsOneWidget);
        expect(find.text('Pahlawan Hemat'), findsOneWidget);
        expect(find.text('EXP menuju Level 3'), findsOneWidget);
        expect(find.text('Total EXP: 145 XP'), findsOneWidget);
        expect(find.text('Kritis'), findsOneWidget);
        expect(find.text('Toko & Ganti Equipment'), findsOneWidget);
        expect(find.text('Anggaran Harian'), findsOneWidget);
        expect(find.text('Pengingat Harian (20:00 WIB)'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('edits hero name and handles reminder grant/denial', (
      tester,
    ) async {
      _setScreen(tester, const Size(412, 915));
      final ctx = await _createStore();
      await tester.pumpWidget(_app(const ProfileScreen(), store: ctx.store));
      await tester.pumpAndSettle();

      // Edit hero name.
      await tester.tap(find.byTooltip('Ubah Nama'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Pahlawan Hemat'),
        'Rina Hemat',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pumpAndSettle();
      expect(ctx.store.gameState.heroName, 'Rina Hemat');
      expect(find.text('Rina Hemat'), findsOneWidget);

      // Open SettingsScreen from unified header icon button for reminder tests.
      await tester.tap(find.byTooltip('Pengaturan'));
      await tester.pumpAndSettle();

      // Reminder denied.
      ctx.notif.enableResult = false;
      final toggleFinder = find.byType(SwitchListTile);
      await tester.ensureVisible(toggleFinder);
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Izinkan'));
      await tester.pumpAndSettle();
      expect(ctx.store.gameState.reminderEnabled, isFalse);
      expect(
        find.text(
          'Izin notifikasi ditolak. Pengingat dimatikan; fitur lain tetap normal.',
        ),
        findsOneWidget,
      );

      // Reminder granted.
      ctx.notif.enableResult = true;
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Izinkan'));
      await tester.pumpAndSettle();
      expect(ctx.store.gameState.reminderEnabled, isTrue);

      // Reminder disabled.
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();
      expect(ctx.store.gameState.reminderEnabled, isFalse);
      expect(ctx.notif.cancelCalls, 1);
      expect(tester.takeException(), isNull);
    });
  });
}
