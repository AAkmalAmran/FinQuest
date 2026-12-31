import 'dart:async';

import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/game_results.dart';
import 'package:finquest/models/game_state.dart';
import 'package:finquest/models/news_article.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/arena/widgets/arena_skeleton.dart';
import 'package:finquest/screens/history/history_screen.dart';
import 'package:finquest/screens/history/widgets/history_skeleton.dart';
import 'package:finquest/screens/main_navigation_screen.dart';
import 'package:finquest/screens/profile/profile_screen.dart';
import 'package:finquest/screens/profile/widgets/profile_skeleton.dart';
import 'package:finquest/screens/quest/quest_screen.dart';
import 'package:finquest/screens/quest/widgets/quest_skeleton.dart';
import 'package:finquest/screens/widgets/finquest_bottom_nav_bar.dart';
import 'package:finquest/services/news_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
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

class _DelayedNewsService extends NewsService {
  final Completer<NewsFetchResult> completer = Completer<NewsFetchResult>();

  @override
  Future<NewsFetchResult> fetchFinancialNews() => completer.future;
}

GameStore _buildStore(FakeDatabaseHelper db) => GameStore(
      databaseHelper: db,
      notificationService: FakeNotificationService(),
      tokenStorage: FakeTokenStorage(),
      authApiService: FakeAuthApiService(),
      syncApiService: FakeSyncApiService(),
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets(
    'MainNavigationScreen shows ArenaSkeleton immediately and transitions without splash delay',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
        final delayedDb = _DelayedDatabaseHelper();
        final delayedNews = _DelayedNewsService();
        final store = _buildStore(delayedDb);
        final initFuture = store.init();

        await tester.pumpWidget(
          ChangeNotifierProvider<GameStore>.value(
            value: store,
            child: MaterialApp(
              key: ValueKey<Brightness>(theme.brightness),
              theme: theme,
              home: MainNavigationScreen(newsService: delayedNews),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull);
        expect(find.byType(ArenaSkeleton), findsOneWidget);
        expect(find.byType(FinQuestBottomNavBar), findsOneWidget);

        delayedDb.loadCompleter.complete();
        await initFuture;
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(ArenaSkeleton), findsNothing);
        expect(find.text('Arena Pertarungan'), findsOneWidget);

        delayedNews.completer.complete(
          const NewsFetchResult(
            articles: <NewsArticle>[],
            isFallback: false,
            kind: NewsNoticeKind.none,
          ),
        );
      }
    },
  );

  testWidgets(
    'QuestScreen shows QuestSkeleton while loading news on Light and Dark themes',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
        final store = _buildStore(FakeDatabaseHelper());
        await store.init();
        final delayedNews = _DelayedNewsService();

        await tester.pumpWidget(
          ChangeNotifierProvider<GameStore>.value(
            value: store,
            child: MaterialApp(
              key: ValueKey<Brightness>(theme.brightness),
              theme: theme,
              home: QuestScreen(newsService: delayedNews),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull);
        expect(find.byType(QuestSkeleton), findsOneWidget);
        expect(find.text('Misi Harian & Berita'), findsOneWidget);

        delayedNews.completer.complete(
          NewsFetchResult(
            articles: <NewsArticle>[
              NewsArticle(
                url: 'https://finquest.local/articles/dana-darurat',
                title: 'Cara Menyiapkan Dana Darurat Ideal',
                description: 'Sisihkan minimal 10% pemasukan.',
                sourceName: 'FinQuest Daily',
                category: 'Literasi Finansial',
                publishedAt: DateTime(2026, 12, 17, 10),
                content: 'Konten lengkap tips dana darurat.',
              ),
            ],
            isFallback: false,
            kind: NewsNoticeKind.none,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(QuestSkeleton), findsNothing);
        // The list builds lazily, so scroll past the quest and game cards.
        await tester.scrollUntilVisible(
          find.text('Cara Menyiapkan Dana Darurat Ideal'),
          200,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(find.text('Cara Menyiapkan Dana Darurat Ideal'), findsOneWidget);
      }
    },
  );

  testWidgets(
    'HistorySkeleton and ProfileSkeleton render cleanly and dispose tickers early',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedDb = _DelayedDatabaseHelper();
      final store = _buildStore(delayedDb);
      final initFuture = store.init();

      await tester.pumpWidget(
        ChangeNotifierProvider<GameStore>.value(
          value: store,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const HistoryScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byType(HistorySkeleton), findsOneWidget);

      await tester.pumpWidget(
        ChangeNotifierProvider<GameStore>.value(
          value: store,
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byType(ProfileSkeleton), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);

      delayedDb.loadCompleter.complete();
      await initFuture;
    },
  );
}
