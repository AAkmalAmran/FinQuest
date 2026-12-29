import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/game_results.dart';
import 'package:finquest/models/news_article.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/history/history_screen.dart';
import 'package:finquest/screens/quest/quest_screen.dart';
import 'package:finquest/services/news_service.dart';
import 'package:finquest/widgets/hero_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

class _FakeNewsService extends NewsService {
  @override
  Future<NewsFetchResult> fetchFinancialNews() async {
    return NewsFetchResult(
      articles: [
        NewsArticle(
          url: 'https://finquest.local/articles/header-test',
          title: 'Tips Hemat Mingguan',
          description: 'Atur pos pengeluaran harian sejak awal minggu.',
          sourceName: 'FinQuest Daily',
          category: 'Literasi Finansial',
          publishedAt: DateTime(2026, 12, 29, 9),
          content: 'Isi artikel uji header.',
        ),
      ],
      isFallback: false,
      kind: NewsNoticeKind.none,
    );
  }
}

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

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets(
    'HistoryScreen and QuestScreen use TabPageHeader without overflow on 360x640 Light & Dark',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final store = await _createStore();

      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await tester.pumpWidget(
          ChangeNotifierProvider<GameStore>.value(
            value: store,
            child: MaterialApp(
              key: ValueKey<String>('history-${theme.brightness.name}'),
              theme: theme,
              home: const HistoryScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('Halo, Pahlawan Hemat'), findsOneWidget);
        expect(find.text('Riwayat Transaksi'), findsOneWidget);
        expect(find.text('${store.gameState.gold}'), findsOneWidget);
        expect(find.byType(HeroAvatar), findsOneWidget);

        await tester.pumpWidget(
          ChangeNotifierProvider<GameStore>.value(
            value: store,
            child: MaterialApp(
              key: ValueKey<String>('quest-${theme.brightness.name}'),
              theme: theme,
              home: QuestScreen(newsService: _FakeNewsService()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('Halo, Pahlawan Hemat'), findsOneWidget);
        expect(find.text('Misi Harian & Berita'), findsOneWidget);
        expect(find.text('${store.gameState.gold}'), findsOneWidget);
        expect(find.byType(HeroAvatar), findsOneWidget);
        expect(find.byTooltip('Muat Ulang Berita'), findsOneWidget);
      }
    },
  );
}
