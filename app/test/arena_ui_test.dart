import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/game_state.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/arena/arena_screen.dart';
import 'package:finquest/screens/arena/widgets/hero_status_card.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID', null);
  });

  void phoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets(
    'HeroStatusCard shows level badge, EXP progress and critical HP',
    (tester) async {
      phoneSize(tester);
      final state = GameState.initial('2026-12-23')
          .copyWith(level: 3, exp: 245, hp: 20, gold: 120, attackBuff: 50);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: SingleChildScrollView(child: HeroStatusCard(state: state)),
          ),
        ),
      );

      expect(find.text('Lv 3'), findsOneWidget);
      expect(find.text('120 Gold'), findsOneWidget);
      expect(find.text('EXP menuju Level 4'), findsOneWidget);
      expect(find.text('45 / 100 XP (45%)'), findsOneWidget);
      expect(find.text('Kritis'), findsOneWidget);
      expect(find.text('+50 Buff Quest'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final mode in {
    'terang': AppTheme.light,
    'gelap': AppTheme.dark,
  }.entries) {
    testWidgets('ArenaScreen renders journey, chips and form (${mode.key})', (
      tester,
    ) async {
      phoneSize(tester);
      final store = await _store();
      await tester.pumpWidget(
        _app(const ArenaScreen(), store: store, theme: mode.value),
      );
      await tester.pumpAndSettle();

      expect(find.text('Monster 1 dari 3'), findsOneWidget);
      expect(find.text('Pencatatan Keuangan'), findsOneWidget);
      expect(find.text('Rp 10.000'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('quick amount chip fills the field and saving attacks monster', (
    tester,
  ) async {
    phoneSize(tester);
    final store = await _store();
    final hpBefore = store.activeMonster.currentHp;
    await tester.pumpWidget(_app(const ArenaScreen(), store: store));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Rp 25.000'));
    await tester.tap(find.text('Rp 25.000'));
    await tester.pump();
    expect(find.widgetWithText(TextFormField, '25000'), findsOneWidget);

    await tester.ensureVisible(find.text('Catat Tabungan'));
    await tester.tap(find.text('Catat Tabungan'));
    await tester.pumpAndSettle();

    expect(store.activeMonster.currentHp, lessThan(hpBefore));
    expect(find.textContaining('Tabungan dicatat!'), findsOneWidget);
  });
}
