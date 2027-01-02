import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/budget.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/arena/arena_screen.dart';
import 'package:finquest/screens/arena/widgets/daily_budget_meter.dart';
import 'package:finquest/screens/arena/widgets/monster_hp_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

Future<GameStore> _store() async {
  final store = GameStore(
    databaseHelper: FakeDatabaseHelper(),
    notificationService: FakeNotificationService(),
    tokenStorage: FakeTokenStorage(),
    authApiService: FakeAuthApiService(),
    syncApiService: FakeSyncApiService(),
  );
  await store.init();
  return store;
}

Widget _app(Widget child, {GameStore? store, ThemeData? theme}) {
  final app = MaterialApp(theme: theme ?? AppTheme.light, home: child);
  if (store == null) return app;
  return ChangeNotifierProvider<GameStore>.value(value: store, child: app);
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID', null);
  });

  test('savingNeeded accounts for buff and equipment ATK', () {
    expect(
      MonsterHpSection.savingNeeded(monsterHp: 300, attackBuff: 0, equipmentBonusAtk: 0),
      300000,
    );
    expect(
      MonsterHpSection.savingNeeded(monsterHp: 300, attackBuff: 50, equipmentBonusAtk: 5),
      245000,
    );
    expect(
      MonsterHpSection.savingNeeded(monsterHp: 20, attackBuff: 150, equipmentBonusAtk: 5),
      1000,
    );
    expect(
      MonsterHpSection.savingNeeded(monsterHp: 0, attackBuff: 0, equipmentBonusAtk: 0),
      0,
    );
  });

  for (final mode in {'terang': AppTheme.light, 'gelap': AppTheme.dark}.entries) {
    testWidgets('Arena renders hero HUD, journey and monster (${mode.key})', (tester) async {
      _phone(tester);
      final store = await _store();
      await tester.pumpWidget(_app(const ArenaScreen(), store: store, theme: mode.value));
      await tester.pumpAndSettle();

      expect(find.text('HP Pahlawan'), findsOneWidget);
      expect(find.text('VS'), findsOneWidget);
      expect(find.text('Monster 1 dari 3'), findsOneWidget);
      expect(find.text('HP Monster'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('expense mode shows daily budget meter', (tester) async {
    _phone(tester);
    final store = await _store();
    await tester.pumpWidget(_app(const ArenaScreen(), store: store));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Pengeluaran'));
    await tester.tap(find.text('Pengeluaran'));
    await tester.pumpAndSettle();

    expect(find.byType(DailyBudgetMeter), findsOneWidget);
    expect(find.text('Aman'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('category chips are one tap and update the meter', (tester) async {
    _phone(tester);
    final store = await _store();
    await tester.pumpWidget(_app(const ArenaScreen(), store: store));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Pengeluaran'));
    await tester.tap(find.text('Pengeluaran'));
    await tester.pumpAndSettle();
    expect(find.text('Untuk apa?'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(ExpenseCategory.values.length));

    final transport = find.widgetWithText(ChoiceChip, ExpenseCategory.transport.label);
    await tester.ensureVisible(transport);
    await tester.tap(transport);
    await tester.pumpAndSettle();

    final meter = tester.widget<DailyBudgetMeter>(find.byType(DailyBudgetMeter));
    expect(meter.category, ExpenseCategory.transport);
    expect(meter.limit, ExpenseCategory.transport.defaultLimit);
  });

  for (final scale in [1.5, 2.0]) {
    testWidgets('Arena has no overflow at ${scale}x text (360x640)', (tester) async {
      _phone(tester);
      final store = await _store();
      await tester.pumpWidget(
        ChangeNotifierProvider<GameStore>.value(
          value: store,
          child: MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(scale),
              ),
              child: child!,
            ),
            home: const ArenaScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Pengeluaran'));
      await tester.tap(find.text('Pengeluaran'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '60000');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('DailyBudgetMeter flags overspend with icon + text', (tester) async {
    await tester.pumpWidget(
      _app(
        const Scaffold(
          body: DailyBudgetMeter(
            category: ExpenseCategory.food,
            spentToday: 45000,
            limit: 50000,
            pendingAmount: 10000,
          ),
        ),
      ),
    );
    expect(find.text('Lewat Batas'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(find.text('Rp 45.000 + Rp 10.000 dari Rp 50.000'), findsOneWidget);
  });

  testWidgets('quick-add then saving attacks the monster', (tester) async {
    _phone(tester);
    final store = await _store();
    final hpBefore = store.activeMonster.currentHp;
    await tester.pumpWidget(_app(const ArenaScreen(), store: store));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('+25rb'));
    await tester.tap(find.text('+25rb'));
    await tester.pump();

    final submit = find.text('Serang Monster (Catat Tabungan)');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(store.activeMonster.currentHp, lessThan(hpBefore));
    expect(find.textContaining('Tabungan dicatat!'), findsOneWidget);
  });
}
