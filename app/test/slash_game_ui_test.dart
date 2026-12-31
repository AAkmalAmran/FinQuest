import 'dart:math';

import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/game_results.dart';
import 'package:finquest/models/slash_card.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/quest/game/slash_card_face.dart';
import 'package:finquest/screens/quest/game/slash_card_stage.dart';
import 'package:finquest/screens/quest/game/slash_game_screen.dart';
import 'package:finquest/screens/quest/game/slash_monster_stage.dart';
import 'package:finquest/screens/quest/widgets/quest_game_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

Future<GameStore> _pumpGame(WidgetTester tester, {ThemeData? theme}) async {
  final store = GameStore(
    databaseHelper: FakeDatabaseHelper(),
    notificationService: FakeNotificationService(),
    tokenStorage: FakeTokenStorage(),
    authApiService: FakeAuthApiService(),
    syncApiService: FakeSyncApiService(),
  );
  await store.init();
  await tester.pumpWidget(
    ChangeNotifierProvider<GameStore>.value(
      value: store,
      child: MaterialApp(
        theme: theme ?? AppTheme.light,
        home: SlashGameScreen(random: Random(7)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _tap(tester, 'Mulai');
  return store;
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pump();
}

SlashCard _activeCard(WidgetTester tester) =>
    tester.widget<SlashCardStage>(find.byType(SlashCardStage)).card;

void _usePhone(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _playPerfectly(WidgetTester tester) async {
  while (find.byType(SlashCardStage).evaluate().isNotEmpty) {
    await _tap(tester, _activeCard(tester).isNeed ? 'Bayar' : 'Tebas');
    await tester.pump(const Duration(milliseconds: 400));
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('winning grants one quest step, and a replay grants nothing', (
    tester,
  ) async {
    _usePhone(tester, const Size(412, 915));
    final store = await _pumpGame(tester);
    await _playPerfectly(tester);

    expect(find.text('Misi Selesai!'), findsOneWidget);
    expect(find.text('+30 Gold'), findsOneWidget);
    expect(store.claimsTodayCount, 1);
    expect(store.gameState.gold, 30);
    expect(store.gameState.attackBuff, 50);
    expect(store.isSlashGameClaimedToday, true);

    await tester.tap(find.text('Mantap!'));
    await tester.pumpAndSettle();
    expect(find.text('Monster kalah!'), findsOneWidget);
    expect(find.text('0 / 240 HP (0%)'), findsOneWidget);
    expect(find.text('Monster tumbang!'), findsOneWidget);
    expect(find.text('Tanpa Jebakan!'), findsOneWidget);

    await _tap(tester, 'Main Lagi');
    await _playPerfectly(tester);
    expect(find.text('Misi Selesai!'), findsNothing);
    expect(store.gameState.gold, 30);
    expect(store.claimsTodayCount, 1);
  });

  testWidgets('swiping left slashes, swiping right pays, small drags cancel', (
    tester,
  ) async {
    _usePhone(tester, const Size(412, 915));
    await _pumpGame(tester);

    final first = _activeCard(tester);
    await tester.drag(find.byType(SlashCardFace).first, const Offset(-40, 0));
    await tester.pump(const Duration(milliseconds: 400));
    expect(_activeCard(tester), first);

    await tester.drag(
      find.byType(SlashCardFace).first,
      Offset(first.isNeed ? 200 : -200, 0),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(_activeCard(tester), isNot(first));
    expect(find.text('Combo 1'), findsOneWidget);
  });

  testWidgets('idling ends without a reward', (tester) async {
    _usePhone(tester, const Size(412, 915));
    final store = await _pumpGame(tester);
    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();
    expect(find.textContaining('Minimal 5 jawaban benar'), findsOneWidget);
    expect(find.byType(SlashMonsterStage), findsOneWidget);
    expect(find.text('240 / 240 HP (100%)'), findsOneWidget);
    expect(store.claimsTodayCount, 0);
    expect(store.gameState.gold, 0);
  });

  testWidgets('Back pauses the clock and asks before leaving', (tester) async {
    _usePhone(tester, const Size(412, 915));
    await _pumpGame(tester);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Permainan Dijeda'), findsOneWidget);
    await tester.pump(const Duration(seconds: 90));
    await _tap(tester, 'Lanjut Main');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SlashCardStage), findsOneWidget);
    expect(find.text('60 dtk'), findsOneWidget);
  });

  testWidgets('intro explains the reward, then that it is used up', (
    tester,
  ) async {
    _usePhone(tester, const Size(412, 915));
    final store = await _pumpGame(tester);
    Future<void> reopen() async {
      await tester.pumpWidget(
        ChangeNotifierProvider<GameStore>.value(
          value: store,
          child: MaterialApp(
            key: UniqueKey(),
            theme: AppTheme.light,
            home: const SlashGameScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await reopen();
    expect(find.text('Hadiah hari ini'), findsOneWidget);
    expect(find.text('10-30 Gold'), findsOneWidget);
    expect(find.text('+50 ATK'), findsOneWidget);

    await store.claimSlashGame(SlashRank.b);
    await reopen();
    expect(find.text('Hadiah hari ini sudah selesai'), findsOneWidget);
    expect(find.text('10-30 Gold'), findsNothing);
  });

  testWidgets('QuestGameCard opens the game', (tester) async {
    final store = await _pumpGame(tester);
    await tester.pumpWidget(
      ChangeNotifierProvider<GameStore>.value(
        value: store,
        child: MaterialApp(
          key: UniqueKey(),
          theme: AppTheme.light,
          home: const Scaffold(body: QuestGameCard()),
        ),
      ),
    );
    await tester.tap(find.text('Main Sekarang'));
    await tester.pumpAndSettle();
    expect(find.byType(SlashGameScreen), findsOneWidget);
  });

  for (final isDark in [false, true]) {
    testWidgets('game fits 360x640 with large text (dark: $isDark)', (
      tester,
    ) async {
      _usePhone(tester, const Size(360, 640));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpGame(tester, theme: isDark ? AppTheme.dark : AppTheme.light);
      while (find.byType(SlashCardStage).evaluate().isNotEmpty) {
        await _tap(tester, 'Tebas');
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
