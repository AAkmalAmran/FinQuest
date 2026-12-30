import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/game_results.dart';
import 'package:finquest/models/news_article.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/quest/quest_screen.dart';
import 'package:finquest/services/news_service.dart';
import 'package:finquest/widgets/hero_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

class _StubNewsService extends NewsService {
  _StubNewsService(this.handler);

  final Future<NewsFetchResult> Function(int callCount) handler;
  int calls = 0;

  @override
  Future<NewsFetchResult> fetchFinancialNews() {
    calls += 1;
    return handler(calls);
  }
}

List<NewsArticle> _sampleArticles() {
  final now = DateTime(2026, 12, 17, 10);
  return [
    NewsArticle(
      url: 'https://finquest.local/articles/dana-darurat',
      title: 'Cara Menyiapkan Dana Darurat Ideal',
      description: 'Sisihkan minimal 10% pemasukan untuk proteksi keuangan.',
      sourceName: 'FinQuest Daily',
      category: 'Literasi Finansial',
      publishedAt: now,
      content: 'Konten lengkap tips dana darurat untuk pahlawan finansial.',
    ),
    NewsArticle(
      url: 'https://finquest.local/articles/hemat-kopi',
      title: 'Menekan Kebiasaan Beli Kopi Harian',
      description: 'Hemat Rp 30.000 sehari untuk mempercepat target tabungan.',
      sourceName: 'Warta Hemat',
      category: 'Gaya Hidup',
      publishedAt: now,
      content: 'Konten lengkap penghematan kopi kekinian.',
    ),
  ];
}

Future<GameStore> _createInitializedStore() async {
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

Widget _wrapQuestApp(GameStore store, NewsService newsService) {
  return ChangeNotifierProvider<GameStore>.value(
    value: store,
    child: MaterialApp(
      theme: AppTheme.light,
      home: QuestScreen(newsService: newsService),
    ),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('QuestScreen filters articles by search query and supports notice retry', (
    tester,
  ) async {
    final store = await _createInitializedStore();
    final newsService = _StubNewsService((callCount) async {
      if (callCount == 1) {
        return NewsFetchResult(
          articles: _sampleArticles(),
          isFallback: true,
          kind: NewsNoticeKind.offline,
          notice: 'Tidak ada koneksi internet.',
        );
      }
      return NewsFetchResult(
        articles: _sampleArticles(),
        isFallback: false,
        kind: NewsNoticeKind.none,
      );
    });

    await tester.pumpWidget(_wrapQuestApp(store, newsService));
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Halo, Pahlawan Hemat'), findsOneWidget);
    expect(find.text('Misi Harian & Berita'), findsOneWidget);
    expect(find.byType(HeroAvatar), findsOneWidget);
    expect(find.text('Quest Harian: Literasi Finansial'), findsOneWidget);
    expect(find.text('0/3 diklaim hari ini • Maks +150 ATK'), findsOneWidget);
    expect(find.text('Cara Menyiapkan Dana Darurat Ideal'), findsOneWidget);
    expect(find.text('Menekan Kebiasaan Beli Kopi Harian'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    await tester.tap(find.byTooltip('Muat Ulang Berita'));
    await tester.pumpAndSettle();
    expect(newsService.calls, 2);
    expect(find.text('Tidak ada koneksi internet.'), findsNothing);

    await tester.enterText(find.byType(TextField), 'kopi');
    await tester.pump();
    expect(find.text('Menekan Kebiasaan Beli Kopi Harian'), findsOneWidget);
    expect(find.text('Cara Menyiapkan Dana Darurat Ideal'), findsNothing);

    await tester.tap(find.byTooltip('Hapus Pencarian'));
    await tester.pump();
    expect(find.text('Cara Menyiapkan Dana Darurat Ideal'), findsOneWidget);
  });

  testWidgets('ArticleReaderSheet enforces 10s countdown, claims +50 ATK buff, and blocks duplicate claims', (
    tester,
  ) async {
    final store = await _createInitializedStore();
    final newsService = _StubNewsService((_) async {
      return NewsFetchResult(
        articles: _sampleArticles(),
        isFallback: false,
        kind: NewsNoticeKind.none,
      );
    });

    await tester.pumpWidget(_wrapQuestApp(store, newsService));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cara Menyiapkan Dana Darurat Ideal'));
    await tester.pumpAndSettle();

    expect(find.text('Baca dulu... (10 dtk)'), findsOneWidget);
    expect(find.text('Klaim +50 Buff ATK'), findsNothing);

    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(seconds: 1));
    }

    expect(find.text('Klaim +50 Buff ATK'), findsOneWidget);
    await tester.tap(find.text('Klaim +50 Buff ATK'));
    await tester.pumpAndSettle();

    expect(store.gameState.attackBuff, 50);
    expect(store.claimsTodayCount, 1);
    expect(find.text('1/3 diklaim hari ini • Maks +150 ATK'), findsOneWidget);
    expect(find.text('+50 ATK'), findsOneWidget);
    expect(find.text('Sudah Diklaim'), findsOneWidget);

    // Reopening the same claimed article disables re-claiming immediately.
    await tester.tap(find.text('Cara Menyiapkan Dana Darurat Ideal'));
    await tester.pumpAndSettle();
    expect(find.text('Artikel Sudah Diklaim'), findsOneWidget);
  });
}
