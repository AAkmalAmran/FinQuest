import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/arena/arena_screen.dart';
import 'package:finquest/screens/widgets/finquest_bottom_nav_bar.dart';
import 'package:finquest/utils/rupiah_input_formatter.dart';
import 'package:finquest/widgets/hero_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

Future<GameStore> _createStore() async {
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

class _TestNavHost extends StatefulWidget {
  const _TestNavHost({required this.store, required this.theme, super.key});

  final GameStore store;
  final ThemeData theme;

  @override
  State<_TestNavHost> createState() => _TestNavHostState();
}

class _TestNavHostState extends State<_TestNavHost> {
  int _index = 0;
  int _focusTick = 0;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GameStore>.value(
      value: widget.store,
      child: MaterialApp(
        theme: widget.theme,
        home: Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              ArenaScreen(focusRequestTick: _focusTick),
              const Center(child: Text('Tab Riwayat')),
              const Center(child: Text('Tab Quest')),
              const Center(child: Text('Tab Profil')),
            ],
          ),
          bottomNavigationBar: FinQuestBottomNavBar(
            selectedIndex: _index,
            hasPendingQuest: true,
            onSelectTab: (i) => setState(() => _index = i),
            onQuickAdd: () => setState(() {
              _index = 0;
              _focusTick++;
            }),
          ),
        ),
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('RupiahInputFormatter formats integer digits and parses back cleanly', () {
    const formatter = RupiahInputFormatter();
    final updated = formatter.formatEditUpdate(
      const TextEditingValue(),
      const TextEditingValue(text: '25000'),
    );
    expect(updated.text, '25.000');
    expect(parseRupiahDigits(updated.text), 25000);
    expect(stripRupiahDigits('Rp 1.250.000'), '1250000');
  });

  testWidgets(
    '4-tab FinQuestBottomNavBar switches tabs and center + focuses Arena nominal input',
    (tester) async {
      final store = await _createStore();
      await tester.pumpWidget(_TestNavHost(store: store, theme: AppTheme.light));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('Tab Riwayat'), findsOneWidget);

      await tester.tap(find.text('Quest'));
      await tester.pumpAndSettle();
      expect(find.text('Tab Quest'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Tab Profil'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('Arena Pertarungan'), findsOneWidget);
      final nominalField = tester.widget<EditableText>(find.byType(EditableText).first);
      expect(nominalField.focusNode.hasFocus, isTrue);
    },
  );

  testWidgets(
    'Redesigned ArenaScreen renders cleanly on 360x640 Light & Dark and handles saving/expense flows',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final theme in [AppTheme.light, AppTheme.dark]) {
        final store = await _createStore();
        await tester.pumpWidget(
          _TestNavHost(
            key: ValueKey<Brightness>(theme.brightness),
            store: store,
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Halo, Pahlawan Hemat'), findsOneWidget);
        expect(find.text('Arena Pertarungan'), findsOneWidget);
        expect(find.byType(HeroAvatar), findsOneWidget);

        // Saving mode: enter 25000 -> formatted 25.000 + DMG preview -> attack monster.
        final initialMonsterHp = store.activeMonster.currentHp;
        await tester.enterText(find.byType(TextFormField).first, '25000');
        await tester.pumpAndSettle();
        expect(find.text('25.000'), findsOneWidget);
        expect(find.textContaining('DMG!'), findsOneWidget);

        await tester.ensureVisible(find.text('Serang Monster (Catat Tabungan)'));
        await tester.tap(find.text('Serang Monster (Catat Tabungan)'));
        await tester.pumpAndSettle();
        expect(store.activeMonster.currentHp, lessThan(initialMonsterHp));

        // Dismiss SnackBar before interacting with lower form button on compact 360x640 screen.
        ScaffoldMessenger.of(tester.element(find.byType(ArenaScreen))).hideCurrentSnackBar();
        await tester.pumpAndSettle();

        // Expense mode: switch segmented tab, enter over-limit 60000 -> penalty preview -> submit.
        final initialHeroHp = store.gameState.hp;
        await tester.ensureVisible(find.text('Pengeluaran'));
        await tester.tap(find.text('Pengeluaran'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField).first, '60000');
        await tester.pumpAndSettle();
        expect(find.textContaining('Prediksi penalti'), findsOneWidget);

        await tester.ensureVisible(find.text('Catat Pengeluaran'));
        await tester.tap(find.text('Catat Pengeluaran'));
        await tester.pumpAndSettle();
        expect(store.gameState.hp, lessThan(initialHeroHp));
        expect(tester.takeException(), isNull);
      }
    },
  );
}
