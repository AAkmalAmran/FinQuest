import 'dart:async';

import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/game_state.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

class _DelayedDatabaseHelper extends FakeDatabaseHelper {
  final Completer<void> loadCompleter = Completer<void>();

  @override
  Future<GameState> loadGameState() async {
    await loadCompleter.future;
    return super.loadGameState();
  }
}

void main() {
  testWidgets(
    'SplashScreen renders logo cleanly on 360x640 Light and Dark themes and navigates after duration',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey<Brightness>(theme.brightness),
            theme: theme,
            home: const SplashScreen(
              duration: Duration(milliseconds: 900),
              nextScreen: Scaffold(body: Text('Halaman Utama')),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        expect(find.byType(Image), findsOneWidget);
        expect(find.text('FinQuest'), findsOneWidget);
        expect(find.text('Pahlawan Finansial'), findsOneWidget);
        expect(find.text('Halaman Utama'), findsNothing);

        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Halaman Utama'), findsOneWidget);
      }
    },
  );

  testWidgets(
    'SplashScreen waits for GameStore.init to finish before navigating',
    (tester) async {
      final delayedDb = _DelayedDatabaseHelper();
      final store = GameStore(
        databaseHelper: delayedDb,
        notificationService: FakeNotificationService(),
        tokenStorage: FakeTokenStorage(),
        authApiService: FakeAuthApiService(),
        syncApiService: FakeSyncApiService(),
      );
      final initFuture = store.init();

      await tester.pumpWidget(
        ChangeNotifierProvider<GameStore>.value(
          value: store,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const SplashScreen(
              duration: Duration(milliseconds: 500),
              nextScreen: Scaffold(body: Text('Arena Siap')),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 600));
      expect(store.isLoading, isTrue);
      expect(find.text('FinQuest'), findsOneWidget);
      expect(find.text('Arena Siap'), findsNothing);

      delayedDb.loadCompleter.complete();
      await initFuture;
      await tester.pumpAndSettle();

      expect(store.isLoading, isFalse);
      expect(find.text('Arena Siap'), findsOneWidget);
    },
  );

  testWidgets('SplashScreen cancels timer cleanly when disposed early', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const SplashScreen(
          duration: Duration(milliseconds: 1000),
          nextScreen: Scaffold(body: Text('Halaman Utama')),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(tester.takeException(), isNull);
  });
}
